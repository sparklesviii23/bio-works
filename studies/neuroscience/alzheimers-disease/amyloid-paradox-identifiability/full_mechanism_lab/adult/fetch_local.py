"""[OBSERVED HUMAN SINGLE-CELL/TISSUE] Compact extracts, with participant labels removed."""
from pathlib import Path
import pandas as pd
import numpy as np
import openpyxl
import re
import hashlib

HERE=Path(__file__).resolve().parent
DST=HERE/'data'
SRC=HERE.parents[1]/'mechanism_discovery'/'data'
E='[OBSERVED HUMAN SINGLE-CELL/TISSUE]'
P='[INFERRED PHYSICAL BOUND]'

def sheet(file,name):
    w=openpyxl.load_workbook(file,read_only=True,data_only=True)
    rows=iter(w[name].values)
    header=[str(v).strip() for v in next(rows)]
    df=pd.DataFrame(rows,columns=header)
    w.close()
    out=df.loc[:,~df.columns.duplicated()].copy()
    out.index=out.iloc[:,0].astype(str).str.extract(r'(\d+)',expand=False).astype('Float64')
    out=out[out.index.notna()]
    assert out.index.is_unique, (file,name)
    out.columns=out.columns.str.lower()
    return out.apply(pd.to_numeric,errors='coerce')

def save(df,name,tag=E):
    df.assign(evidence=tag).to_csv(DST/(name+'.csv'),index=False,float_format='%.12g')

def build():
    DST.mkdir(exist_ok=True)
    mayo=SRC/'mayo';dlbs=SRC/'dlbs';graph=SRC/'enigma'
    save(pd.read_csv(mayo/'figure4.csv'),'mayo_autopsy')
    save(pd.read_csv(mayo/'figure2.csv'),'mayo_gam',P)
    names=(graph/'strucLabels_ctx.csv').read_text().strip().split(',')
    assert names==(graph/'funcLabels_ctx.csv').read_text().strip().split(',')
    labels=[x[2:].lower() for x in names]
    assert labels[:34]==labels[34:]
    for desc in ['struc','func']:
        d=pd.read_csv(graph/(desc+'Matrix_ctx.csv'),header=None)
        d.columns=names
        save(d.assign(node=names),desc)
    v=pd.read_csv(dlbs/'participants.tsv',sep='\t')
    v.index=v.participant_id.str.extract(r'(\d+)',expand=False).astype(int)
    assert v.index.is_unique
    z=pd.DataFrame(index=v.index)
    z['tau_years']=pd.to_numeric(v.AgePETTau_W3,errors='coerce')-pd.to_numeric(v.AgePETTau_W2,errors='coerce')
    z['age2']=pd.to_numeric(v.AgePETTau_W2,errors='coerce')
    z['f']=v.Sex.str.lower().eq('f').astype(int)
    rois={}
    for i in [2,3]:
        tau=sheet(dlbs/'Template18_Tau.xlsx',f'wave{i}')
        amy=sheet(dlbs/'Template17_Amyloid.xlsx',f'Wave{i}')
        cog=sheet(dlbs/'Construct4_EpisodicMemory.xlsx',f'WorkingMemory_W{i}')
        mri=sheet(dlbs/'Template_Structural_MRI.xlsx',f'GlobalVariables-W{i}')
        z[f'tau{i}']=tau.temporalmetasuvr
        z[f'amy{i}']=amy.globalsuvr
        z[f'cortex{i}']=(mri.lhmeanthick+mri.rhmeanthick)/2
        z[f'lns{i}']=cog.letnumseqtot5
        z[f'age_cog{i}']=pd.to_numeric(v[f'AgeCog_W{i}'],errors='coerce')
        for key,d in [(f't{i}',tau),(f'a{i}',amy)]:
            if key=='a3':continue
            base=d.cerebellumcortexcount
            for field in labels[:34]:
                if field+'count' in d.columns:
                    count=d[field+'count']
                    rois[f'{key}_{field}']=(count/base).where((base>0)&(count>0))
    merged=z.join(pd.DataFrame(rois))
    print(v.Sex.unique(),merged.shape,merged.iloc[:,:13].count())
    save(merged,'dlbs')
    keep=['dlbs/participants.tsv','dlbs/Template18_Tau.xlsx','dlbs/Template17_Amyloid.xlsx',
          'dlbs/Construct4_EpisodicMemory.xlsx','dlbs/Template_Structural_MRI.xlsx','mayo/figure2.csv','mayo/figure4.csv']
    keep.extend('enigma/'+x.name for x in sorted(graph.glob('*.csv')))
    save(pd.DataFrame([{'file':k,'sha256':hashlib.sha256((SRC/k).read_bytes()).hexdigest()} for k in keep]),'local_sources')
if __name__=='__main__':build()
