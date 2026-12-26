"""Convert rate proposals to finite, exact common-flow witnesses."""
from common_flow import np,pd,gaps,frac,records,F,test,verify,tryfit,decide,save,solve
from flow_limit import search
from flow_two import allgaps
from decay import mixture,monotone


def finite(y,H,G):
    for no in [True,False]:
        out,z=search(y,H,G,noslow=no,N=40,detail=True)
        if out['bound']>2.005:continue
        middle=out['middle_k']
        if out['fast']<1e-6:out['fast']=1e-5
        for m in [8,16]:
            phase=round(out['phase']*m)
            n=len(y);M=n*m
            for slow in ([None] if no or out['slow']<1e-7 else [1.5,4.,10.,20.,30.,40.,60.,100.,200.,500.,1500.,4000.,12000.]):
                for fast in [.01,.004,.002,.001,.0005,.00025]:
                    rate=lambda kappa:np.exp(-1/(M*kappa))
                    if rate(fast)<1e-8:continue
                    if slow is None:
                        params=(rate(fast),rate(middle),out['fast'])
                    else:
                        params=(rate(fast),rate(middle),rate(slow),out['fast'],out['middle'])
                    val,inp=test(np.array(z,float),float(H),m,phase,params,True)
                    if val<1.999999:
                        err,info=verify(z,H,m,phase,params,True,inp)
                        if err<=2:return info
    return None



def slow_limits(y,eps):
    tol=F(1,2*10**6)
    d=len(y)//2
    segs=[]
    for i in range(len(y)):
        z=(y[i:]+y[:i])[:d]
        if monotone(z)>eps or mixture(z,goal=tol)[0]>eps:continue
        segs.append(z)
    if not segs:return dict(status='excluded',retained=0)
    def bracket(r):
        bounds=[mixture(z,r,tol) for z in segs]
        return min(b[0] for b in bounds),min(b[1] for b in bounds)
    a=F(1,2);b=F(1)
    if bracket(a)[0]<=eps or bracket(b)[1]>eps:return dict(status='unresolved',retained=len(segs))
    for _ in range(22):
        moved=False
        for frac in [F(1,2),F(1,3),F(2,3)]:
            p=a+(b-a)*frac
            l,h=bracket(p)
            if l>eps:a=p;moved=True;break
            if h<eps:b=p;moved=True;break
        if not moved:break
    z=1-a
    K=1/(len(y)*(z+z*z/2+z**3/(3*a)))
    zh=1-b
    J=1/(len(y)*(zh+zh*zh/2+zh**3/3))
    return dict(status='bounded',retained=len(segs),rmin=float(a),rmax=float(b),lower_k=float(K),upper_quiet_k=float(J),err_lower=float(bracket(a)[0]),err_upper=float(bracket(b)[1]))


def main():
    from flow_sharp import certify
    from decay import single
    vals=[];slow=[];boxes=[];sectors=[]
    for pop,Y,wedge in records():
        y=[frac(t)-frac(wedge) for t in Y]
        H=4*sum(y)/len(y)
        state=decide(Y,wedge,2,4,.5)[0]
        if state=='boundary':
            assert min(y)<-2 or max(y)>H+2
            vals.append(dict(group=pop,original=state,minimum='excluded'))
            continue
        if state=='excluded':
            mode=solve(y,H)[0]
            if mode=='excluded':
                vals.append(dict(group=pop,original=state,minimum='excluded'))
                continue
            assert mode=='fit'
        else:assert state=='feasible'
        G=gaps(y,H)
        assert G
        # Identify the cases that need at least two quiet rates by a direct
        # test on all possible 16-point segments.
        d=len(y)//2
        if not any(single((y[i:]+y[:i])[:d],F(2)) for i in range(len(y))):
            detail=allgaps(y)
            assert not detail['remaining']
            boxes.append(dict(group=pop,**detail))
            row,extra=certify(y,H)
            sectors.append(dict(group=pop,**extra))
            for shift,limit in [(0,z) for z in ['1.95','1.98','1.99','2','2.05','2.10','2.25','2.5','3']]+[(-2,'2'),(2,'2')]:
                slow.append(dict(group=pop,wedge_shift=shift,tolerance=float(limit),**slow_limits([v-shift for v in y],F(limit))))
        else:
            row,_,_=tryfit(y,H,G,True,budget=180)
            if not row:row=finite(y,H,G)
            assert row
        assert row['error']<=2 and abs(row['relative_mean']-1)<1e-14
        minimum=1 if state=='feasible' else row['components']
        assert minimum in [1,2,3]
        if minimum==3:assert detail['remaining']==0 and boxes
        vals.append(dict(group=pop,original=state,minimum=str(minimum),**row))
    data=pd.DataFrame(vals)
    assert len(data)==47 and len(boxes)==len(sectors)==1
    out=[]
    for (pop,st,mode),g in data.groupby(['group','original','minimum']):
        out.append(dict(group=pop,original=st,minimum_components=mode,n=len(g),mean_matched=g.components.count(),mean_at_most_two=(g.components<=2).sum(),mean_at_most_three=(g.components<=3).sum(),largest_error=g.error.max(),max_substeps=g.substeps.max(),fastest=g.fast.min(),slowest=g.slow.max(),max_rounding=g.max_rounding.max()))
    save(out,'flow_counts')
    save(boxes,'flow_exclusions')
    save(sectors,'flow_slow')
    save(slow,'flow_sensitivity')

if __name__=='__main__':main()
