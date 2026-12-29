"""Rebuild restricted atlas extracts and plot measurements. Only the refresh needs pyarrow and PyMuPDF."""
from pathlib import Path
import json, hashlib, subprocess
from concurrent.futures import ThreadPoolExecutor
import numpy as np
import pandas as pd
ROOT=Path(__file__).resolve().parent
cache=ROOT/'.cache'
dest=ROOT/'inputs'
E='[OBSERVED MOUSE/FLY EXPERIMENT]'
def fetch(url,key):
    p=cache/key
    if not p.exists():
        p.parent.mkdir(exist_ok=True)
        s=p.with_suffix('.partial')
        subprocess.run(['curl','-fsSL','--retry','4',url,'-o',str(s)],check=True)
        s.rename(p)
    return p

def allen():
    url='https://api.brain-map.org/api/v2/data/query.json?criteria=model::'
    data=json.loads(fetch(url+'ApiConnectivity,rma::options%5Bnum_rows%24eqall%5D','allen').read_text())
    assert data['num_rows']==data['total_rows']
    df=pd.DataFrame(data['msg'])
    labels='ENTl ENTm DG CA3 CA1 SUB PRE ProS RSPv RSPd ACAd ILA ORBl PL VISp AUDp MOp BLA'.split()
    df=df[df.transgenic_line.isna() & df.structure_abbrev.isin(labels)].copy()
    df['sites']=df.injection_structures.str.count('/')+1
    v=df.sort_values(['sites','injection_volume','data_set_id'],ascending=[True,False,True]).groupby('structure_abbrev').head(2)
    ids=df.set_index('structure_abbrev').structure_id.to_dict()
    def task(row):
        ex=row.data_set_id
        a=json.loads(fetch(url+'ProjectionStructureUnionize,rma::criteria,%5Bsection_data_set_id%24eq'+str(ex)+'%5D,rma::options%5Bnum_rows%24eqall%5D','allen'+str(ex)).read_text())
        assert a['num_rows']==a['total_rows'] and a['num_rows']>0
        p=pd.DataFrame(a['msg'])
        sel=p[(~p.is_injection)&(p.hemisphere_id==3)].set_index('structure_id')
        return dict(source=row.structure_abbrev,experiment=ex,sites=row.sites,
            **{l:sel.loc[ids[l],'normalized_projection_volume'] if ids[l] in sel.index else np.nan for l in labels},evidence=E)
    with ThreadPoolExecutor(4) as pool:
        out=pd.DataFrame(pool.map(task,v.itertuples()))
    print('Allen',out.shape,out.isna().sum().sum(),flush=True)
    out.to_csv(dest/'allen.csv',index=False)

def fly():
    import pyarrow.feather as pf
    url='https://zenodo.org/records/10676866/files/'
    def load(name,key,md):
        file=fetch(url+name+'?download=1','fly_'+key)
        assert hashlib.md5(file.read_bytes()).hexdigest()==md
        return file
    ids=np.load(load('proofread_root_ids_783.npy','ids','e0e6c19732fd8c7a4e39a2d170105421')).ravel()
    def counts(k,md):
        tab=pf.read_table(load('per_neuron_neuropil_count_'+k+'_783.feather',k,md),memory_map=True)
        print(tab.shape,tab.column_names,flush=True)
        root=tab.column_names[0]
        import pyarrow.compute as pc,pyarrow as pa
        if pa.types.is_dictionary(tab[root].type):tab=tab.set_column(0,root,pc.dictionary_decode(tab[root]))
        d=tab.filter(pc.is_in(tab[root],value_set=pa.array(ids,type=tab[root].type))).to_pandas()
        return d.pivot_table(index=root,columns='neuropil',values='count',aggfunc='sum',fill_value=0,observed=True)
    out=counts('pre','90fcdb42c1ba05ed92820840fa1e6ba0')
    inp=counts('post','bb5999f10920ade803d9f37097a43a56')
    shared=inp.index.intersection(out.index)
    areas=inp.columns.intersection(out.columns).difference(['NA','UNASGD','unassigned','None'])
    a=inp.loc[shared,areas].to_numpy(float)
    b=out.loc[shared,areas].to_numpy(float)
    # Within-neuron input to output routing weighted equally per cell.
    w=(a/np.maximum(a.sum(1,keepdims=True),1)).T@(b/np.maximum(b.sum(1,keepdims=True),1))
    print(len(ids),len(shared),w.shape,w.sum(),areas[:5],flush=True)
    pd.DataFrame(w,columns=areas,index=areas).rename_axis('source').assign(evidence=E).to_csv(dest/'fly.csv',float_format='%.10g')

def roy():
    import pymupdf
    f=pymupdf.open(fetch('https://tonegawalab.mit.edu/wp-content/uploads/2025/08/316_Roy_Nature_2016.pdf','roy.pdf'))
    # Identify plot rectangles by x position in publisher PDF coordinates and use the ordinate tick spans.
    page=f[1]; bars=page.get_drawings()
    obs=[]
    for panel,left,maxy in [('1v',216,60),('1w_off',353,45),('1w_on',375,45),('1x',428,60)]:
        choices=sorted([x['rect'] for x in bars if left<x['rect'].x0<left+13 and 8<x['rect'].width<9 and 528<x['rect'].y1<531],key=lambda r:r.x0)
        assert len(choices)==2
        for group,r in zip(['control','AD'],choices):
            obs.append(dict(panel=panel,group=group,top_pt=r.y0,bottom_pt=r.y1,span_pt=50.,max_tick=maxy,evidence=E))
    pd.DataFrame(obs).to_csv(dest/'roy.csv',index=False)
if __name__=='__main__':roy();allen();fly()
