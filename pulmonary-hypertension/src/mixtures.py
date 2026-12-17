"""One-pool shape restrictions in published BMP reporter profiles, including replicate envelopes."""
from common import np,pd,save
from bmpdata import getfile
from scipy.io import loadmat
from scipy.optimize import linprog
import itertools

def qdist(low,high):
    # Smallest vertical expansion of boxes that admits a quasiconcave sequence.
    assert (low<=high).all()
    up=np.maximum.accumulate(low)
    down=np.maximum.accumulate(low[::-1])[::-1]
    major=np.minimum(up,down)
    radius=max(0.,max(major-high)/2)
    witness=major-radius
    assert (witness>=low-radius-1e-10).all() and (witness<=high+radius+1e-10).all()
    peak=int(witness.argmax())
    assert np.min(np.r_[0,np.diff(witness[:peak+1]),-np.diff(witness[peak:])])>=-1e-8
    return radius

def kdist(low,high):
    # Peak constrained to start, corner or end. For each shape, take its least increasing majorant on each side.
    inf=np.inf
    for peak in (0,4,8):
        u=np.maximum.accumulate(low[:peak+1])
        v=np.maximum.accumulate(low[peak:][::-1])[::-1]
        w=np.r_[u[:-1],max(u[-1],v[0]),v[1:]]
        r=max(0.,max(w-high)/2)
        assert np.all(w-r>=low-r-1.e-10) and np.all(w-r<=high+r+1.e-10)
        inf=min(inf,r)
    return inf

def lp(low,high,peaks):
    n=len(low);a=np.eye(n)
    order=np.diff(a,axis=0)
    y=np.r_[high,-low,np.zeros(n-1)]
    costs=[]
    for peak in peaks:
        m=np.vstack([a,-a,order*np.where(np.arange(n-1)>=peak,1,-1)[:,None]])
        m=np.column_stack([m,np.r_[-np.ones(2*n),np.zeros(n-1)]])
        r=linprog(np.r_[np.zeros(n),1.],A_ub=m,b_ub=y,bounds=[(None,None)]*n+[(0,None)],method='highs')
        assert r.success;costs.append(r.fun)
    return min(costs)

def predictions(x,y,out):
    # Dimensionless inhibition, no clinical calibration. Only the two ends and corner enter fits.
    a,c,b=out[[0,4,8]]
    assert min(a,b,c)>0
    rat=(a+b)/c
    single=2*(a*x+b*y)/(1+x+y)
    k=max(0.,2*(rat-1))
    double=2*a*x/(1+x+k*y)+2*b*y/(1+y+k*x)
    # A fairer one-pool competitor adjusts its common relative association constant to the same corner.
    # c/(a+b)=(1+u)/(1+2u) spans [1/2,1].
    target=np.clip(1/rat,0.5,1.0)
    t=(1/target-1)
    tuned=(a*x+b*y)/(1-t+t*(x+y))
    linear=np.interp(np.arange(9),[0,4,8],[a,c,b])
    for fit in [single,double,linear,tuned]:
        assert np.allclose(fit[[0,8]],out[[0,8]])
    assert np.isclose(tuned[4],(a+b)*target)
    mask=[1,2,3,5,6,7]
    return {f'{model}_{metric}':func((p-out)[mask]) for model,p in [('one',single),('one_fit',tuned),('two_fit',double),('linear',linear)] for metric,func in [('mae',lambda u:abs(u).mean()),('mse',lambda u:(u*u).mean())]}

def main():
    data=loadmat(getfile("P_data_processed.mat"),simplify_cells=True)['P_data_processed']
    out=[];qc=[];rng=np.random.default_rng(86427)
    for k,g in data.items():
        m=g['median'];d=m['rescaled']
        assert d.shape[:2]==(66,10)
        assert np.allclose(d[10:65,1:,-1],np.nanmedian(d[10:65,1:,:-1],axis=2))
        conc=m['exp_info']['conc']
        assert np.all(conc[:,1:5]==conc[:,5:6]) and np.all(np.diff(conc[:,5:],axis=1)<=0)
        assert np.all(conc[:,-1]==0)
        for rep in m['exp_labels']:
            info=g[rep]['exp_info']
            for name,con in zip(m['lig_labels'],conc):
                j=list(info['lig_labels']).index(name)
                assert np.allclose(con,info['conc'][j]),(k,rep,name)
        labs=m['lig_labels']
        assert np.array_equal(m['lig_nos'][20:65],np.array(list(itertools.combinations(range(1,11),2))))
        assert np.array_equal(m['lig_nos'][10:20],np.column_stack([np.arange(1,11)]*2))
        scale=np.max(d[10:65,1:,-1])
        for h in range(10,65):
            i,j=m['lig_nos'][h]-1
            X=conc[i,1:]/conc[i,1];Y=conc[j,1:][::-1]/conc[j,1]
            z=d[h,1:,:]/scale
            lo=np.nanmin(z[:,:-1],axis=1)
            hi=np.nanmax(z[:,:-1],axis=1)
            mid=z[:,-1]; assert np.isfinite(mid).all()
            r=qdist(mid,mid);v=qdist(lo,hi);rk=kdist(mid,mid);vk=kdist(lo,hi)
            assert v<=r+1e-8 and r<=rk+1e-8 and v<=vk+1e-8 and vk<=rk+1e-8
            if h in (10,24,25,60):
                for a,b in [(mid,mid),(lo,hi)]:
                    a0=abs(lp(a,b,range(9))-qdist(a,b))
                    a1=abs(lp(a,b,[0,4,8])-kdist(a,b))
                    qc.append(dict(context=k,pair=h,method='median' if a is b else 'replicate_range',unimodal_error=a0,restricted_error=a1))
                    assert max(a0,a1)<1e-7
            mintracks=np.min(np.isfinite(z[:,:-1]).sum(axis=1))
            complete=z[:,:-1][:,np.isfinite(z[:,:-1]).all(axis=0)]
            gap=max(0,min(lo[0],lo[-1])-hi.min())
            out.append(dict(context=k,ligand1=labs[i],ligand2=labs[j],kind='self' if i==j else 'distinct',BMP9_10=i in (5,6) or j in (5,6),min_tracks=mintracks,complete_tracks=complete.shape[1],median_radius=r,box_radius=v,median_fixed_peak=rk,box_fixed_peak=vk,min_complete_profile_radius=min(qdist(t,t) for t in complete.T),endpoint_box_gap=gap,**predictions(X,Y,mid)))
    d=pd.DataFrame(out)
    assert len(d)==385
    save(d,'bmp_mixture_shapes');save(qc,'bmp_shape_verification')
    u=d[d.kind=='distinct'];selfs=d[d.kind=='self']
    summary=[]
    for label,q in [('distinct',u),('self',selfs),('contains BMP9 or BMP10',u[u.BMP9_10]),('BMP9 and BMP10',u[(u.ligand1=='BMP9')&(u.ligand2=='BMP10')]),('other',u[~u.BMP9_10]),*list(u.groupby('context'))]:
        selfmax=dict(selfs.groupby('context').box_radius.max())
        small=q.box_radius>1e-8
        summary.append(dict(group=label,n=len(q),median_radius_median=q.median_radius.median(),median_radius_max=q.median_radius.max(),box_radius_max=q.box_radius.max(),any_box_gap=int(small.sum()),box_above_01=int((q.box_radius>.01).sum()),box_above_05=int((q.box_radius>.05).sum()),box_above_10=int((q.box_radius>.10).sum()),beyond_context_self=int((q.box_radius>q.context.map(selfmax)+1e-8).sum()),beyond_all_self=int((q.box_radius>selfs.box_radius.max()+1e-8).sum()),fixed_peak_any=int((q.box_fixed_peak>1e-8).sum()),fixed_peak_above_05=int((q.box_fixed_peak>.05).sum()),endpoint_contradiction=int((q.endpoint_box_gap>1e-8).sum())))
    save(summary,'bmp_shape_summary')
    compare=[]
    for name,q in [('distinct',u),('self',selfs),('contains BMP9 or BMP10',u[u.BMP9_10]),('BMP9 and BMP10',u[(u.ligand1=='BMP9')&(u.ligand2=='BMP10')]),('separated boxes',u[u.box_radius>1e-8]),('other boxes',u[u.box_radius<=1e-8]),*list(u.groupby('context'))]:
        for model in ['one','one_fit','two_fit','linear']:
            compare.append(dict(group=name,model=model,curves=len(q),test_points=6*len(q),mean_abs_error=q[model+'_mae'].mean(),median_curve_mae=q[model+'_mae'].median(),rmse=np.sqrt(q[model+'_mse'].mean()),better_than_fitted_one=(q[model+'_mae']<q.one_fit_mae-1.e-12).sum()))
    save(compare,'bmp_mixture_prediction')
if __name__=='__main__':main()
