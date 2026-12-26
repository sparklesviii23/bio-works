"""Smallest uniform perturbation that removes the 5% result in the paired test."""
from trial_tipping import F,np,pd,save,support,numerator,prob
from math import lcm

def analyze():
    ids,x,K,W=support()
    assert ids==[5,8,3,4,20,14,1,18]
    radius=F(392309,11800)
    shift=[-radius,-radius,F(-361613,11800),-radius,F(-14357,472),radius,radius,-radius]
    assert max(map(abs,shift))==radius
    z=[u+b for u,b in zip(x,shift)]
    test=prob(numerator(z,K)[0],W)
    assert test>=F(1,20)
    # Three allocation vectors of signed deviations from the observed deaths.
    forced=[[-1,-1,1,0,-2,3,1,-1],[-1,0,-1,-1,1,4,0,-2],[0,-1,0,0,1,2,0,-2]]
    essential=np.array([np.flatnonzero((K==v).all(1)).item() for v in forced])
    vector=K[essential].sum(axis=0)
    assert vector.tolist()==[-2,-2,0,-1,0,9,1,-5]
    assert -sum(int(k)*v for k,v in zip(vector,x))==radius*sum(map(abs,map(int,vector)))
    assert not numerator(z,K)[0][essential].any()
    # Below this radius at least one of the three upper-tail indicators vanishes.
    # Split the four coordinates that can have either sign. Every other
    # coordinate can go to the common favourable face for an upper bound.
    free=(K.min(0)<0)&(K.max(0)>0)
    assert np.array(ids)[free].tolist()==[3,4,20,18]
    base,L=numerator(x,K)
    res=1<<27
    unit=lcm(radius.denominator,L)
    assert unit==11800
    r=int(unit*radius)
    offset=base*(unit//L)+r*np.abs(K[:,~free]).sum(1)
    A=K[:,free]
    assert (int(np.abs(offset).max())+r*int(np.abs(A).sum(1).max()))*res<2**62
    # Round up individual masses. All sums use signed integers.
    D=10**14; total=sum(W)
    wt=np.asarray([(t*D+total-1)//total for t in W],dtype=np.int64)
    assert sum(map(int,wt))*int(np.abs(A).max())*2**6<2**62
    visited=0;deep=0;cut=0;largest=0
    def prove(I,l,h,fixed,c,depth):
        nonlocal visited,deep,cut,largest
        visited+=1;deep=max(depth,deep)
        a=A[I];q=wt[I]
        min_score=offset[I]*res+r*(np.maximum(0,a)@l+np.minimum(0,a)@h)
        max_score=offset[I]*res+r*(np.maximum(0,a)@h+np.minimum(0,a)@l)
        possible=max_score>=0
        sure=min_score>=0
        bound=int(c+q[possible].sum())
        # Fixed means already included in the box overestimate, not
        # certain for a radius smaller than the selected radius.
        present=fixed|np.isin(essential,I[possible])
        if present.all():
            bound-=int(wt[essential].min())
            cut+=1
        if 40*bound<D:
            largest=max(largest,bound)
            return
        keep=possible&~sure
        if not keep.any():raise RuntimeError('No remaining uncertain terms')
        J=I[keep]
        fixed=fixed|np.isin(essential,I[sure])
        c+=int(q[sure].sum())
        scores=q[keep]@np.abs(a[keep])
        k=max(range(4),key=lambda j:int(scores[j])*int(h[j]-l[j]))
        mid=(h[k]+l[k])//2
        assert l[k]<mid<h[k],(depth,l,h,bound)
        m=h.copy();m[k]=mid;prove(J,l,m,fixed,c,depth+1)
        m=l.copy();m[k]=mid;prove(J,m,h,fixed,c,depth+1)
    v=np.full(4,res,dtype=np.int64)
    prove(np.arange(len(W)),-v,v,np.zeros(3,dtype=bool),0,0)
    result=dict(radius=str(radius),value=float(radius),p_attained=float(test),p_fraction=str(test),
                bound_below=2*largest/D,boxes=visited,depth=deep,cuts=cut,
                count=len(W),grid=res,scaled_mass=D)
    return result,[dict(study=j,raw=str(u),perturbation=str(b),changed=str(y),
        k1=k1,k2=k2,k3=k3) for j,u,b,y,k1,k2,k3 in zip(ids,x,shift,z,*forced)]

if __name__=="__main__":
    row,detail=analyze()
    print({k:v for k,v in row.items() if k!='p_fraction'})
    save([row],'trial_radius');save(detail,'trial_radius_witness')

