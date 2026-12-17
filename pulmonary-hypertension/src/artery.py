"""Checks of strain, force, stress and stiffness in human conduit arteries."""
import hashlib
from pathlib import Path
from python_calamine import CalamineWorkbook
from geo import grab
from common import np,pd,stats,save
from scipy.optimize import linprog,nnls
from numpy.polynomial import Polynomial as Poly

GROUPS=["donor","LHD","PH_LHD","PAH"]
N=[26,28,22,4]
IDX=[slice(0,26),slice(26,76),slice(26,76),slice(76,None)]


def workbook():
    p=Path("paper/plans/artery.tex")
    assert hashlib.sha256(p.read_bytes()).hexdigest()=="30c82b3f1ef40f63b842b9324cf286c38e39eab1962f3b0f85687084b5e7cf9c"
    file=grab("https://pmc-oa-opendata.s3.amazonaws.com/PMC10362055.1/41467_2023_39934_MOESM7_ESM.xlsx")
    assert hashlib.sha256(file.read_bytes()).hexdigest()=="8f20ae3bd2bed08fbc70ec2b70ccdd2bb56e59f9f5b2544761276dcd0151a107"
    w=CalamineWorkbook.from_path(file)
    def table(k):
        return np.array(w.get_sheet_by_name("Fig. "+str(k)).to_python(skip_empty_area=False),object)
    return table


def load():
    w=workbook();s=w(1); f=w("S1")[5:,14:].astype(float)
    x,y=f[:,0],f[:,1:]
    u=s[43:,:9].astype(float)
    z=u[:,0]
    assert np.max(abs(z-np.log1p(x/5)))<1e-14
    assert np.array_equal(z,s[43:,11].astype(float))
    assert np.max(abs(100*y-np.rint(100*y)))<1e-8
    return x,y,z,u[:,1:5],u[:,5:],s[43:,12:16].astype(float),s[43:,16:20].astype(float)


def coefficients(a,b,start=0,offset=False):
    """Minimum common tolerance in the original force units."""
    matrix=np.c_[a[start:],-b[start:],np.ones((len(a)-start,int(offset)))]
    design=np.r_[matrix,-matrix]
    r=linprog(np.r_[np.zeros(matrix.shape[1]),1],
             np.c_[design,-np.ones(len(design))],np.zeros(len(design)),
             A_eq=np.r_[np.ones(a.shape[1]),np.zeros(int(offset)+2)][None,:],b_eq=[1],
             bounds=[(0,None)]*(a.shape[1]+1)+[(None,None)]*int(offset)+[(0,None)],
             options=dict(dual_feasibility_tolerance=1e-9,primal_feasibility_tolerance=1e-8))
    assert r.success and r.x[a.shape[1]]>0,r.message
    return r


def systems():
    x,y,z,s,se,e,es=load()
    for i,idx in enumerate(IDX):
        yield y[:,idx],s[:,i]/np.exp(z)



def values(source,idx):
    return np.array([v for v in source[:,idx] if type(v) in (float,int)],float)


def mechanics():
    w=workbook();s=w(1)
    x,y,z,t,se,e,es=load()
    p=np.argmin(abs(z-.5))
    assert p==263
    obs=[values(s[4:38],23+i) for i in range(4)]
    thresholds=[values(s[4:38],28+i)for i in range(4)]
    assert [len(v)for v in obs]==N
    assert [len(v)for v in thresholds]==[22,24,22,3]
    assert np.min(np.diff(z))>0
    check=[];cal=[];cross=[];shape=[]
    for i,idx in enumerate(IDX):
        yi=y[:,idx]; name=GROUPS[i]; f=yi*np.exp(z[:,None]);target=t[:,i]
        for kind in ["odd","all","positive","late"]:
            tr=slice(None,None,2) if kind=="odd" else slice(151 if kind=="late" else 0,None)
            if kind in ["odd","all"]:
                a=np.linalg.lstsq(f[tr],target[tr],rcond=None)[0]
            else:
                a=nnls(f[tr],target[tr])[0]
            err=f@a-target
            if kind=="late":
                # Suppress near-zero numerical noise for a stress-prediction check.
                ids=a>.001
                a[ids]=np.linalg.lstsq(f[tr][:,ids],target[tr],rcond=None)[0]
                a[~ids]=0
                err=f@a-target
            k=int((a>.001).sum()) if kind=="late" else N[i]
            stress=f*a[None,:]*k
            sub=stress[:,a>.001] if kind=="late" else stress
            # Include zero coefficients in the group of the declared size.
            m=np.sum(stress,axis=1)/k
            variance=(np.sum(stress**2,axis=1)-k*m*m)/(k*(k-1))
            var_negative=int((variance<0).sum())
            se_diff=np.sqrt(np.maximum(0,variance))-se[:,i]
            check.append(dict(group=name,fit=kind,n=f.shape[1],rank=np.linalg.matrix_rank(f[tr]),cond=np.linalg.cond(f[tr]),
                              negative=(a<-1e-10).sum(),above_001=(a>.001).sum(),min_coeff=min(a),max_coeff=max(a),
                              rmse_fit=np.mean(err[tr]**2)**.5,mae_max_odd=max(abs(err[::2])),
                              mae_max_even=max(abs(err[1::2])),rmse_even=np.mean(err[1::2]**2)**.5,assumed_n=k,
                              se_rmse=np.mean(se_diff**2)**.5,se_rmse_late=np.mean(se_diff[151:]**2)**.5,
                              se_invalid=var_negative))
            if kind not in ["late","positive"]: continue
            if kind=="positive":
                sub=stress[:,a>1e-9]
            for deg in [3,4,5,6,7,8,9]:
                fits=[Poly.fit(z,b,deg).deriv()/1000 for b in sub.T]
                d1=np.array([v(z[p])for v in fits])
                d0=np.array([v(.5)for v in fits])
                grid=[z[q[0]] for v in fits if (q:=np.flatnonzero(v(z)>=1)).size]
                for label,pred,reported in [("strain_05",d0,obs[i]),("strain_grid",d1,obs[i]),("first_grid",np.array(grid),thresholds[i])]:
                    delta=pred[:,None]-reported[None,:]
                    from scipy.optimize import linear_sum_assignment
                    lo,hi=linear_sum_assignment(abs(delta))
                    cross.append(dict(group=name,fit=kind,degree=deg,score=label,
                        expected=len(reported),n=len(pred),predicted=pred.mean() if len(pred) else np.nan,
                        released=reported.mean(),min_match_mae=np.mean(abs(delta[lo,hi])) if len(pred) else np.nan,
                        unmatched=abs(len(pred)-len(reported))))
        mu=Poly.fit(z,e[:,i],5)
        v=Poly.fit(z,es[:,i]**2,10)
        d=Poly.fit(z,target,6).deriv()/1000
        checkmean=float(obs[i].mean());checkse=float(obs[i].std(ddof=1)/np.sqrt(N[i]))
        cal.append(dict(group=name,n=N[i],grid_e=z[p],neg_forces=int((yi<0).sum()),last_negative=int(np.where(yi<0)[0].max(initial=-1)),
                        curve_mean=e[p,i],grid_mean=checkmean,mean_diff=e[p,i]-checkmean,
                        curve_se=es[p,i],grid_se=checkse,se_diff=es[p,i]-checkse,
                        exact_point_mean=mu(.5),exact_point_se=v(.5)**.5,
                        error_degree5=np.max(abs(mu(z)-e[:,i])),error_degree10=np.max(abs(v(z)-es[:,i]**2)),
                        e_from_mean_stress=d(z[p]),max_diff_derivative=np.max(abs(d(z)-e[:,i])),
                        threshold_header=N[i]-4 if i<2 else N[i],threshold_count=len(thresholds[i]),
                        final_grid=int((abs(thresholds[i]-z[-1])<1e-6).sum())))
        if i==2:continue
        for deg in [3,4,5,6,7,8,9]:
            d=np.array([Poly.fit(z,b,deg).deriv()(z[p]) for b in f.T])
            # The ratio is invariant to positive multiplication of an entire curve.
            rate=d/f[p].copy()
            ratio=f[162]/f[-1]
            late=(f[-1]-f[p])/f[p]
            assert min(f[p].min(),f[-1].min())>0
            name="LHD_pooled" if i==1 else GROUPS[i]
            for k,metric in [("relative_slope",rate),("half_displacement",ratio),("late_increment",late)]:
                if k!="relative_slope" and deg!=6: continue
                shape.append((name,k,deg,metric))
    save(check,"artery_fit");save(cal,"artery_stiffness");save(cross,"artery_crossing")
    out=[]
    for name,k,deg,v in shape:
        reference=next(x for j,h,r,x in shape if j=="donor" and h==k and r==deg)
        u=stats.mannwhitneyu(v,reference,alternative="two-sided",method="asymptotic")
        out.append(dict(group=name,measure=k,degree=deg,n=len(v),mean=v.mean(),median=np.median(v),sd=v.std(ddof=1),
                   auc_vs_donor=u.statistic/len(v)/len(reference) if name=="LHD_pooled" else np.nan,
                   p_vs_donor=u.pvalue if name=="LHD_pooled" else np.nan))
    save(out,"artery_shape")


if __name__=="__main__":
    mechanics()
