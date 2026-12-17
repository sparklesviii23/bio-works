"""Ex vivo contrasts. The fitted curve and the tabulated thresholds remain separate."""
from artery import workbook,np,pd,stats,save,Poly
from artery_gram import curves
import itertools


def paired():
    a=workbook()("S9")[4:9,24:28]
    c,t=a[:,:2].astype(float).T
    e,f=a[:4,2:].astype(float).T
    match=[]
    for tag,x,y,goal in [("control",c,t,19),("elastase",e,f,224),("bridge",e,c,84)]:
        order=np.array(list(itertools.permutations(range(len(y)),len(x))))
        p=stats.ttest_1samp(y[order]-x,0,axis=1).pvalue
        hit=np.abs(p*10000-goal)<.5
        assert np.array_equal(np.flatnonzero(hit),[0])
        alternate=min(abs(p[1:]-goal/10000))
        assert not np.isclose(p[1:],goal/10000,atol=.00005).any()
        match.append(dict(comparison=tag,n=len(x),m=len(y),assignments=len(order),
                          pmin=min(p),pmax=max(p),reported=goal/10000,p=p[0],compatible=int(hit.sum()),
                          next_gap=alternate))
    save(match,"artery_pairing")
    contrast=[]
    for label,d in [("untreated_pair",t-c),("prior_exposure_pair",f-e),("elastase_vs_control",e-c[:4]),
                    ("interaction",(f-e)-(t-c)[:4]),("recovery_gap",f-c[:4]),("residual",f-t[:4])]:
        test=stats.ttest_1samp(d,0)
        low,high=test.confidence_interval()
        signs=np.array(list(itertools.product([-1,1],repeat=len(d))))
        exact=(abs(signs@d)>=abs(d.sum())-1e-10).mean()
        assert np.all(d!=0)
        contrast.append(dict(comparison=label,n=len(d),positive=sum(d>0),mean=d.mean(),
                             low=low,high=high,p=test.pvalue,sign_flip=exact))
    save(contrast,"artery_exvivo")
    orders=np.array(list(itertools.permutations(range(5),4)))
    dx=f-e-(t-c)[orders]
    d=(f-e)/np.mean(c[orders]-e,axis=1)[:,None]
    p=stats.ttest_1samp(dx,0,axis=1).pvalue
    save([dict(assignments=len(orders),interaction_low=dx.mean(axis=1).min(),
             interaction_high=dx.mean(axis=1).max(),pmin=p.min(),pmax=p.max(),
             positive_min=(dx>0).sum(axis=1).min(),positive_max=(dx>0).sum(axis=1).max(),
             recovery_ratio=(f-e).mean()/(c[:4]-e).mean(),
             ratio_min=d.mean(axis=1).min(),ratio_max=d.mean(axis=1).max())],"artery_bridge")


def scale_test(y0,se0,y1,se1):
    """Least simultaneous standard-error multiplier allowing a positive common scale."""
    def interval(t):
        # Both curves are positive at the central values.
        l=(y1-t*se1)/(y0+t*se0)
        u=np.full(len(y0),np.inf)
        ok=y0>t*se0
        u[ok]=(y1[ok]+t*se1[ok])/(y0[ok]-t*se0[ok])
        return max(0,l.max()),u.min(),int(l.argmax()),int(u.argmin())
    assert y0.min()>0 and y1.min()>0
    a,b=0.,100.
    for _ in range(50):
        t=(a+b)/2
        l,u,_,_=interval(t)
        if l>u:a=t
        else:b=t
    l,u,i,j=interval(b)
    assert l<=u
    return dict(standard_error_factor=b,common_factor_low=l,common_factor_high=u,
                lower_index=i,upper_index=j)


def stress():
    rows=[];report=[]
    all_curves=list(curves())
    for name,n,z,y,err,u,v in all_curves:
        implied=Poly.fit(z,y,6).deriv()(z)/1000
        work=np.trapezoid(y,z)
        rows.append(dict(group=name,n=n,slope_mean=u.mean(),max_abs_gap=np.max(abs(implied-u)),
                 final_difference=u[-1]-implied[-1],rmse=np.mean((implied-u)**2)**.5,
                 max_literal_kPa_error=np.max(abs(implied*1000-u)),
                 energy_kJ_m3=work,final_true_kPa=y[-1],mid_stress=np.interp(.5,z,y),
                 average_E=np.trapezoid(u,z)/z[-1]))
    for a,b in [(0,1),(0,2),(1,2),(0,3),(4,5),(6,7),(4,6),(4,7)]:
        name,_,z,y0,e0,_,_=all_curves[a]
        other,_,_,y1,e1,_,_=all_curves[b]
        for k in [0,71,151]:
            report.append(dict(reference=name,group=other,start=k,
                **scale_test(y0[k:],e0[k:],y1[k:],e1[k:]),
                ratio=np.trapezoid(y1[k:],z[k:])/np.trapezoid(y0[k:],z[k:])))
    save(rows,"artery_stress");save(report,"artery_scale")


if __name__=="__main__":
    paired()
    stress()
