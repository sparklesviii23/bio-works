"""Mitochondrial denominator sensitivity in the six rat samples. Certify the changes with Arb."""
import gzip,csv,math
from decimal import Decimal
from functools import lru_cache
from itertools import product,combinations
from common import np,pd,stats,save
from rat_translation import mapping,root,sha,matrices,PLAN
from rat_index import reference
from rat_expression import workbook
from flint import arb,ctx
ctx.prec=106

def counts(key):
    m=mapping(key)
    with gzip.open(reference(key),'rt')as f:
        ids=[s.split()[0][1:]for s in f if s.startswith('>') and ':MT:' in s.split()[2]]
    assert len(ids)==13 and len(m.loc[ids].gene.unique())==13
    mt=set(ids)
    m=m.gene.str.replace(r"\.\d+$","",regex=True).to_dict()
    r=pd.read_csv("results/rat_runs.csv").query('reference==@key').sort_values("geo")
    values=[]
    for run,h in zip(r.run,r.count_sha):
        total=Decimal(0);mito=Decimal(0)
        data={}
        f=root/(run+"_"+key+".tsv")
        assert sha(f)==h
        with f.open() as fp:
            for v in csv.DictReader(fp,delimiter='\t'):
                k=v['target_id']
                w=Decimal(v['est_counts'])
                data[m[k]]=data.get(m[k],Decimal(0))+w
                if k in mt:mito+=w
                total+=w
        assert sum(data.values())==total
        values.append((data,total,mito))
    return values,sorted(set(m[k] for k in ids))

def export():
    assert sha("paper/plans/rat_translation.tex")==PLAN
    d,frames=matrices()
    b,m=workbook()
    mtb=b.loc[:,b.columns.str.startswith('Mt-')|b.columns.str.fullmatch('ND1')].sum(axis=1)/b.sum(axis=1)
    assert (mtb>.45).all()
    rows=[]
    for key in ('mouse','rat'):
        values,mt=counts(key)
        for i,(_,a,t)in enumerate(values):
            rows.append(dict(reference=key,position=i+1,group="case"if i>=3 else"control",total=str(a),mitochondrial=str(t),
                     fraction=float(t/a),workbook_named_fraction=mtb.iloc[i]))
    save(rows,"rat_fraction")
    columns=['matrix','collagen','seven']
    use=d[d[columns].any(axis=1)]
    assert not set(mt)&set(use.index)
    v=frames['SuHx'][0]
    panel=[]
    for j,k in enumerate(d.index):
        if k not in use.index:continue
        row=dict(gene=k,**{q:int(d.at[k,q]) for q in columns})
        for i,(a,t,z)in enumerate(values):
            row['x'+str(i+1)]=str(a[k])
            assert abs(np.log2(1+float(a[k]/t)*1e6)-v[i,j])<1e-10
        panel.append(row)
    save(panel,'rat_scale_input')

def inputs():
    with open('results/rat_fraction.csv')as f:t=[r for r in csv.DictReader(f)if r['reference']=='rat']
    den=[arb(r['total']) for r in t]
    m=[arb(r['mitochondrial'])/u for r,u in zip(t,den)]
    panel=[]
    with open('results/rat_scale_input.csv')as f:
        for r in csv.DictReader(f):
            v=tuple(arb(r['x'+str(i+1)])*10**6/den[i] for i in range(6))
            mask=[s for s in ["matrix","collagen","seven"]if r[s]=='1']
            panel.append((mask,v))
    return m,panel

def names():
    return ["difference"]+["swap"+str(i+1)+str(j+1)+"_"+t for i,j,t in product(range(3,6),range(3),['equal','opposite'])]
def funcs(w):
    # First contrast uses sums, not means. Positive means the case mean is higher.
    D=sum(w[3:])-sum(w[:3])
    return [D]+[w[i]-w[j]-t*D for i,j,t in product(range(3,6),range(3),[0,1])]

def sgn(t):
    if t>0:return 1
    if t<0:return -1
    return 0
def prob(v):
    assert len(v)==19 and all(v)
    # Of the 20 allocations, remove the observed set and complement. Pair the remaining 18 by complementation.
    above=1+int(v[0]<0)
    pairs=1
    for i in range(1,19,2):
        pairs+=int(v[i]*v[i+1]>0)
        above+=int(v[i]<0)+int(v[i+1]>0)
    return above,2*pairs

class Path:
    def __init__(self,m,panel,label):
        self.m=m
        self.v=[v for u,v in panel if label in u]
        self.label=label
        self.hits=[]
        self.names=names()
    @lru_cache(maxsize=256)
    def score(self,pos,width):
        t=arb(pos,width)
        u=[1-t*i for i in self.m]
        a=[arb(0)]*6
        b=[arb(0)]*6
        for line in self.v:
            y=[(1+c/r).log() for r,c in zip(u,line)]
            h=sum(y)/6
            f=[v-h for v in y]
            ss=sum(v*v for v in f)
            if not ss>0:return None
            inv=(5/ss).sqrt()
            if width:
                dy=[m*c/(r*(r+c))for m,c,r in zip(self.m,line,u)]
                dh=sum(dy)/6
                p=sum(x*y for x,y in zip(f,dy))/ss
                for j in range(6):b[j]+=inv*(dy[j]-dh-p*f[j])
            else:
                for j in range(6):a[j]+=inv*f[j]
        V=b if width else a
        return tuple(v/len(self.v) for v in V)
    def signs(self,t):
        w=self.score(t,0)
        assert w is not None
        values=funcs(w)
        signs=tuple(sgn(v)for v in values)
        assert all(signs)
        up,two=prob(signs)
        # Compare with an explicit calculation for all allocations.
        obs=values[0]
        allval=[2*sum(w[j]for j in idx)-sum(w) for idx in combinations(range(6),3)if idx not in [(0,1,2),(3,4,5)]]
        assert all(sgn(v-obs) and sgn(v+obs) for v in allval)
        assert sum(v>obs for v in allval)+1+int(obs<0)==up
        assert sum(abs(v)>abs(obs)for v in allval)+2==two
        return signs,up,two,float(obs/3)
    def check(self):
        stack=[(0.,1.,list(range(19)))]
        visited=0;deepest=0
        while stack:
            a,b,tests=stack.pop()
            visited+=1
            r=(b-a)/2;mid=(a+b)/2
            assert mid!=a and mid!=b
            deepest=max(deepest,-int(math.log2(b-a)))
            slopes=self.score(mid,r)
            if slopes is None:rest=tests
            else:
                rest=[]
                D=funcs(slopes)
                F=funcs(self.score(mid,0))
                for i in tests:
                    v=F[i]+arb(0,r)*D[i]
                    if sgn(v):continue
                    if sgn(D[i]):
                        va=sgn(funcs(self.score(a,0))[i])
                        vb=sgn(funcs(self.score(b,0))[i])
                        assert va and vb
                        if va==vb:continue
                        if b-a<=2**-31:
                            self.hits.append((a,b,i,va,vb));continue
                    rest.append(i)
            if rest:
                stack.append((a,mid,rest))
                stack.append((mid,b,rest))
        self.hits.sort()
        assert all(x[1]<y[0]for x,y in zip(self.hits,self.hits[1:]))
        return visited,deepest

def execute():
    m,data=inputs()
    rows=[];roots=[];test=[]
    for key in ['seven','collagen','matrix']:
        p=Path(m,data,key)
        n,depth=p.check()
        first=p.signs(0.)
        last=p.signs(1.)
        assert abs(first[3]-pd.read_csv("results/rat_translation.csv").query("series=='SuHx' and term==@key and scale=='log'").effect.item())<1.e-9
        test.append(dict(panel=key,genes=len(p.v),boxes=n,depth=depth,roots=len(p.hits),all_counts=first[3],
             p_up_start=first[1]/20,p_two_start=first[2]/20,nonmitochondrial=last[3],p_up_end=last[1]/20,p_two_end=last[2]/20))
        print(test[-1],flush=True)
        a=0.;start=first
        for x,y,i,u,v in p.hits+[(1.,1.,None,0,0)]:
            sA=p.signs(x)
            assert start[0]==sA[0]
            rows.append(dict(panel=key,lo=str(a),hi=str(x),positive=sA[0][0]>0,p_upper=sA[1]/20,p_two=sA[2]/20))
            if i is not None:
                sB=p.signs(y)
                assert [z for z in range(19)if sA[0][z]!=sB[0][z]]==[i]
                assert sA[0][i]==u and sB[0][i]==v
                roots.append(dict(panel=key,lo=str(x),hi=str(y),test=p.names[i],left_sign=u,right_sign=v,
                    p_upper_at_root=max(sA[1],sB[1])/20,p_two_at_root=max(sA[2],sB[2])/20))
                start=sB
            a=y
        assert last[0]==start[0]
        p.score.cache_clear()
    save(rows,"rat_scale_segments")
    save(roots,"rat_scale_roots")
    save(test,"rat_scale_test")

if __name__=="__main__":
    export()
    execute()
