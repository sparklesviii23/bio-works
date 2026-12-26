"""Verify every count certificate with unbounded Python integers, without an optimizer."""
from csv import DictReader
from pvd_overlap import build, LIMIT
from pvd_time import problem
from common import save


def decode(token,n):
    x=[0]*n
    for s in token.split():
        k,v=map(int,s.split("="))
        assert 0<=k<n and x[k]==0 and v
        x[k]=v
    return x


def verify(m,idx,r):
    n=len(m.var)
    rows=m.rows
    x=decode(r["primal"],n)
    assert min(x)>=0 and max(x)<=LIMIT
    bound=int(r["value"])
    assert sum(x[j] for j in idx)==bound
    sign=1 if r["side"]=="min" else -1
    s=int(r["scale"])
    assert s>=1
    y=decode(r["dual"],len(rows)*2)
    assert max(y)<=0
    rem=[0]*n
    for j in idx:rem[j]+=sign*s
    proof=0
    for i,(d,lo,hi) in enumerate(rows):
        assert lo<=sum(x[k]*int(v) for k,v in d.items())<=hi
        a,b=y[i],y[i+len(rows)]
        proof+=a*int(hi)-b*int(lo)
        for k,t in d.items():
            rem[k]-=(a-b)*int(t)
    proof+=LIMIT*sum(min(v,0) for v in rem)
    assert proof==int(r["lower_scaled"]) and (sign*bound-1)*s<proof<=sign*bound*s


def run():
    base=[[78,64,72],[217,162,179],[295,225,230],[93,75,55],[120,95,92],[45,38,42],[24,18,15]]
    prev=[446,376,325]
    out=[]
    for src,proof in (("pvd_overlap","pvd_proof"),("pvd_time","pvd_time_proof")):
        dest={(r["model"],r["quantity"],side):int(r[side])
              for r in DictReader(open(f"results/{src}.csv")) for side in ("min","max")}
        count=len(dest)
        models={}
        for r in DictReader(open(f"results/{proof}.csv")):
            key=r["model"]
            assert dest.pop((key,r["quantity"],r["side"]))==int(r["value"])
            if key not in models:
                if src=="pvd_time":
                    mode,j,t=key.split(";")
                    m,target=problem(base,prev,mode,j=="1",int(t))
                else:
                    m,_,target=build(key,base,prev)
                models[key]=m,target
            m,target=models[key]
            verify(m,target[r["quantity"]],r)
        assert not dest
        out.append(dict(source=src,models=len(models),integer_certificates=count))
    save(out,"pvd_check")


if __name__=="__main__":
    run()
