"""Selection in a published PH series. Artificial orderings only."""
from common import np,pd,stats,save
from geo import grab
from collections import Counter
import xml.etree.ElementTree as ET
from itertools import product,combinations
from fractions import Fraction as F
from math import comb
from scipy.optimize import milp,Bounds,LinearConstraint
import re
url='https://pmc-oa-opendata.s3.amazonaws.com/PMC12138027.1/PMC12138027.1.xml'

def source():
    xml=ET.parse(grab(url))
    norm=lambda z:" ".join("".join(z.itertext()).split())
    rows=[[norm(v) for v in x] for x in xml.findall('.//tr')]
    words=norm(xml.find('.//body'))
    assert "attempted in 14 of the 27" in words and "Four patients experienced weaning failure" in words
    assert len(rows)==70 and rows[20][1:4]==['8 (30%)','2 (20%)','8 (35%)']
    assert rows[8][1:4]==["n=24","n=7","n=17"] and rows[9][1:4]==["n=3","n=3","n=0"]
    return rows

def summaries(row):
    def one(s):
        w=re.fullmatch(r'([.\d]+) \(([.\d]+)–([.\d]+)\)',s)
        assert w,s
        med,lo,hi=map(float,w.groups())
        return (lo,med,hi)
    return np.array([one(s) for s in row[1:4]])

def rank_counts(n=10,m=17):
    # Uniform positions given the two sample sizes. No outcomes tied.
    dp={(0,0):1}
    for i in range(n+m):
        nxt=Counter()
        for (k,v),c in dp.items():
            if k<n:nxt[k+1,v+i-k]+=c
            if i-k<m:nxt[k,v]+=c
        dp=nxt
    freq=np.array([dp[n,j] for j in range(m*n+1)])
    assert freq.sum()==comb(n+m,n) and np.array_equal(freq,freq[::-1])
    p=np.minimum(1,2*np.cumsum(freq)/freq.sum())
    return freq,np.minimum(p,p[::-1])

def orders(U):
    z=[]
    def visit(path,v):
        left=10-len(path)
        if left==0:
            assert v==0
            z.append(tuple(path))
            return
        for w in range(max(path[-1] if path else 0,v-17*(left-1)),min(17,v//left)+1):
            visit(path+[w],v-w)
    visit([],U)
    return np.asarray(z,dtype=int)

def positions(v):
    case=v+np.arange(10)
    mask=np.full((len(v),27),True)
    mask[np.arange(len(v))[:,None],case]=False
    other=np.where(mask)[1].reshape(-1,17)
    assert np.array_equal((v[:,:,None]>np.arange(17)).sum(2).sum(1),v.sum(1))
    return case,other

def feasible_quantiles(ranks,ref,scale):
    # The unknown pooled values are integers in tenths or hundredths.
    # Displayed whole units use half-up rounding. Bounds use exact integers.
    n=len(ranks[0])
    rows=np.arange(n)
    lo=np.broadcast_to(np.arange(1,28),(n,27)).copy()
    hi=np.broadcast_to(np.arange(-26,1)+int((ref.max()+1)*scale*5)+27,(n,27)).copy()
    pairs=[]
    for ix,r in enumerate(ranks):
        for j in range(3):
            k,f=divmod((j+1)*(r.shape[1]-1),4)
            x=r[:,k]
            z=r[:,k+1]
            goal=int(4*ref[ix,j]*scale)
            low=goal-2*scale;high=goal+2*scale-1
            if f==0:
                lo[rows,x]=np.maximum(lo[rows,x],(low+3)//4)
                hi[rows,x]=np.minimum(hi[rows,x],high//4)
            else:
                pairs.append((x,z,4-f,f,low,high))
                hi[rows,x]=np.minimum(hi[rows,x],(high-f)//4)
                lo[rows,z]=np.maximum(lo[rows,z],(low+4-f+3)//4)
    active=rows
    for _ in range(120):
        last=len(active)
        for ix in range(1,27):
            lo[active,ix]=np.maximum(lo[active,ix],lo[active,ix-1]+1)
            hi[active,26-ix]=np.minimum(hi[active,26-ix],hi[active,27-ix]-1)
        active=active[(lo[active]<=hi[active]).all(1)]
        for x,z,b,c,low,high in pairs:
            i,j=x[active],z[active]
            lo[active,i]=np.maximum(lo[active,i],(low-c*hi[active,j]+b-1)//b)
            hi[active,i]=np.minimum(hi[active,i],(high-c*lo[active,j])//b)
            lo[active,j]=np.maximum(lo[active,j],(low-b*hi[active,i]+c-1)//c)
            hi[active,j]=np.minimum(hi[active,j],(high-b*lo[active,i])//c)
        if len(active)==last:break
    return active,lo,hi,pairs

def witness(i,lo,hi,pairs,limits=None,focus=None):
    if (lo[i]>hi[i]).any():return None
    a=list(np.diff(np.eye(27),axis=0))
    lower=[1]*26;upper=[np.inf]*26
    for x,z,b,c,l,h in pairs:
        v=np.zeros(27)
        v[x[i]]=b;v[z[i]]=c
        a.append(v);lower.append(l);upper.append(h)
    l=lo[i].copy();h=hi[i].copy()
    if limits:
        for index,(x,y) in limits.items():
            l[index]=max(l[index],x);h[index]=min(h[index],y)
    if (l>h).any():return None
    if focus:
        # Keep the hypothetical example close to a linear grid without using
        # any additional case information. No change to the objective bounds.
        eye=np.eye(27)
        target=np.linspace(*focus,27)
        M=np.block([[np.array(a),np.zeros((len(a),27))],[eye,-eye],[-eye,-eye]])
        res=milp(np.r_[np.zeros(27),np.ones(27)],integrality=np.r_[np.ones(27),np.zeros(27)],
                 bounds=Bounds(np.r_[l,np.zeros(27)],np.r_[h,np.full(27,np.inf)]),
                 constraints=LinearConstraint(M,np.r_[lower,np.full(54,-np.inf)],np.r_[upper,target,-target]))
    else:
        res=milp(np.zeros(27),integrality=1,bounds=Bounds(l,h),constraints=LinearConstraint(a,lower,upper))
    if res.status==2:return None
    assert res.success
    v=np.rint(res.x[:27]).astype(int)
    assert ((v>=l)&(v<=h)).all()
    assert ((v>=lo[i])&(v<=hi[i])).all() and (np.diff(v)>0).all()
    assert ((np.array(a)@v>=lower)&(np.array(a)@v<=upper)).all()
    return v

def timed_extrema(timed,examples,term,scale,ci,oi,active,lo,hi,pairs,credit):
    # A sensitivity test only. The reported failure ranges refer to the
    # withdrawal decision and can differ from the measurements at month six.
    walk=term=="6MWD"
    u,v=(458,524) if walk else (36,49)
    def interval(x):return (x*scale-scale//2,x*scale+scale//2-1)
    first,final=interval(u),interval(v)
    options={(0,):[],(1,):[]}
    for l in range(14):
        for h in range(l+3,17):
            left=oi[active,l];right=oi[active,h]
            ids=active[(lo[active,left]<=first[1])&(hi[active,left]>=first[0])&
                       (lo[active,right]<=final[1])&(hi[active,right]>=final[0])]
            if not len(ids):continue
            for high in (0,1):
                take=[l,l+1,l+2,h] if high==walk else [l,h-2,h-1,h]
                score=credit[ids][:,take].sum(1)
                options[(high,)].append(np.column_stack([score,ids,np.tile(take,(len(ids),1))]))
    for h in (0,1):
        cand=np.vstack(options[(h,)])
        candidates=cand[np.argsort(cand[:,0]*(1-2*h),kind="stable")]
        for s,i,*take in candidates:
            fail=oi[i,take]
            w=witness(i,lo,hi,pairs,limits={fail[0]:first,fail[-1]:final})
            if w is None:continue
            focus=(250*scale,730*scale) if walk else (18*scale,75*scale)
            w=witness(i,lo,hi,pairs,limits={fail[0]:first,fail[-1]:final},focus=focus)
            assert w is not None
            tx=stats.mannwhitneyu(w[ci[i]],w[fail],method="exact")
            assert (tx.statistic if walk else 40-tx.statistic)==s
            name=['min','max'][h]
            timed.append(dict(endpoint=term,side=name,scale=scale,u=s,attempt_auc=s/40,attempt_p=tx.pvalue))
            print("same time",term,name,scale,s/40,flush=True)
            for j,t in enumerate(w):
                examples.append(dict(endpoint=term,side=name,scale=scale,rank=j+1,synthetic_value=t/scale,
                            status="success" if j in ci[i] else "failure" if j in fail else "unattempted"))
            break
        else: raise ValueError("Unattainable")

def ranks(data):
    hist,p=rank_counts()
    out=[];examples=[];timed=[];timed_examples=[]
    for row,term,bigger in [(34,"mPAP",False),(43,"6MWD",True)]:
        ref=summaries(data[row])
        valid=np.where(np.around(p,3)==float(data[row][4]))[0]
        assert len(valid)==2
        for U in valid:
            v=orders(U)
            assert len(v)==hist[U]
            ci,oi=positions(v)
            ir=[np.broadcast_to(np.arange(27),(len(v),27)),ci,oi]
            raw=(v[:,:,None]>np.arange(17)).sum(1)
            credit=raw if bigger else 10-raw
            # Lower values determine high classification for mPAP.
            for scale in [10,100]:
                active,lo,hi,pairs=feasible_quantiles(ir,ref,scale)
                for side in ['min','max']:
                    reverse=side=='max'
                    take=np.argsort(credit if not reverse else -credit,kind="stable")[:,:4]
                    chosen=np.take_along_axis(credit,take,axis=1).sum(1)
                    possible=active[np.argsort((-1 if reverse else 1)*chosen[active],kind="stable")]
                    r=dict(endpoint=term,scale=scale,U_raw=U,printed_p=float(data[row][4]),exact_p=p[U],
                           rank_orders=len(v),nonexcluded=len(active),side=side,auc_all=(U if bigger else 170-U)/170)
                    r.update(attainable=False)
                    for i in possible:
                        w=witness(i,lo,hi,pairs)
                        if w is None:continue
                        for z,ref1 in zip(ir,ref):
                            h=z[i]
                            vals=np.quantile(w[h],[.25,.5,.75],method='linear')/scale
                            assert np.array_equal(np.floor(vals+.5+1e-10),ref1)
                        test=stats.mannwhitneyu(w[ci[i]],w[oi[i]],method='exact')
                        assert test.statistic==U and abs(test.pvalue-p[U])<1e-12
                        tx=stats.mannwhitneyu(w[ci[i]],w[oi[i][take[i]]],method='exact')
                        raw_u=tx.statistic if bigger else 40-tx.statistic
                        assert raw_u==chosen[i]
                        r.update(attainable=True,attempt_concordant=chosen[i],auc_attempt=chosen[i]/40,
                                 p_attempt=tx.pvalue)
                        focus=(250*scale,730*scale) if bigger else (18*scale,75*scale)
                        practical=witness(i,lo,hi,pairs,focus=focus)
                        assert practical is not None
                        for j,h in enumerate(practical):
                            examples.append(dict(endpoint=term,side=side,scale=scale,rank=j+1,synthetic_value=h/scale,
                                    status="success" if j in ci[i] else "failure" if j in oi[i,take[i]] else "unattempted"))
                        break
                    out.append(r)
                    print(term,scale,U,len(v),len(active),side,r.get("auc_attempt"),flush=True)
                if len(active):
                    timed_extrema(timed,timed_examples,term,scale,ci,oi,active,lo,hi,pairs,credit)
    save(timed,"withdraw_same_time")
    save(timed_examples,"withdraw_same_time_synthetic")
    save(out,"withdraw_ranks")
    if examples:save(examples,"withdraw_synthetic")

def selection(data):
    t=[]
    for label,den in [('all',24),('attempts',11)]:
        p=stats.fisher_exact([[3,0],[7,den-7]]).pvalue
        t.append(dict(comparison=label,subcutaneous=3,nsub=3,intravenous=7,niv=den,p=p))
    save(t,"withdraw_route")
    v=[]
    for a,b in [(0,7),(4,14)]:
        ci=stats.binomtest(a,b).proportion_ci()
        v.append(dict(events=a,n=b,lo=ci.low,hi=ci.high))
    save(v,"withdraw_precision")
    w=[]
    for j in range(14):
        feasible=j*14<=10*13
        odds=10*(13-j)/(4*j) if j else np.inf
        w.append(dict(success_unattempted=j,full_fraction=(10+j)/27,positive_selection=feasible,
                      odds=odds,Gamma=max(odds,1/odds) if odds else np.inf))
    save(w,"withdraw_selection")
    assert data[17][1:4]==['30 (6–34)','30 (26–35)','29 (23–34)']
    a,b,c=summaries(data[17])
    minimum=(4*(b[0]-.5)-(b[1]+.5))/3
    assert minimum>c[0]-.5 and min(minimum,c[0]-.5)>a[0]+.5
    # Number of low observations permitted below 22.5 in the two strata.
    save([dict(pooled_q1=a[0],lowest_x3=minimum,lowest_y5=c[0]-.5,max_below=2+4,
               pooled_q1_min=min(minimum,c[0]-.5),reported_II=8,computed_II=8-2,reported_percent=35)],"withdraw_checks")

if __name__=="__main__":
    d=source()
    selection(d)
    ranks(d)
