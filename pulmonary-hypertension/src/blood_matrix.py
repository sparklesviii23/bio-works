"""Independent check of three series matrices, 12 predictors and two derived scores."""
import gzip
from itertools import product
from common import S, PR, np, pd, stats, save, sc, standard, estimate, bh
from geo import geo, grab, meta
from sklearn.model_selection import GridSearchCV,KFold
from sklearn.preprocessing import StandardScaler
from sklearn.pipeline import Pipeline
from sklearn.linear_model import Lasso, Ridge
from sklearn.metrics import r2_score

G="INHBA INHBB SMAD1 SMAD2 SMAD3 SMAD5 ID1 ID3 ACVR2A ACVR2B ACVR1B TGFBR1".split()
D={"lock":S,"reserve":["BMPR2","ACVRL1","ENG"]}
ids=[33463,113439,117261]
w=PR/"wall1"
mapping={33463:("disease status",["control"],["Idiopathic Pulmonary Arterial Hypertension","Scleroderma with Pulmonary Arterial Hypertension"]),
         113439:("disease state",["normal control"],["idiopathic PAH patient","patient with PAH and CHD","patient with PAH and CTD"]),
         117261:("clinical_group",["FD"],["all PAH"])}

def array(n):
    p=6947 if n==33463 else 6244
    path=grab(f"https://ftp.ncbi.nlm.nih.gov/geo/platforms/GPL6nnn/GPL{p}/annot/GPL{p}.annot.gz")
    with gzip.open(path,"rt",errors="replace") as f:
        for line in f:
            if line.startswith("!platform_table_begin"):break
        annot=pd.read_csv(f,sep="\t",usecols=["ID","Gene symbol","Gene ID"],comment="!",dtype=str).set_index("ID")
    t=geo(n)
    m=meta(t).set_index("geo_accession")
    with gzip.open(t,"rt") as f:
        for line in f:
            if line.startswith("!series_matrix_table_begin"):break
        x=pd.read_csv(f,sep="\t",index_col=0,comment="!")
    x.index=x.index.astype(str)
    assert (x.columns==m.index).all() and x.index.is_unique and annot.index.is_unique
    key,control,case=mapping[n]
    m=m[m[key].isin(control+case)]
    y=m[key].isin(case).astype(int)
    annot=annot.loc[annot.index.isin(x.index)]
    names=annot['Gene symbol'].replace({"CTGF":"CCN2","CYR61":"CCN1"})
    if p==6244:
        for probe,name,number in [("8139207","INHBA","3624"),("8044927","INHBB","3625")]:
            assert names[probe]=="///".join([name]*2)
            assert annot.at[probe,"Gene ID"]=="///".join([number]*2)
            names.loc[probe]=name
    names=names[names.isin(G+S+D["reserve"])]
    x=x.loc[names.index,m.index]
    assert np.isfinite(x).all().all()
    z=x.groupby(names).mean().T
    assert len(z.columns)==22 and z.index.equals(y.index)
    a=pd.read_csv(w/"legacy/expression.csv").query('study==@n').set_index('sample')
    assert set(a.index)==set(y.index) and a.loc[y.index,"case"].equals(y)
    if n==117261:
        a['INHBA']=pd.read_csv(w/'inhba.csv',index_col=0).INHBA
    rows=[]
    for gene in z:
        old=a.loc[y.index,gene]
        covered=old.notna().sum()
        assert covered in [0,len(z)]
        diff=(old-z[gene]).abs().max()
        rows.append(dict(study=n,gene=gene,probes=" ".join(sorted(names.index[names==gene])),cases=y.sum(),controls=len(y)-y.sum(),
                         archived=covered,additional=len(z)-covered,difference=diff))
        if covered:assert diff<1e-10,(n,gene,diff)
    for k,g in D.items():z[k]=sc(z,g)
    z["case"]=y
    z["type"]=m[key]
    return z,rows

def train(z):
    old=pd.read_csv(w/'results/blood.csv',index_col=0)
    coeff=pd.read_csv(w/'results/lasso.csv')
    b=z[0].query('case==1')
    assert b.index.equals(old.index)
    values=[]
    weights={}
    for k in D:
        assert np.allclose(old[k],b[k],rtol=0,atol=2e-14)
        o=np.zeros(len(b))
        L=[]
        kfold=KFold(6,shuffle=True,random_state=42)
        for j,(i,h) in enumerate(kfold.split(b)):
            pipe=Pipeline([("scale",StandardScaler()),("model",Lasso(max_iter=10000))])
            search=GridSearchCV(pipe,dict(model__alpha=np.geomspace(.01,1,20)),scoring="neg_mean_squared_error",cv=5)
            search.fit(b[G].values[i],b[k].values[i])
            o[h]=search.predict(b[G].values[h])
            L.append(search.best_estimator_.named_steps["model"].coef_)
        contrast=coeff.query("target==@k").pivot(index='fold',columns='feature',values='coefficient')[G]
        dc=np.max(np.abs(np.asarray(L)-contrast.values))
        dv=max(abs(o-old[k+"_oof"]))
        assert max(dc,dv)<1e-9,(k,dc,dv)
        weights[k]=pd.Series(np.mean(L,axis=0),index=G)
        values.append(dict(score=k,n=len(b),max_prediction_error=dv,max_coefficient_error=dc,coefficients=contrast.size,
                       r2=r2_score(b[k],o),rho=stats.spearmanr(o,b[k]).statistic))
    save(values,"blood_lasso")
    return weights

def transfers(z,coef):
    compare=pd.read_csv(w/"results/transfer.csv")
    rows=[]
    for n,d in zip(ids[1:],z[1:]):
        b=d[d.case==1]
        bad=G[:2] if n==113439 else G[1:2]
        x=standard(b[G])
        for k,q in coef.items():
            for kind,drop in [("archive",bad),("shared",G[:2]),("unique",[])]:
                scores=x.drop(columns=drop) @ q.drop(drop)
                rho=stats.spearmanr(scores,b[k]).statistic
                if kind=="archive":
                    assert abs(rho-compare.query('study==@n and target==@k').rho.item())<1e-12
                rows.append(dict(target=k,study=n,mode=kind,missing=" ".join(drop),n=len(b),rho=rho,
                                 pearson=np.corrcoef(scores,b[k])[0,1]))
    save(rows,"blood_transfer")

def contrast(z):
    rows=[]
    for n,d in zip(ids,z):
        for k in D:
            for group in ["all"]+sorted(d.loc[d.case==1,"type"].unique()):
                if n==117261 and group!='all':continue
                h=d.loc[(d.case==0)|(d.type==group)|(group=="all")]
                rows.append(dict(study=n,group=group,target=k,cases=h.case.sum(),**estimate(h[k],h.case)))
    out=pd.DataFrame(rows)
    out['q']=bh(out.p)
    save(out,"blood_groups")

def assemble():
    z,r=zip(*(array(n) for n in ids))
    save(sum(r,[]),"blood_probe")
    return z

def run():
    z=assemble()
    transfers(z,train(z))
    contrast(z)

if __name__=="__main__":run()

