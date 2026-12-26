"""Minimum missing WWTR1 value at which the two-sided test can reach 0.05."""
from suhx_exact import F,normalize,data,load,thresholds,normals,certificate,D,np,save
from sympy import Matrix

def analyze():
    x=data()
    H=normals()
    base,known,m=load(x)
    neg=base+np.asarray(normalize([0]*11+[-1]),dtype=object)
    prev=(np.maximum(H,0).astype(object)@neg+np.minimum(H,0).astype(object)@neg[:,::-1]).astype(np.int64)
    log=[]
    for k in [-32,-16,-10,-8,-6,-5,-4,-3,-2,-1,m]:
        # Each swap cost is A cos(theta)+B sin(theta)+C with A>0.
        # On this semicircle the smallest value is at one of the endpoints.
        cur=thresholds(base,known,F(k),H)
        out=[]
        info=certificate(H,np.minimum(prev,cur),23,out)
        assert not out
        log.append(dict(end=float(k),branches=info['nodes'],candidate_count=len(out)))
        prev=cur
    # Above m, all costs decrease. Conditions at the sample maximum thus
    # include every pattern possible on the upper part of the measured range.
    out=[]
    info=certificate(H,thresholds(base,known,max(known),H),23,out)
    assert len(out)==1 and len(out[0])==23
    ids=sorted(out[0])
    active=[94,242,86,350,239]
    assert set(active)<=set(ids)
    B=H[active].tolist()
    G=Matrix(B)*Matrix(B).T
    inv=[[F(str(w)) for w in row] for row in G.inv().tolist()]
    def test(value):
        bounds=thresholds(base,known,value,H)
        rhs=[F(int(bounds[i,0]),D) for i in active]
        lam=[sum(a*v for a,v in zip(row,rhs)) for row in inv]
        assert min(lam)>0
        z=[sum(u*row[i] for u,row in zip(lam,B)) for i in range(12)]
        n2=sum(v*v for v in z)
        assert n2==sum(a*b for a,b in zip(rhs,lam))
        if n2>11:
            # Positive dual multipliers certify that the selected five
            # inequalities alone require a norm larger than sqrt(11).
            return -1,float(n2-11),[]
        # Increase all swaps slightly to absorb outward rounding.
        z=[v+F(200,D)*(1 if j<6 else -1) for j,v in enumerate(z)]
        assert sum(z)==0
        assert all(sum(int(a)*v for a,v in zip(H[j],z))*D>int(bounds[j,1]) for j in ids)
        slack=11-sum(v*v for v in z)
        if slack<=0:return 0,0,[]
        return 1,float(slack),z
    lo=F("0.93");hi=F("0.95")
    assert test(lo)[0]==-1 and test(hi)[0]==1
    while hi-lo>F(1,10**9):
        mid=(lo+hi)/2
        state=test(mid)[0]
        if state>0:hi=mid
        elif state<0:lo=mid
        else:break
    assert hi-lo<F(1,10**8)
    upper=test(hi)
    return log,dict(missing_mean=float(m),observed_max=float(max(known)),
                 lower=str(lo),upper=str(hi),lo=float(lo),hi=float(hi),
                 negative_nodes=sum(z['branches'] for z in log),positive_nodes=info['nodes'],
                 dual_gap=test(lo)[1],feasible_slack=upper[1],
                 binding=' '.join(map(str,active)),candidate=' '.join(map(str,ids)),
                 feasible_ball=' '.join(map(str,upper[2])))
if __name__=="__main__":
    log,row=analyze()
    print({k:v for k,v in row.items() if k not in ('candidate','feasible_ball')})
    save([row],'suhx_threshold');save(log,'suhx_threshold_check')

