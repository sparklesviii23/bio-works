"""External pressure-waveform model check. Aggregate, de-identified outputs only."""
from pathlib import Path
import numpy as np,pandas as pd,hashlib
from scipy.signal import butter,sosfiltfilt,find_peaks
from scipy.stats import spearmanr
from scgdata import ROOT,allwindows,times,window,CHECK
from cycle import solve,unconstrained_frequency,fixed_phase
from common import save
assert hashlib.sha256(Path('notes/locked_scg.md').read_bytes()).hexdigest()=='1f889f23e10379aca660223056109a53b32f3090a7987925166669dfa26d99f3'

def reference():
    f=pd.read_csv(ROOT/'RHC_values.csv')
    f['record']=f['Study ID'].str.replace('.','-',regex=False)
    f=f[f.record.isin(times())].copy()
    f['phase']=f['RHC Phase'].eq('Baseline').map({True:'BL',False:'VI'})
    assert len(f)==40 and f.groupby(['record','phase']).size().eq(1).all()
    return f.set_index(['record','phase'])

def valid(x):
    return len(x)==10000 and np.isfinite(x).all()

def average(x):
    return float(np.mean(x)) if valid(x) else np.nan

def cycle_average(x,hr,cut=12,n=32):
    if not valid(x):return None,0,np.nan
    T=60/hr*500
    y=sosfiltfilt(butter(4,cut,fs=500,output='sos'),x)
    scale=np.quantile(y,.95)-np.quantile(y,.05)
    if scale<1:return None,0,np.nan
    grad=np.gradient(y)
    peaks=find_peaks(grad,distance=int(.6*T),height=scale/T,prominence=scale/T)[0]
    starts=[]
    for j in peaks:
        if j<.3*T or j+.18*T>=len(y):continue
        lo=j-int(.30*T)
        a=lo+int(np.argmin(y[lo:j+1]))
        if max(y[j:j+int(.18*T)])-y[a]>.2*scale:starts.append(a)
    waves=[];freq=[]
    for a,b in zip(starts[:-1],starts[1:]):
        if .6*T<=b-a<=1.4*T:
            waves.append(np.interp(np.arange(n)*(b-a)/n,np.arange(b-a+1),y[a:b+1]))
            freq.append(60*500/(b-a))
    if len(waves)<5:return None,len(waves),np.nan
    med=np.median(waves,axis=0)
    return med,len(waves),dict(hr_wave=np.median(freq),within_mad=np.median(abs(np.stack(waves)-med)),width=med.max()-med.min())

def scenarios():
    # Study one sensitivity at a time, keeping the observed cap definition fixed within each.
    yield 'primary',20,12,32,2,4,.5,0
    for tol in (0,1,3,5):yield 'tolerance '+str(tol),20,12,32,tol,4,.5,0
    for factor in (2,3,6,10):yield 'cap '+str(factor),20,12,32,2,factor,.5,0
    for D in (.25,.375,.625):yield 'quiet '+str(D),20,12,32,2,4,D,0
    for delta in (-5,-2,2,5):yield 'wedge shift '+str(delta),20,12,32,2,4,.5,delta
    for offset in (10,0):yield ('centered' if offset else 'preceding'),offset,12,32,2,4,.5,0
    for cut in (8,20):yield 'cutoff '+str(cut),20,cut,32,2,4,.5,0
    for n in (16,64):yield 'points '+str(n),20,12,n,2,4,.5,0
    yield 'window wedge',20,12,32,2,4,.5,'measured'

def assess(wave,wedge,tol,factor,D):
    p=wave-wedge
    H=factor*p.mean()
    d=solve(p,H,D,tol,refinement=16)
    if 'phase' in d:d['start_phase']=d.pop('phase')
    d.update(pmax=p.max(),pmin=p.min(),pmean=p.mean())
    if H>0 and p.min()>0 and p.max()<H:
        L=unconstrained_frequency(p/H,p/H)
        d['exact_k_max']=1/L if np.isfinite(L) and L>0 else np.nan
        d['pressure_variance_ratio']=p.var()/p.mean()**2
    if d['status']!='boundary' and H>0:
        l=np.maximum(0,(p-tol)/H);u=np.minimum(1,(p+tol)/H)
        w=unconstrained_frequency(l,u)
        for t in (D,D-1/len(p)):
            key='aligned' if t==D else 'weaker'
            if t==D and d.get('mesh')==1:
                d[key]=d['status'];continue
            if t!=D and d.get('mesh')==1 and d['status']=='excluded':
                d[key]='excluded';continue
            if t!=D and d.get('mesh')==1 and d['status']=='feasible':
                d[key]='feasible';continue
            cases=[]
            for j in range(len(p)):
                test,_=fixed_phase(l,u,t,j/len(p),w)
                cases.append(test)
                if test=='feasible':break
            d[key]='feasible' if 'feasible' in cases else 'unresolved' if 'unresolved' in cases else 'excluded'
        if d['status']=='feasible':assert d['weaker']!='excluded'
    return d

def runone(record,phase,ref):
    row=ref.loc[(record,phase)]
    wedge=pd.to_numeric(row.PCWM,errors='coerce')
    available=bool(times()[record]['PA_'+phase]['datetime'])
    if not available or not np.isfinite(wedge):
        return [],[],dict(has_time=available,has_wedge=np.isfinite(wedge))
    pa=window(record,'PA_'+phase)[0]
    pcw=window(record,'PCW_'+phase)[0] if times()[record]['PCW_'+phase]['datetime'] else np.full(len(pa),np.nan)
    results=[];qualities=[];cycles={}
    for name,start,cut,n,tol,F,D,change in scenarios():
        key=(start,cut,n)
        if key not in cycles:
            x=pa[start*500:(start+20)*500];wx=pcw[start*500:(start+20)*500]
            med,beats,quality=cycle_average(x,row.PAHR,cut,n)
            cycles[key]=(med,average(wx))
            qc=dict(phase=phase,offset=start-20,cutoff=cut,points=n,beats=beats,hr=row.PAHR,
                raw_mean=average(x),ref_mean=row.PAM,ref_peak=row.PAS,ref_trough=row.PAD,wedge_mean=average(wx),ref_wedge=wedge)
            if med is not None:
                qc.update(**quality,cycle_mean=med.mean(),cycle_peak=med.max(),cycle_trough=med.min())
            qualities.append(qc)
        y,measured=cycles[key]
        w=measured if change=='measured' else wedge+change
        result=dict(phase=phase,scenario=name,tolerance=tol,flow_cap=F,quiet=D)
        if y is None or not np.isfinite(w):result.update(status='missing',reason='invalid waveform')
        else:result.update(assess(y,w,tol,F,D))
        results.append(result)
    return results,qualities,dict(has_time=True,has_wedge=True)

def main():
    manifest=allwindows()
    assert manifest=='838a47cb803ce4253005446f143dd1f90ad1f8d3d63006da3a9a033cf82bf6db'
    print('Window digest',manifest,flush=True)
    ref=reference()
    allres=[];allquality=[];counts=[];pairs=[];cases=[]
    for i,rec in enumerate(sorted(times())):
        obs={}
        for phase in ['BL','VI']:
            rows,qc,av=runone(rec,phase,ref)
            cases.append(dict(phase=phase,**av,has_both=bool(rows)))
            allres.extend(rows);allquality.extend(qc)
            if rows:obs[phase]=rows[0]
        if len(obs)==2:pairs.append((obs['BL']['status'],obs['VI']['status']))
        print('checked record',i+1,flush=True)
    c=pd.DataFrame(cases).groupby('phase').agg(scheduled=('has_time','size'),timestamp=('has_time','sum'),wedge=('has_wedge','sum'),both=('has_both','sum')).reset_index()
    c['sha256_catalogue']=CHECK;c['sha256_window_manifest']=manifest
    save(c,'scg_provenance')
    v=pd.DataFrame(allres)
    assert set(v.phase)=={'BL','VI'}
    assert len(v)==len(list(scenarios()))*c.both.sum()
    agg=[];reasons=[]
    for (phase,name),g in v.groupby(['phase','scenario'],sort=False):
        assert len(g)==int(c.loc[c.phase==phase,'both'].iloc[0])
        first=g.iloc[0];r=g.status.value_counts()
        item=dict(phase=phase,scenario=name,n=len(g),tolerance=first.tolerance,cap_times_mean=first.flow_cap,minimum_off=first.quiet)
        for category in ['feasible','excluded','boundary','unresolved','missing']:
            item[category]=int(r.get(category,0))
        for col in ['aligned','weaker']:
            item[col+'_feasible']=(g[col]=='feasible').sum()
            item[col+'_excluded']=(g[col]=='excluded').sum()
            item[col+'_unresolved']=(g[col]=='unresolved').sum()
        for col in ['exact_k_max','unrestricted_k_max','pressure_variance_ratio']:
            arr=g[col].dropna()
            item[col+'_n']=len(arr);item[col+'_median']=arr.median()
        item['max_witness_residual']=g.return_residual.max()
        item['max_pressure_error']=g.max_fit_error.max()
        agg.append(item)
        if name=='primary':
            for reason,count in g.reason.value_counts().items():reasons.append(dict(phase=phase,reason=reason,count=count))
    save(agg,'scg_scenarios');save(reasons,'scg_reasons')
    save(pd.DataFrame(pairs,columns=['baseline','repeat']).value_counts().rename('n').reset_index(),'scg_transitions')
    q=pd.DataFrame(allquality)
    summaries=[]
    for (phase,offset,cut,n),g in q.groupby(['phase','offset','cutoff','points']):
        for a,b in [('raw_mean','ref_mean'),('wedge_mean','ref_wedge'),('cycle_peak','ref_peak'),('cycle_trough','ref_trough'),('cycle_mean','ref_mean'),('hr_wave','hr')]:
            e=g[[a,b]].dropna()
            delta=e[a]-e[b]
            summaries.append(dict(phase=phase,offset=offset,cutoff=cut,points=n,measurement=a,n=len(e),median_beats=g.beats.median(),min_beats=g.beats.min(),median_within_mad=g.within_mad.median(),median_observed=e[a].median(),median_reference=e[b].median(),median_error=delta.median(),mean_abs_error=delta.abs().mean(),median_abs_error=delta.abs().median(),max_abs_error=delta.abs().max(),rho=spearmanr(e[a],e[b]).statistic))
    save(summaries,'scg_alignment')

if __name__=='__main__':main()
