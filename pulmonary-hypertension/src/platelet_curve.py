"""Internal consistency of FDA review Figure 7. Only aggregate bounds are exported."""
from common import np,pd,save
from geo import grab
import pypdf, hashlib
from scipy import sparse
from scipy.optimize import Bounds,LinearConstraint,milp
from itertools import product
from fractions import Fraction as F
from collections import namedtuple

link="https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761363Orig1s000IntegratedR.pdf"

def image():
    p=grab(link,"FDA761363-review.pdf")
    assert hashlib.file_digest(p.open("rb"),"sha256").hexdigest()=="630304205d80b84b1f612b68cd7ba19e8e27fe39e0059a8bb87197add34b156c"
    a=pypdf.PdfReader(p).pages[82].images[0].image.convert("RGB")
    assert a.size==(606,546)
    return np.asarray(a)

def linecurve(a):
    # The plotted zero and unit rows are centred at pixel boundaries 462 and 107.
    # X centre 105 is zero, 565 is 400. Each pixel j occupies [j,j+1].
    grid=np.all(a[93:475,90:585]==235,axis=2)
    assert np.all(grid[:,[104-90,105-90,564-90,565-90]].mean(0)>.95)
    assert np.all(grid[[195-93,196-93,372-93,373-93]].mean(1)>.9)
    y,x=np.nonzero(a[130:430,100:587,:].max(2)<100)
    y+=130;x+=100
    assert (x.min(),x.max(),y.min(),y.max())==(105,565,315,372)
    xx=np.unique(x)
    assert np.all(np.diff(xx)==1)
    yy=np.array([y[x==j].mean()+.5 for j in xx])
    # Small changes due to pixel boundaries are immaterial.
    assert max(np.diff(yy)[:-1])<=0 and yy[-1]-yy[-2]==.5
    q=(462-yy)/355
    b=np.polyfit(xx+.5,np.log(q/(1-q)),1)
    assert b[0]>0
    yhat=462-355/(1+np.exp(-np.polyval(b,xx+.5)))
    rows=[]
    for e in [0,1,2,4,8]:
        # Move both calibration points to their smaller pixel ordinates for the lower bound.
        lo=F(462-e-(int(y.max())+1+e),355)
        hi=F(462+e-(int(y.min())-e),355)
        for pop,N,r in [("pooled",321,39),("active",163,36),("placebo",158,3)]:
            rows.append(dict(sample=pop,platelet_count_available=N,events_at_most=r,axis_and_line_error_px=e,
                             pixel_min=int(y.min()),pixel_max=int(y.max()),left=q[0],right=q[-1],
                             logistic_max_deviation_px=abs(yhat-yy).max(),lower=float(lo),upper=float(hi),
                             prevalence_max=r/N,intercept_gap_at_least=N*float(lo)-r,
                             subjects_at_most=int(F(r)/lo),exclusions_at_least=max(0,N-int(F(r)/lo))))
    save(rows,"platelet_curve")
    return pd.DataFrame(rows)

def symbols(a):
    # Verify the nominal marker against one isolated dot. Colours 1 and 2 denote
    # sotatercept and placebo. The highest and lowest of the 8 rows have width 2.
    col=np.all(a==[0,191,196],axis=-1).astype(int)+2*np.all(a==[248,118,109],axis=-1)
    assert col[39,402]==1 and col[39,280]==2
    offsets={(j,dx) for j,w in enumerate([1,3,3,4,4,3,3,1]) for dx in range(-w,w)}
    assert offsets=={(y,x-5) for y,x in zip(*np.where(col[103:111,165:175]==1))}
    points={}
    for event,y in [(1,107),(0,462)]:
        ar=col[y-4:y+4,86:590]
        assert np.array_equal(ar,ar[::-1]) and (ar[1]==ar[2]).all()
        points[event]={(int(j),int(x+86)):int(ar[j,x]) for j,x in zip(*np.where(ar)) if j in (0,1,3)}
    assert np.where(col[89:481,86:590]>0)[0].size==sum(sum([2,4,0,2][j] for j,x in v) for v in points.values())
    return points,{(j,x) for j,x in offsets if j in (0,1,3)}

Stroke=namedtuple("Stroke","event center color same other")
def geometry(points,offsets):
    strokes=[]
    pixels=set()
    for event,v in points.items():
        pixels.update((event,j,x) for j,x in v)
        for x in range(90,585):
            f={(j,x+dx) for j,dx in offsets}
            if not f<=v.keys():continue
            for arm in (1,2):
                same=frozenset((event,j,k) for j,k in f if v[j,k]==arm)
                other=frozenset((event,j,k) for j,k in f if v[j,k]!=arm)
                strokes.append(Stroke(event,x,arm,same,other))
    return strokes,pixels

def peel(strokes,selected,pixels):
    # A stroke can be removed last if no unremoved pixel contradicts its colour.
    # Its predecessors may have any colour within its footprint.
    left=set(pixels)
    order=[]
    while left:
        n=len(left)
        for k in selected:
            s=strokes[k]
            if left.isdisjoint(s.other) and not left.isdisjoint(s.same):
                left.difference_update(s.same)
                order.append(k)
        if len(left)==n:
            # At least one of these strokes is necessary in every realization.
            cut=tuple(k for k,s in enumerate(strokes) if left.isdisjoint(s.other) and not left.isdisjoint(s.same))
            assert cut and set(cut).isdisjoint(selected)
            return cut,None
    order.extend(sorted(set(selected).difference(order)))
    order.reverse()
    return (),order

def checkpaint(strokes,order,points):
    d={0:{},1:{}}
    for k in order:
        s=strokes[k]
        for ev,y,x in s.same|s.other:d[ev][y,x]=s.color
    assert d==points

# Bounds on counts by arm of trial and minimum platelet class. Each row also
# has the number with epistaxis. Two placebo participants lack platelet data.
totals={1:(163,36),2:(158,3)}
bands={1:(1,4,13,59,86),2:(1,0,5,44,108)}
cuts=[0,25,50,75,150,1000]

def make_problem(a,error=1,fix=True):
    points,offsets=symbols(a)
    s,P=geometry(points,offsets)
    # A possible source value is in the inverse image of the symbol centre
    # subject to a specified tolerance on the calibrated pixel axis.
    variants=[]
    for i,r in enumerate(s):
        for j,(lo,hi) in enumerate(zip(cuts,cuts[1:])):
            # Units of 1/23 thousand per cubic millimetre. x=105+23p/20.
            x=20*(r.center-105)
            a1=max(x-20*error,23*lo); a2=min(x+20*error,23*hi)
            if a1<=a2 and a1<23*hi and (not fix or bands[r.color][j]>0):
                variants.append((i,r.color,r.event,j,x,a1,a2))
    t=np.array(variants,dtype=np.int64)
    index,arm,event,band,x,lo,hi=t.T
    where={}
    for k,i in enumerate(index):where.setdefault(i,[]).append(k)
    cover={p:set() for p in P}
    for i,r in enumerate(s):
        for p in r.same:cover[p].add(i)
    constraints=[]
    for h in (1,2):
        N,z=totals[h]
        for e,n in [(1,z),(0,N-z)]:
            constraints.append((np.where((arm==h)&(event==e))[0],n,n))
        if fix:
            for j,n in enumerate(bands[h]):
                constraints.append((np.where((arm==h)&(band==j))[0],n,n))
    def addcut(edge):
        akey=sorted({k for i in edge for k in where.get(i,[])})
        assert akey
        constraints.append((akey,1,np.inf))
    initial=sorted(set(tuple(sorted(a)) for a in cover.values()))
    for v in initial:addcut(v)
    def solve(obj):
        attempts=0
        while True:
            rows=[];cols=[]
            for j,(ids,_,_) in enumerate(constraints):
                rows.extend([j]*len(ids));cols.extend(ids)
            A=sparse.csr_matrix((np.ones(len(rows)),(rows,cols)),shape=(len(constraints),len(variants)))
            l=np.array([v[1] for v in constraints]);h=np.array([v[2] for v in constraints])
            r=milp(obj.astype(float),integrality=np.ones(len(index)),bounds=Bounds(0,127),
                   constraints=LinearConstraint(A,l,h),options={'mip_rel_gap':0.})
            assert r.success,r.message
            z=np.rint(r.x).astype(np.int64)
            assert np.all(A@z>=l) and np.all(A@z<=h) and z.min()>=0 and abs(obj@z-r.fun)<1e-4
            assert np.ceil(r.mip_dual_bound-1e-5)==obj@z
            selected=sorted(set(index[z>0]))
            cut,ordering=peel(s,selected,P)
            if cut:
                addcut(cut);attempts+=1;assert attempts<1000
                continue
            checkpaint(s,ordering,points)
            return int(obj@z),attempts,int(len(selected))
    return t.T,solve,len(initial)

def investigate(a):
    rows=[]
    for fix,e in [(True,1),(True,2),(False,1)]:
        t,solve,k=make_problem(a,e,fix)
        idx,arm,event,band,x,lo,hi=t
        for g in [1,2,0]:
            h=(arm==g) if g else np.ones(len(arm),bool)
            N,Y=totals[g] if g else (321,39)
            # Contrast N0*sum_event - N1*sum_noevent in integer units.
            z=h*(event*N-Y)
            queries=[("mean difference",np.minimum(z*lo,z*hi),np.maximum(z*lo,z*hi),Y*(N-Y)*23)]
            for j in [2,3,4]:
                f=((band<j)&h)*event
                queries.append(("events below "+str(cuts[j]),f,f,1))
            for what,obj1,obj2,d in queries:
                l,i1,s1=solve(obj1)
                u,i2,s2=solve(-obj2)
                assert l<=-u
                rows.append(dict(group={0:"pooled",1:"active",2:"placebo"}[g],fix_margins=fix,
                                 pixel_tolerance=e,quantity=what,lower=l/d,upper=-u/d,num_lower=l,num_upper=-u,
                                 denominator=d,initial_cover=k,new_cuts=i1+i2,occupied_lower=s1,
                                 occupied_upper=s2,paint_checks=2))
                print(fix,e,g,what,round(l/d,3),round(-u/d,3),i1+i2,flush=True)
    save(rows,"platelet_mask")
    return pd.DataFrame(rows)

def packing(a):
    points,off=symbols(a)
    out=[]
    for event in (0,1):
        for c in (0,1,2):
            picked=[]
            for j,x in sorted(points[event]):
                if j==0 and (not c or points[event][j,x]==c) and (not picked or x-picked[-1]>=2):
                    picked.append(x)
            assert len(picked)==[[130,69,71],[35,32,3]][event][c]
            # Every candidate footprint intersects the selected edge in at most one pixel.
            assert all(len(set(picked)&{x+dx for j,dx in off if j==0})<=1 for x in range(606))
            out.append(dict(event=event,colour=['both','active','placebo'][c],scan_row=[458,103][event],
                            certified_minimum=len(picked),witness_columns=" ".join(map(str,picked))))
    assert F(39,39+130)<F(85,355) and F(39,39+140)<F(85,355)
    save(out,"platelet_packing")

def main():
    a=image()
    print(linecurve(a).iloc[6:9].round(4).to_string(index=False))
    packing(a)
    investigate(a)

if __name__=="__main__":main()
