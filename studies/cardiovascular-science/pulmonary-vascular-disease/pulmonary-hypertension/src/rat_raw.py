"""Independent checks of the array background and external role of the panel."""
from pathlib import Path
from geo import grab,geo,meta
from common import np,pd,S,save,stats,standard
from suhx import ann,assignment
import hashlib,gzip,sys,re
plan='c9c3afdb8dd8fafc9e92906dad47f71451cc9a300f0712d945841d3a84671993'
def download():
    assert hashlib.sha256(Path('paper/plans/rat_arrays.tex').read_bytes()).hexdigest()==plan
    sheet=geo(273007,'QuantMatrix.xlsx')
    p=geo(42579,'normalized_log10_test_vs_ref.txt.gz')
    h=meta(geo(42579)).set_index("geo_accession")
    h["arm"]=h.title.str.replace(r" RV Animal.*","",regex=True)
    h["rat"]=h.source_name_ch1
    url=next(k for k in h.columns if k.startswith("supplementary_file"))
    files={}
    for i,(ident,t) in enumerate(h.iterrows()):
        loc=t[url].replace('ftp:','https:')
        assert loc.startswith("https://ftp.ncbi.nlm.nih.gov/geo/samples/") and ident in loc and loc.endswith('.gpr.gz')
        files[ident]=grab(loc)
        if i%10==0:print("Raw files",i+1,flush=True)
    return h,files,p,sheet


def measures(x,arm,genes,method):
    t=x.loc[arm.isin(['SuHx','Hypoxia']),genes]
    labels=arm.loc[t.index]
    order=t.index[np.argsort((labels!="SuHx").astype(int),kind="stable")]
    t=standard(t.loc[order])
    assert np.isfinite(t).all().all() and len(t)==12
    s=t.mean(axis=1).to_numpy()
    stat=assignment()@s
    return dict(method=method,genes=len(genes),difference=stat[0],exact=(abs(stat)>=abs(stat[0])-1e-10).mean(),
                auc=stats.mannwhitneyu(s[:6],s[6:]).statistic/36)

def arrays():
    m,files,path,_=download()
    g=ann()
    pos=pd.read_table("cache/geo/platform4135.table.gz",index_col=0,usecols=['ID','ROW','COL','SPOT_ID'],keep_default_na=False)
    coords=pos.reset_index().set_index(['ROW','COL']).ID
    assert coords.index.is_unique
    target=g[g.isin(S)]
    assert set(target)==set(S)-{'YAP1'}
    orig=pd.read_table(geo(42579),index_col=0,comment="!")
    ds=pd.read_table(path,skiprows=5,keep_default_na=False,na_values=[''],low_memory=False)
    assert ds.loc[0,'HxRV_20_1.gpr']=='GSE42579'
    ds['HxRV_20_1.gpr']=pd.to_numeric(ds['HxRV_20_1.gpr'].replace('GSE42579',np.nan))
    assert len(ds)==len(pos)
    rows=[];spots=[];calc=[]
    def align(df,group):
        # The series can reorder repeated instances of the same probe.
        idx=np.flatnonzero(group)
        key=pos.SPOT_ID.reindex(spotid[idx]).to_numpy(dtype=str)
        vals=df[idx]
        return vals[np.lexsort([vals,key])]
    for gsm,p in files.items():
        key=p.name.split('_',1)[1][:-3]
        a=pd.read_table(p,skiprows=31,low_memory=False,keep_default_na=False,
                usecols=['ID','Row','Column','F635 Median','F532 Median','B635 Median','B532 Median',
                         'F635 Mean','F532 Mean','B635 Mean','B532 Mean','Flags'])
        assert len(a)==len(ds)
        same=(a.ID.eq(ds.ID_REF.fillna('')) | (a.ID.isin(['NA',''])&ds.ID_REF.isna()))
        assert same.mean()>.99
        ix=pd.MultiIndex.from_frame(a[['Row','Column']])
        match=coords.reindex(ix)
        assert not match.isna().any() and match.is_unique
        spotid=match.to_numpy()
        panel=np.isin(spotid,target.index)
        assert np.all(a.ID[panel].to_numpy()==pos.SPOT_ID.reindex(spotid[panel]).to_numpy())
        obs=ds[key].notna()
        # The platform uses coordinates. The supplementary table follows the raw order.
        original=orig[gsm].reindex(spotid).to_numpy()
        delta=np.isclose(original,ds[key].to_numpy(dtype=float),atol=5e-8,rtol=0,equal_nan=True)
        retained=np.isin(spotid,orig.index)
        from_sheet=ds[key].to_numpy(dtype=float)
        match_sorted=np.isclose(align(original,retained),align(from_sheet,retained),rtol=0,atol=5e-8,equal_nan=True)
        match_panel=np.isclose(align(original,panel),align(from_sheet,panel),rtol=0,atol=5e-8,equal_nan=True)
        assert match_panel.all()
        for label in ('Median','Mean'):
            red=a[f"F635 {label}"]-a[f"B635 {label}"]
            green=a[f"F532 {label}"]-a[f"B532 {label}"]
            both=(red>0)&(green>0)
            rows.append(dict(file=gsm,pilot=gsm=='GSM1045393',summary=label,spots=len(a),observed=obs.sum(),
                       positive=both.sum(),positive_but_missing=(both&~obs).sum(),
                       nonpositive_but_recorded=(~both&obs).sum(),raw_id_order=same.sum(),
                       coordinate_equal=delta[retained].sum(),reordered_equal=match_sorted.sum(),
                       retained=retained.sum(),panel_spots=panel.sum(),coordinate_panel=delta[panel].sum(),aligned_panel=match_panel.sum()))
            if label!='Median':continue
            for i in np.flatnonzero(np.isin(spotid,target[target=="WWTR1"].index)):
                spots.append(dict(file=gsm,rat=m.at[gsm,'rat'],arm=m.at[gsm,'arm'],feature=spotid[i],
                          raw_id=a.ID[i],r=a.loc[i,'F635 Median'],rb=a.loc[i,'B635 Median'],
                          g=a.loc[i,'F532 Median'],gb=a.loc[i,'B532 Median'],net_red=red[i],net_green=green[i],
                          flag=a.Flags[i],reported=ds.loc[i,key]))
            for off in (1,16,50,100,0):
                if off>0:
                    ar=red.clip(lower=0)+off;ag=green.clip(lower=0)+off
                else:
                    ar=a['F635 Median'];ag=a['F532 Median']
                assert ar[panel].min()>0 and ag[panel].min()>0
                t=np.log2(ar[panel]/ag[panel])
                ref=np.log2(ar[ar.gt(0)&ag.gt(0)]/ag[ar.gt(0)&ag.gt(0)]).median()
                s=pd.Series(t.to_numpy()-ref,index=spotid[panel]).groupby(target).median()
                calc.append(dict(file=gsm,method=str(off) if off else "foreground",**s.to_dict()))
    qc=pd.DataFrame(rows)
    save(qc,'rat_spots')
    save(spots,'rat_wwtr1')
    result=[]
    for method,df in pd.DataFrame(calc).groupby("method"):
        a=df.set_index('file').drop(columns='method').groupby(m.rat).mean()
        arms=m.groupby("rat").arm.first()
        for genes in ([k for k in S if k not in ('YAP1','WWTR1')],[k for k in S if k!='YAP1']):
            result.append(measures(a,arms,genes,method))
    save(result,'rat_offset')
    print(qc.groupby(['pilot','summary'])[['spots','observed','positive_but_missing','nonpositive_but_recorded','reordered_equal','panel_spots','aligned_panel']].sum().to_string())
    print(pd.DataFrame(result).round(5).to_string(index=False))
if __name__=="__main__":
    arrays()

