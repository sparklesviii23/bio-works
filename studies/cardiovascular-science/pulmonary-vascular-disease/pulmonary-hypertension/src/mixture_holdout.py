"""Grouped interpolation stress tests on published BMP profiles. No treatment or molecular design."""
from mixtures import loadmat,getfile,np,pd,save,qdist
from scipy.optimize import linprog

def data():
    info=loadmat(getfile("P_data_processed.mat"),simplify_cells=True)['P_data_processed']
    features=[];truth=[];out=[];raw=[];trace=[]
    for name,g in info.items():
        m=g['median'];d=m['rescaled'][:,:,-1]
        scale=d[10:65,1:].max()
        anchor_scale=d[10:65][:,[1,5,9]].max()
        c=m['exp_info']['conc']
        for h in range(10,65):
            i,j=m['lig_nos'][h]-1
            X=c[i,1:]/c[i,1];Y=c[j,1:][::-1]/c[j,1]
            a,b=m['lig_labels'][[i,j]]
            pair=a+' + '+b
            if 'raw' in m:
                z=m['raw'][h,1:,:-1]
                allraw=m['raw'][10:65,1:,:-1]
                s=np.nanmax(np.nanmedian(allraw,axis=2))
                complete=z[:,np.isfinite(z).all(axis=0)]
                l,u=np.nanmin(z,axis=1)/s,np.nanmax(z,axis=1)/s
                if np.isfinite(l).all() and complete.shape[1]:
                    radius=qdist(l,u)
                    raw.append(dict(context=name,pair=pair,kind='self' if i==j else 'distinct',complete=complete.shape[1],raw_box_radius=radius,min_radius_complete=min(qdist(w/s,w/s) for w in complete.T)))
                if (a,b)==('BMP4','BMP10') and name=='d1':
                    z=m['rescaled'][h,1:,:-1]/scale
                    for t in range(9):trace.append(dict(point=t+1,source_context=name,pair=pair,raw_min=l[t],raw_median=np.nanmedian(m['raw'][h,t+1,:-1])/s,raw_max=u[t],low=np.nanmin(z[t]),median=np.nanmedian(z[t]),high=np.nanmax(z[t])))
            if i==j:continue
            u=d[h,1:]/anchor_scale
            # Every model sees the three anchors at positions 1, 5 and 9 only.
            features.append([*u[[0,4,8]],*X,*Y])
            truth.append(u)
            out.append(dict(context=name,pair=pair,lig1=a,lig2=b,convert=anchor_scale/scale))
    r=pd.DataFrame(raw)
    save(r,'bmp_unscaled')
    save(trace,'bmp_profile_example')
    return pd.DataFrame(out),np.array(features),np.array(truth)

def models(features,params):
    A=features[:,0,None,None];C=features[:,1,None,None];B=features[:,2,None,None]
    X=features[:,None,3:12];Y=features[:,None,12:]
    G=params[None,:,None]
    k=(1+G)*np.maximum(0,(A+B)/C-1)
    two=(1+G)*(A*X/(1+G*X+k*Y)+B*Y/(1+G*Y+k*X))
    t=np.minimum(X,Y)
    start=np.where(np.arange(9)<=4,A,B)
    anchored=start+(C-start)*(1+G)*t/(1+G*t)
    line=start+(C-start)*(1-abs(np.arange(9)-4)/4)
    for p in (two,anchored,line):
        assert np.allclose(p[:,:,0],A[:,:,0]) and np.allclose(p[:,:,8],B[:,:,0])
    return {'two':two,'anchored':anchored,'linear':line}

def main():
    d,F,Y=data();assert len(d)==315
    mask=[1,2,3,5,6,7]
    P=np.logspace(-3,6,91)
    pred=models(F,P)
    ae={k:abs(v-Y[:,None,:])[:,:,mask].mean(axis=-1) for k,v in pred.items()}
    curves=[];folds=[]
    for mode in ['context','pair','both']:
        for keys,g in d.groupby([mode] if mode!='both' else ['context','pair']):
            train=(~d.context.isin(g.context) if mode!='pair' else np.ones(len(d),bool)) & (~d.pair.isin(g.pair) if mode!='context' else np.ones(len(d),bool))
            assert not train[g.index].any()
            assert train.sum()=={'both':264,'pair':308,'context':270}[mode]
            for k,err in ae.items():
                opt=int(np.argmin(err[train].mean(axis=0)))
                folds.append(dict(fold=mode,key=' / '.join(keys),fit=k,training=int(train.sum()),testing=len(g),parameter=P[opt] if k!='linear' else None,train_mae=err[train,opt].mean()))
                for n in g.index:
                    delta=(pred[k][n,opt,mask]-Y[n,mask])*d.convert[n]
                    curves.append(dict(context=d.context[n],pair=d.pair[n],fold=mode,model=k,mae=abs(delta).mean(),mse=(delta**2).mean()))
    save(folds,'bmp_fit_parameters')
    df=pd.DataFrame(curves)
    assert len(df)==315*3*3
    summary=[]
    for (mode,k),z in df.groupby(['fold','model']):
        ref=df[(df.fold==mode)&(df.model=='linear')]
        assert list(ref.context)==list(z.context) and list(ref.pair)==list(z.pair)
        summary.append(dict(fold=mode,model=k,n_curves=len(z),points=6*len(z),mae=z.mae.mean(),rmse=np.sqrt(z.mse.mean()),median=z.mae.median(),beats_linear=(z.mae.to_numpy()<ref.mae.to_numpy()-1.e-10).sum(),better_contexts=(z.groupby('context').mae.mean()<ref.groupby('context').mae.mean()-1.e-10).sum()))
    save(summary,'bmp_grouped_holdout')
    h=df[df.fold=='both'].groupby(['context','model']).mae.mean().unstack()
    save(h.reset_index(),'bmp_grouped_contexts')
if __name__=='__main__':main()
