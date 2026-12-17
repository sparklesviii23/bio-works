"""Independent test of pressure reachability on a PH cohort. Summaries only."""
from common import np,pd,save
from cycle_minimum import bracket
from cycle_exact import decide
from geo import grab
from scipy.io import loadmat
from pathlib import Path
import hashlib

BASE='https://raw.githubusercontent.com/mjcolebank/CDG_NCSU/a700810b8514494a81975f82f6ee70aa7534681c/Cardiovascular-Systems-Model-PH/'
PLAN='247f6a1dabca04f6dcc50b4fd77458fac29f0ababe81e1bdc106ba2b39b08a29'


def data(j,k):
    assert hashlib.sha256(Path('paper/plans/cdg.tex').read_bytes()).hexdigest()==PLAN
    f=f'P{j}_R{k}_Final.mat'
    q=grab(BASE+'OUT/'+f,'cdg_'+f)
    x=loadmat(q,variable_names='data',simplify_cells=True)['data']
    return {f:x[f] for f in ['td_per','T','pPA','pPW','pRV','pRA','CO']}


def observations(n):
    rows=[]
    for j in range(1,10):
        v=data(j,2)
        z=data(j,1)
        qc=max(np.max(abs(z[k]-v[k])) for k in z)
        assert qc<1e-12
        t=v['td_per']
        T=v['T']
        assert np.isclose(t[0],0) and np.isclose(t[-1],T) and (np.diff(t)>0).all()
        def obs(key):
            return np.interp(np.arange(n)*T/n,t[:-1],v[key][:-1],period=T)
        rows.append(dict(pa=obs('pPA'),pw=obs('pPW'),rv=obs('pRV'),ra=obs('pRA'),T=T,Q=v['CO'],
                         max_input_difference=qc,samples=len(t),wedge=np.mean(v['pPW'][:-1]),wedge_range=np.ptp(v['pPW']),endpoint=abs(v['pPA'][0]-v['pPA'][-1])))
    return rows


def main():
    dataset={n:observations(n) for n in [32,64]}
    qc=pd.DataFrame(dataset[32])
    cols=['samples','T','Q','wedge','wedge_range','endpoint','max_input_difference']
    q=qc[cols].agg(['min','median','max']).T
    q['n']=len(qc)
    q['both_files_agree']=len(qc)
    save(q.reset_index(names='quantity'),'cdg_qc')
    rows=[]
    for setting,n,wshift,factor,D in [
            ('primary',32,0,4,.5),('short',32,0,4,.25),('long',32,0,4,.625),
            ('tight',32,0,2,.5),('wedge_lower',32,-2,4,.5),('wedge_higher',32,2,4,.5),('dense',64,0,4,.5)]:
        for record in dataset[n]:
            y=record['pa']
            w=record['wedge']+wshift
            test,_,_=decide(y,w,2,factor,D)
            interval=bracket(y,w,factor,D)
            assert interval is not None
            lo,hi,basic=interval
            assert test=='unknown' or (test=='feasible' and lo<2+1e-8) or (test in ['boundary','excluded'] and hi>=2)
            rows.append(dict(setting=setting,N=n,wshift=wshift,factor=factor,D=D,test=test,low=lo,high=hi,boundary=basic))
    tab=pd.DataFrame(rows)
    assert (tab[tab.setting=='primary'].test.to_numpy()==tab[tab.setting=='dense'].test.to_numpy()).all()
    out=[]
    bounds=[]
    for (name,n,wshift,factor,D),g in pd.DataFrame(rows).groupby(['setting','N','wshift','factor','D'],sort=False):
        d=dict(setting=name,N=n,wedge_shift=wshift,cap_factor=factor,zero_duration=D,n=len(g))
        counts={t:int(g.test.eq(t).sum()) for t in ['feasible','boundary','excluded','unknown']}
        assert sum(counts.values())==len(g)
        out.append(dict(**d,**counts,min_low=g.low.min(),med_low=g.low.median(),med_high=g.high.median(),max_high=g.high.max(),max_width=(g.high-g.low).max(),base_median=g.boundary.median()))
        for i,(l,h) in enumerate(zip(sorted(g.low),sorted(g.high)),1):
            bounds.append(dict(setting=name,order=i,lower=l,upper=h))
    save(out,'cdg_test')
    save(bounds,'cdg_ordered')

if __name__=='__main__':main()
