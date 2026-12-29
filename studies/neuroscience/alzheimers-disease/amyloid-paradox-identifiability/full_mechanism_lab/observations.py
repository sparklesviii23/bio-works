"""Re-read raw mouse measurements. Preserve blocks instead of treating spines as replicates."""
from pathlib import Path
import numpy as np
import pandas as pd
import openpyxl
from scipy.stats import wasserstein_distance

ROOT=Path(__file__).resolve().parent
DATA=ROOT/'inputs'
OUT=ROOT/'results'
OUT.mkdir(exist_ok=True)
OBS='[OBSERVED MOUSE/FLY EXPERIMENT]'
SIM='[IN-SILICO SIMULATION]'
BOUND='[INFERRED PHYSICAL BOUND]'
def write(name,d,evidence=SIM):
    q=pd.DataFrame(d).copy()
    q['evidence']=evidence
    q.to_csv(OUT/(name+'.csv'),index=False,float_format='%.10g')
    return q

def excel(file):
    return openpyxl.load_workbook(DATA/(file+'.xlsx'),data_only=True)
def col(sh,c,first,last=None):
    raw=[v.value for v in sh[c][first-1:last] if v.value is not None]
    return np.array(raw,float)
def mouse():
    f=excel('2E-F')['Figure 2F']
    g=excel('2G-H')
    j=excel('2J-K')['Figure 2J']
    obs=[]; ps=[]
    for block,letters in enumerate(['BC','EF','HI'],1):
        for c,group in zip(letters,['negative','positive']):
            v=col(f,c,3,82)
            ps.append(dict(block=block,ps=group,n=len(v),active=(v>0).sum(),median=np.median(v)))
        sh=g['frequency #'+str(block)]
        for arm,abc,cell in zip(['alone','microglia','masked'],['BCD','FGH','JKL'],['BCD','GHI','LMN'][block-1]):
            base=col(sh,abc[0],5)
            for c,h in zip(abc,[0,24,48]):
                z=col(sh,c,5)
                assert np.median(z)==sh[c+'3'].value
                obs.append(dict(arm=arm,block=block,hour=h,n=len(z),median=np.median(z),mean=z.mean(),
                    active=(z>0).mean(),above10=(z>10).mean(),shift=wasserstein_distance(base,z),
                    spots=np.median(col(j,cell,4,19)) if h==48 else np.nan))
    write('ps_active',ps,OBS)
    x=write('mouse_activity',obs,OBS)
    assert x.n.sum()==2524
    dif=[]
    for feature in ['mean','median','shift','above10','spots']:
        wide=x.pivot(index='block',columns=['arm','hour'],values=feature)
        a=wide['masked',48]-wide['microglia',48]
        b=a-(wide['masked',0]-wide['microglia',0])
        dif.append(dict(feature=feature,raw=a.mean(),baseline_adjusted=b.mean(),min_change=b.min(),
                        max_change=b.max(),positive_blocks=(b>0).sum() if b.notna().any() else np.nan))
    write('mask_contrasts',dif,OBS)
    s=excel('EMBJ-39-e105380-s003')['Fig2']
    ex=[]
    for genotype,letters in [('WT',['BC','FG','JK']),('Trem2_KO',['PQ','TU','YZ'])]:
        for metric,cc in zip(['all_per_um','mushroom_per_um','mEPSC_Hz'],letters):
            a,b=(col(s,c,3 if metric=='mEPSC_Hz' else 4) for c in cc)
            ex.append(dict(genotype=genotype,metric=metric,bare_n=len(a),masked_n=len(b),bare=a.mean(),masked=b.mean(),
                           relative=b.mean()/a.mean()-1))
    write('mouse_electrical',ex,OBS)
    z=pd.read_csv(DATA/'Fig5Data_PsVue_changes.csv')
    assert not z.duplicated(['Animal_ID','Slice_ID','ROI']).any()
    z['delta']=z.PSVue_2h_mean/z.PSVue_PRE_mean-1
    assert np.allclose(z.delta,z.DelPsVue_Pre)
    z['retained']=z.Survived_at_24h.eq('Y')
    r=[]
    for qt in [.75,.8,.9,.95]:
        cut=z[z.Abeta=='-'].groupby('Brain_homogenate').delta.quantile(qt)
        a=z[z.Abeta=='+'].copy()
        a['high']=a.delta>a.Brain_homogenate.map(cut)
        group=a.groupby(['Animal_ID','Slice_ID','high']).retained.mean().unstack().dropna()
        d=(group[True]-group[False]).groupby(level=0).mean()
        h=a[a.high];l=a[~a.high]
        boot=np.random.default_rng(625).choice(d,(10000,len(d))).mean(axis=1)
        r.append(dict(quantile=qt,n_high=len(h),retained_high=h.retained.sum(),n_other=len(l),retained_other=l.retained.sum(),
                      n_mice=len(d),negative=(d<0).sum(),difference=d.mean(),lo=np.quantile(boot,.025),hi=np.quantile(boot,.975)))
    write('mouse_fate',r,OBS)
    w=np.load(DATA/'images.npz')
    mag=w['first'][:,:,[0,2]].mean(axis=2)
    green=w['first'][:,:,1]
    align=[]
    for label,im in [('ps',mag),('gfp',green)]:
        for dy in [0,32,64,96,128]:
            cor=np.corrcoef(w[label].ravel(),np.roll(im,dy,axis=0).ravel())[0,1]
            align.append(dict(channel=label,offset_px=dy,correlation=cor))
    write('field_alignment',align,OBS)
    traces=w['sums'][1,:,:,1]/w['counts'][1]
    peaks=np.ptp(traces[1:].reshape(60,10,-1),axis=1)
    write('field_windows',[dict(roi=i,windows50=(peaks[:,i]>=50).sum(),max_range=peaks[:,i].max()) for i in w['marked']],OBS)
    roy=pd.read_csv(DATA/'roy.csv')
    roy['freezing_pct_approx']=(roy.bottom_pt-roy.top_pt)*roy.max_tick/roy.span_pt
    write('roy_freezing',roy,OBS)
    return x
if __name__=='__main__':mouse()
