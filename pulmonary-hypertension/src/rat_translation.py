"""Common orthologs and every control/case subset consistent with the two batch sizes."""
import sqlite3,math,hashlib
from itertools import combinations
from functools import lru_cache
from pathlib import Path
from common import S, np,pd,stats,save
from bioc import db
from rat_index import mapping,root,sha
from geo import geo,grab,meta

PLAN="a1be32f3a89b92a66d222026acff112761ed739f0d32869f8be6d312724916dd"
HCOP="cac18278fd4da21a99d613f0e6385bed0d4c32b0761a1baf8b379386cd8018ec"
HCOPFILE="human_rat_hcop_fifteen_column.txt.gz"

def orthology():
    p=Path('input')/HCOPFILE
    if not p.exists():p=grab("https://storage.googleapis.com/public-download-files/hcop/"+HCOPFILE)
    assert sha(p)==HCOP
    x=pd.read_table(p,dtype=str,keep_default_na=False).rename(columns={"human_ensembl_gene":"human","rat_ensembl_gene":"rat"})
    ok=x.support.str.split(',').map(lambda s: {'NCBI','Ensembl'}<=set(s))
    ok &= x.human.str.fullmatch("ENSG[0-9]+")&x.rat.str.fullmatch("ENSRNOG[0-9]+")
    d=x.loc[ok,['human','rat','human_symbol','human_entrez_gene']].drop_duplicates()
    d=d[~d.human.duplicated(keep=False)&~d.rat.duplicated(keep=False)].set_index("rat").sort_index()
    with sqlite3.connect("file:"+str(db("org.Hs.eg.db","3.21.0"))+"?mode=ro",uri=True)as conn:
        for term,name in [('GO:0030198','matrix'),('GO:0030199','collagen')]:
            ids={str(i[0]) for i in conn.execute("select distinct gene_id from genes inner join go_bp_all using (_id) where go_id=?",(term,))}
            d[name]=d.human_entrez_gene.isin(ids)
    d['seven']=d.human_symbol.isin(S)
    print("Pairs",ok.sum(),len(d),flush=True)
    return d

def human():
    x=meta(geo(240921))
    x.index=x.title.str.replace(r'^RV-(Control_|Compensated_|Decompensated_)',r'\1',regex=True)
    m=pd.read_excel(geo(240921,"processed-data-human.xlsx"),sheet_name=1,engine='calamine',index_col=0)
    assert set(m.columns)==set(x.index)
    return groups(x['primary disease_characterization'],m,'Normal RV','Decompensated RV')

def animal(n,f,j):
    x=meta(geo(n))
    x.index=x.title.str.extract(r"[\[\(]([^\]\)]+)[\]\)]",expand=False)
    m=pd.read_excel(geo(n,"processed-data-"+f+".xlsx"),sheet_name=j,engine="calamine",index_col=0)
    k="condition" if f=="mct" else "tissue type"
    return groups(x.loc[m.columns,k].str.lower(),m,"control rv",
             "late decompensated" if f=="mct" and j==1 else "decompensated rv")

def groups(lbl,m,base,condition):
    select=lbl.index[lbl.isin([base,condition])]
    c=m.loc[:,select]
    return c,lbl.loc[select].eq(condition).to_numpy()

def suhx():
    r=pd.read_csv("results/rat_runs.csv").query('reference=="rat"').sort_values("geo")
    key=mapping("rat").gene.str.replace(r"\.\d+$","",regex=True)
    x={}
    for code,checksum in zip(r.run,r.count_sha):
        f=root/(code+"_rat.tsv")
        assert sha(f)==checksum
        val=pd.read_table(f,index_col=0).est_counts
        x[code]=val.groupby(key).sum()
    return pd.DataFrame(x),r.group.eq("8 weeks").to_numpy()

def matrices():
    d=orthology()
    frames={};coverage=[]
    raw={"human":human(),"SuHx":suhx(),"MCT1":animal(240923,"mct",1),
         "MCT2":animal(240923,"mct",2),"band":animal(242014,"pab",1)}
    for (name,(m,g)),(n0,n1)in zip(raw.items(),[(13,13),(3,3),(10,6),(8,8),(5,4)]):
        assert len(g)==n0+n1 and g.sum()==n1 and m.index.is_unique and np.isfinite(m).all().all(),name
        cpm=1e6*m/m.sum()
        assert np.allclose(cpm.sum(),1.e6)
        var=cpm.T.std()>0
        ok=(cpm.ge(1).mean(axis=1)>=.25)&var
        good=cpm.loc[ok]
        if name=="human":
            good=good.rename(index=d.reset_index().set_index('human').rat.to_dict())
        x=np.log2(1+good).T
        coverage.append(dict(series=name,controls=n0,cases=n1,total=len(cpm),varying=var.sum(),filtered=len(x.columns),
                         matched=len(d.index.intersection(x.columns))))
        frames[name]=x,g
    d=d.loc[sorted(set(d.index).intersection(*(set(x.columns)for x,g in frames.values())))]
    frames={k:(x[d.index].to_numpy(dtype=float),g)for k,(x,g)in frames.items()}
    for row in coverage:
        row.update(common=len(d),matrix=int(d.matrix.sum()),collagen=int(d.collagen.sum()),seven=int(d.seven.sum()))
    save(coverage,"rat_common")
    print("Available",len(d),d[['matrix','collagen','seven']].sum().to_list(),flush=True)
    assert min(d[['matrix','collagen','seven']].sum())>0
    return d,frames

@lru_cache(None)
def mods(n,r):
    return np.array(list(combinations(range(n),r)),dtype=int).reshape(math.comb(n,r),r)

def count(scores,g):
    # Split the subjects into two halves. Superpose partial sums, including multiplicity.
    n=len(scores);k=int(sum(g));m=n//2
    obs=scores[g].sum();boundary=2*k*scores.mean()-obs
    lo=min(obs,boundary);hi=max(obs,boundary)
    e=1.e-10
    total=up=both=0
    for j in range(max(0,k-n+m),min(k,m)+1):
        a=scores[:m][mods(m,j)].sum(1)
        b=np.sort(scores[m:][mods(n-m,k-j)].sum(1))
        total+=len(a)*len(b)
        up+=int(np.sum(len(b)-np.searchsorted(b,obs-e-a,side="left")))
        both+=int(np.sum(len(b)-np.searchsorted(b,hi-e-a,side="left")+np.searchsorted(b,lo+e-a,side="right")))
    assert total==math.comb(n,k)
    if abs(obs-boundary)<=2*e:both=total
    if n<=16:
        z=scores[mods(n,k)].sum(1)
        assert np.sum(z>=obs-e)==up
        assert np.sum((z>=hi-e)|(z<=lo+e))==both
    assert 0<up<=total and 0<both<=total
    return dict(total=total,upper=up,two=both,p_up=up/total,p_two=both/total)

def score(x,g,mask):
    v=x[:,mask]
    s=v.std(axis=0,ddof=1)
    if not np.all(s>0):
        return dict(genes=len(s),constant=int(sum(s==0)),effect=np.nan,p_up=np.nan,p_two=np.nan)
    w=((v-v.mean(0))/s).mean(axis=1)
    return dict(genes=len(s),constant=0,effect=w[g].mean()-w[~g].mean(),
                c_mean=w[~g].mean(),t_mean=w[g].mean(),**count(w,g))

def run():
    assert sha("paper/plans/rat_translation.tex")==PLAN
    d,frames=matrices()
    rows=[];sens=[];changes=[];joint=[]
    tags=["matrix","collagen","seven"]
    for scale in ["log","rank"]:
        delta={}
        for name,(u,g) in frames.items():
            x=u if scale=="log" else stats.rankdata(u,axis=1)
            ids=np.arange(len(x))
            delta[name]=x[g].mean(0)-x[~g].mean(0)
            for tag in tags:
                mask=d[tag].to_numpy(bool)
                rows.append(dict(scale=scale,series=name,term=tag,**score(x,g,mask)))
                if scale=="log" and name.startswith("MCT"):
                    candidates=combinations(ids[~g],8) if name=="MCT1" else combinations(ids[g],6)
                    anchor=ids[g] if name=="MCT1" else ids[~g]
                    for r,idx in enumerate(candidates):
                        ix=np.sort(np.r_[anchor,list(idx)])
                        sens.append(dict(series=name,term=tag,subset=r+1,**score(x[ix],g[ix],mask)))
        for tag in ["common"]+tags:
            mask=d[tag].to_numpy(bool) if tag!="common" else np.ones(len(d),bool)
            v=delta["human"][mask]
            for name in list(frames)[1:]:
                t=delta[name][mask]
                changes.append(dict(scale=scale,series=name,term=tag,genes=len(v),human_up=(v>0).sum(),other_up=(t>0).sum(),
                            agree=(np.sign(t)==np.sign(v)).sum(),rho=stats.spearmanr(v,t).statistic,
                            both_positive=((t>0)&(v>0)).sum(),both_negative=((t<0)&(v<0)).sum()))
        for tag in tags:
            p=[a for a in rows if a['scale']==scale and a['term']==tag and a['series']in ['human','SuHx','MCT1']]
            assert len(p)==3
            joint.append(dict(scale=scale,term=tag,all_estimable=all(k["constant"]==0 for k in p),
                   p_upper=max(k["p_up"]for k in p)if all(k["constant"]==0 for k in p)else np.nan,
                   minimum=min(k["effect"]for k in p)if all(k["constant"]==0 for k in p)else np.nan))
    save(rows,"rat_translation")
    save(sens,"rat_subsets")
    save(changes,"rat_gene_changes")
    save(joint,"rat_joint")
    print(pd.DataFrame(joint).round(6).to_string(index=False),flush=True)

if __name__=="__main__":run()
