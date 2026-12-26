"""Right ventricle counts, reference comparison and sample recovery for GSE273007."""
from common import S, np, pd, stats, standard, save
from geo import meta,geo
from rat_index import *
from rat_quant import run as quantify
from itertools import permutations, combinations
import json

pair_digest="4aa4e743339b7e6f9d719a397f958dc11860881b772513c53a9d2a51818a1304"
aliases={"Ccn2":"Ctgf","Ccn1":"Cyr61"}
targets=[k.capitalize() for k in S]
def workbook():
    assert sha("paper/plans/rat_pair.tex")==pair_digest
    b=pd.read_excel(geo(273007,'QuantMatrix.xlsx'),engine='calamine',index_col=0,keep_default_na=False).T
    assert (b.index.str.contains('ControlRV')).tolist()==[True]*3+[False]*3
    assert (b.index.str.contains('Decompensated RV')).tolist()==[False]*3+[True]*3
    b.index=b.index.str.extract(r"FG2015_(\d+)",expand=False)
    assert b.index.to_list()==[str(i) for i in range(31,37)]
    assert b.columns.is_unique and "" in b and b.shape==(6,12959)
    m=meta(geo(273007))
    assert m.organism_ch1.eq("Rattus norvegicus").all()
    assert m.data_processing_23.str.contains("GRCm38.p6",regex=False).all()
    m["experiment_accession"]=m.relation_39.str.extract("(SRX[0-9]+)",expand=False)
    m=m.merge(runs().reset_index(),on="experiment_accession",validate="1:1").sort_values("geo_accession")
    assert m.time.to_list()==["Day0"]*3+["8 weeks"]*3
    m["column"]=m.description.str.extract(r"FG2015_(\d+)",expand=False)
    assert m["column"].to_list()==["31","32","33","34","34","34"]
    return b,m.set_index("run_accession")

def cleanmap(x):
    ids=x.dropna().drop_duplicates().set_index('symbol')
    return ids[~ids.index.duplicated(keep=False)].gene

def aggregate(maps,m,info):
    frames={}
    rows=[]
    for key in spec:
        byname=cleanmap(maps[key])
        assert set(targets)<=set(byname.index)
        vals=[]
        for run,r in m.iterrows():
            dat=pd.read_table(root/(run+"_"+key+".tsv"),index_col=0)
            assert dat.index.is_unique and set(dat.index)==set(maps[key].index)
            assert np.isfinite(dat.to_numpy()).all()
            assert (dat[['est_counts','tpm']]>=0).all().all()
            u=info[run]
            d=u[key]
            assert u['pairs']==r.read_count
            total=dat[['est_counts','tpm']].sum()
            assert np.isclose(total.tpm,1e6,rtol=2e-5)
            x=dat[['est_counts','tpm']].groupby(maps[key].gene).sum()
            assert np.allclose(x.sum(),total)
            v=x.loc[byname].copy()
            v.index=byname.index
            v=1e6*v/total
            vals.append(v)
            rows.append(dict(run=run,geo=r.geo_accession,reported_column=r.column,group=r.time,
                             reference=key,release=spec[key][0],pairs=u["pairs"],bases_1=u["bases_1"],
                             bases_2=u["bases_2"],estimated=total.est_counts,
                             assigned=d["n_pseudoaligned"],unique=d["n_unique"],
                             assigned_fraction=d["n_pseudoaligned"]/u["pairs"],
                             unique_fraction=d["n_unique"]/u["pairs"],
                             retained_fraction=v.est_counts.sum()/1e6,targets=d['n_targets'],
                             gene_ids=len(x),unambiguous_names=len(v),kallisto=d["kallisto_version"],
                             toolkit=u["sra"],url=url(run),bytes=u['bytes'],etag=u['tag'],sha256=u['sha256'],
                             reference_sha=d['reference'],index_sha=d['index'],count_sha=d['abundance'],
                             engine_sha=u['engine'],plan=u['plan'],pair_plan=pair_digest))
        for col in ['est_counts','tpm']:
            frames[(key,col)]=pd.DataFrame([v[col] for v in vals],index=m.index)
    save(rows,"rat_runs")
    return frames

def assignment(y,cols):
    hits=[]
    leave=[]
    assert y.index.is_unique and len(y)==6
    cols=list(cols)
    for dropped in [""]+list(y.index):
        w=y[cols].drop(index=[dropped] if dropped else [])
        d=np.array([i>=3 for i,k in enumerate(y.index) if k!=dropped])
        z=standard(w)
        nvar=z.notna().all().sum()
        if nvar!=len(cols):
            gap=np.nan
            prob=np.nan
        else:
            score=z.mean(axis=1).to_numpy()
            gap=score[d].mean()-score[~d].mean()
            a=np.array(list(combinations(range(len(w)),d.sum())))
            sign=np.full((len(a),len(w)),-1/(~d).sum())
            sign[np.arange(len(a))[:,None],a]=1/d.sum()
            assert np.isclose((sign@score)[-1],gap)
            prob=(np.abs(sign@score)>=abs(gap)-1e-10).mean()
            assert dropped or prob>=.1
        rec=dict(drop=dropped,genes=len(cols),variable=nvar,delta=gap,p=prob)
        leave.append(rec)
        if not dropped:hits.append(rec)
    return hits[0],leave

def contrasts(frames):
    summaries=[]
    leaves=[]
    measurements=[]
    for (key,col),frame in frames.items():
        cols=[aliases.get(g,g) if key=='workbook' else g for g in targets]
        assert set(cols)<=set(frame.columns)
        y=frame.loc[:,cols].copy()
        y.columns=targets
        for label,row in y.iterrows():
            measurements.append(dict(source=key,measure=col,sample=label,**row.to_dict()))
        y=np.log2(1+y)
        for group,genes in [('seven',targets),('five',targets[2:])]+[(g,[g]) for g in targets]:
            rec,v=assignment(y,genes)
            meta=dict(source=key,measure=col,panel=group)
            drops=np.array([r['delta'] for r in v[1:]],float)
            d=np.nanmin(drops) if np.isfinite(drops).any() else np.nan
            u=np.nanmax(drops) if np.isfinite(drops).any() else np.nan
            diff=y.iloc[3:][genes].to_numpy().mean()-y.iloc[:3][genes].to_numpy().mean()
            summaries.append(dict(**meta,**rec,log2_difference=diff,drop_min=d,drop_max=u,valid_drops=np.isfinite(drops).sum()))
            leaves.extend(dict(**meta,**r) for r in v[1:])
    save(summaries,"rat_panel")
    save(leaves,"rat_leave")
    save(measurements,"rat_measurements")

def pairing(b,frames):
    common=sorted(set(b.columns).intersection(*(set(f.columns) for f in frames.values())))
    panels=np.array([hashlib.sha256(s.encode()).digest()[0]%2 for s in common])
    perms=np.array(list(permutations(range(6))))
    pairs=[]
    rows=[]
    def resid(a):
        v=np.log2(1+a)
        return v-v.mean(axis=0)
    for part in ('all','even','odd'):
        genes=common if part=='all' else [k for k,t in zip(common,panels) if t==int(part=='odd')]
        book=b[genes].to_numpy()
        for (ref,col),f in frames.items():
            raw=f[genes].to_numpy()
            refc=np.corrcoef(resid(raw),resid(book))[:6,6:]
            zeros=(raw==0).astype(int)@(book==0).astype(int).T
            for i,j in np.ndindex(6,6):
                pairs.append(dict(source=ref,measure=col,part=part,run=f.index[i],column=b.index[j],r=refc[i,j],
                                  joint_zero=zeros[i,j],raw_zero=(raw[i]==0).sum(),workbook_zero=(book[j]==0).sum()))
            for method,matrix in [('correlation',refc),('joint_zeros',zeros)]:
                scores=matrix[np.arange(6)[None,:],perms].sum(axis=1)
                order=np.argsort(-scores,kind='stable')
                best=scores[order[0]]
                t=perms[order[0]]
                rows.append(dict(reference=ref,measure=col,part=part,genes=len(genes),method=method,
                              run_order=" ".join(f.index),optimal=" ".join(b.index[t]),
                              sum_best=best,mean_best=best/6,second=scores[order[1]],gap=best-scores[order[1]],
                              ties=(scores>=best-1.e-10).sum(),
                              group_errors=((t>=3)!=(np.arange(6)>=3)).sum(),
                              own_best=(matrix[np.arange(6),t]==matrix.max(axis=1)).sum(),
                              mean_diagonal=scores[0]/6,rank_diagonal=1+(scores>scores[0]+1e-10).sum(),
                              diagonal_tail=(scores>=scores[0]-1e-10).mean()))
    save(rows,"rat_pairs")
    save(pairs,"rat_identity")

older={
 ("rat",96):("rattus_norvegicus","Rattus_norvegicus.Rnor_6.0","1c48e81a753d2181aa4acb0ac3e0441ced80e9c60cd3f328dbc620dedd267741"),
 ("mouse",96):("mus_musculus","Mus_musculus.GRCm38","ac4a48822094551a522610924211fc9cc9c7a01467e819151afe67461d4bd273"),
 ("rat",102):("rattus_norvegicus","Rattus_norvegicus.Rnor_6.0","a58098b2577aa0fdd017c7fb1eace785ab27b02e60ee164970d609f26519d4b4")
}
def vocabulary(b,maps):
    bydate={(k,spec[k][0]):v for k,v in maps.items()}
    for (sp,rel),(genus,file,digest) in older.items():
        name=file+".cdna.all.fa.gz"
        p=grab(f"https://ftp.ensembl.org/pub/release-{rel}/fasta/{genus}/cdna/{name}",str(rel)+"_"+name)
        assert sha(p)==digest
        bydate[sp,rel]=mapping(sp,p)
    names=set(b.columns)-{""}
    rows=[]
    alternatives=[]
    for rat,mouse in [(110,102),(96,96),(102,102)]:
        x=bydate['rat',rat]
        y=bydate['mouse',mouse]
        r=set(x.symbol.dropna())
        t=set(y.symbol.dropna())
        shared=sorted(names&r&t)
        for omit in (False,True):
            subset=sorted(k for k in names if not omit or not (k.lower().startswith("mt-") or k=="ND1"))
            w=b[subset].sum().astype(float)
            for fold in (False,True):
                lookup=(lambda k:k.casefold()) if fold else (lambda k:k)
                rs=set(map(lookup,r));ms=set(map(lookup,t))
                ar=w.index.map(lookup).isin(rs)
                am=w.index.map(lookup).isin(ms)
                alternatives.append(dict(rat=rat,mouse=mouse,omit_mt_and_ND1=omit,ignore_case=fold,
                    names=len(subset),fraction_of_labeled_counts=w.sum()/b[sorted(names)].sum().sum(),
                    rat_names=int(ar.sum()),mouse_names=int(am.sum()),both=int((ar&am).sum()),
                    matched_rat=w[ar].sum()/w.sum(),matched_mouse=w[am].sum()/w.sum(),
                    common=w[ar&am].sum()/w.sum(),neither=w[~ar&~am].sum()/w.sum()))
        a=set(cleanmap(x).index)
        c=set(cleanmap(y).index)
        rows.append(dict(rat=rat,mouse=mouse,labels=len(names),rat_total=len(r),mouse_total=len(t),
                          rat_exact=len(names&r),mouse_exact=len(names&t),rat_only=len(names&(r-t)),
                          mouse_only=len(names&(t-r)),common=len(shared),both_unique=len(names&a&c),
                          absent=len(names-(r|t)),unlabeled=int('' in b.columns),rat_count_fraction=b[list(sorted(names&r))].to_numpy().sum()/b.to_numpy().sum(),
                          mouse_count_fraction=b[list(sorted(names&t))].to_numpy().sum()/b.to_numpy().sum()))
    assert rows[0]['common']==10753
    save(rows,"rat_labels")
    save(alternatives,"rat_capitals")
    return pd.DataFrame(rows)

def run():
    b,m=workbook()
    maps={k:mapping(k) for k in spec}
    vocabulary(b,maps)
    info={r["run"]:r for r in quantify()}
    validation=json.loads((root/"check.json").read_text())
    assert len(validation)==2
    for v in validation:
        assert v["engine"]==sha("src/paired_stream.cpp")
        assert v["sra_sha"]==info[v["run"]]["sha256"]
        assert v["pairs"]==20000 and v["transcript_count"]==len(maps[v["reference"]])
        assert v["max_abs_counts"]<=1e-6 and v["max_abs_tpm"]<=1e-6
    save(validation,"rat_stream")
    frames=aggregate(maps,m,info)
    paper=1e6*b.div(b.sum(axis=1),axis=0)
    pairing(paper,frames)
    frames['workbook','estimated_count']=paper
    contrasts(frames)

if __name__=="__main__":
    run()
