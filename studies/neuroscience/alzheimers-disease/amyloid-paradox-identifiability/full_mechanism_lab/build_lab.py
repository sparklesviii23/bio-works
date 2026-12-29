"""Generate the stand-alone laboratory. No runtime network, filesystem or module dependency."""
from observations import ROOT,DATA,OUT
from memory import GRAPH,graph
import json
import pandas as pd
def build():
    def records(df):
        return json.loads(df.to_json(orient='records',double_precision=10))
    rec=pd.read_csv(OUT/'memory.csv')
    data={'graphs':{},'obs':records(pd.read_csv(DATA/'clarity.csv')[['week','gap','placebo','lo','hi']]),
        'profile':records(rec[rec.lesion=='random'][['species','method','loss','accuracy','eligible','fraction']]),
        'iso':float(pd.read_csv(ROOT/'molecular/results/molecular_twins.csv').relative_drive.iloc[1]),
        'share':float(pd.read_csv(OUT/'linked_trials.csv').calibrated_share.iloc[0])}
    for sp,w in GRAPH.items():
        labels,_=graph(sp)
        seed=labels.index(dict(human='L_entorhinal',fly='MB_CA_L',mouse='ENTl')[sp])
        data['graphs'][sp]={'labels':labels,'w':w.round(11).tolist(),'seed':seed}
    (ROOT/'lab.html').write_text((ROOT/'lab.template').read_text().replace('##DATA##',json.dumps(data,separators=(',',':'),allow_nan=False)))
if __name__=='__main__':build()
