"""Numerical convergence, schedule stability and observed variability checks."""
from .experiment import *
from .design import dates,info,greedy,DAY0
from .observations import round_score,ar

def convergence():
    rows=[]
    for sc in [Scenario(),Scenario(name='four_hill',nonlinear=True)]:
        p=people(1600,3200,sc)
        data={h:[] for h in HS}
        for sub in [1,2,4]:
            e=exposure(p,plan('gap90'),sc,sub=sub)
            v=panels(e,read_json('designs')['D4']['days'],'D4')
            for h in HS:
                s=assemble(response(e,h),v)
                d=design_d(Theory.from_sample(s),SENSOR)
                data[h].append((s.signal.mean(1),d))
        for h in HS:
            fine=data[h][-1]
            for i,(signal,d) in enumerate(data[h]):
                rows.append(dict(scenario=sc.name,h_days=h,subsegments=2**i,n=p.n,d_AC=d[0],d_AB=d[1],d_BC=d[2],
                    max_change_in_mean_signal=np.max(abs(signal-fine[0])),
                    max_relative_change_in_distance=np.max(abs(d/fine[1]-1))))
    write_csv('convergence',rows)

def stability():
    selected=read_json('designs')['D4']['days']
    rows=[]
    for seed in range(3220,3228):
        p=people(DISC,seed,Scenario())
        for name in ['gap84','gap90']:
            e=exposure(p,plan(name),Scenario())
            all_days=dates(name)
            v=panels(e,all_days,'D4')
            mats=[Theory.from_sample(assemble(response(e,h),v)) for h in HS]
            info_set=[info(m,SENSOR) for m in mats]
            idx,value,n_swaps=greedy(info_set,all_days,3,[8,12],[DAY0,-16,0,all_days[-1]])[12]
            fixed=np.flatnonzero(np.isin(all_days,selected))
            ref=w=overlap=None
            chosen=all_days[idx]
            if name=='gap90':
                ref=min(min(design_d(m.select(fixed),SENSOR)) for m in mats)
                w=min(min(design_d(m.select(np.arange(0,len(all_days),7)),SENSOR)) for m in mats)
                overlap=len(set(chosen).intersection(selected))-4
            rows.append(dict(seed=seed,n=DISC,waveform=name,screen_solution=np.sqrt(value),
                   locked_distance=ref,weekly_25_distance=w,optional_overlap=overlap,
                   selected_days=' '.join(map(str,chosen))))
    write_csv('selection_stability',rows)

def variability():
    e,v=setup('D1',Scenario(),HELD,709)
    b=v[0]
    observed=round_score(b.base+CDR*b.white)
    n=e.p.n
    rows=[]
    for j in [1,2,3]:
        keep=b.seen[:,j]
        delta=observed[keep,j]-observed[keep,0]
        rows.append(dict(sample='observed_clinical',day=b.days[j],n=keep.sum(),
                  mean_change=delta.mean(),sd_change=delta.std(ddof=1),
                  correlation=np.corrcoef(observed[keep,j],observed[keep,0])[0,1]))
    for d in [1,7,28,56,90,182]:
        t=np.tile([0,d],(n,1))
        z=ar(t,710,99,28,.32)*e.p.variability[:,None]
        y=round_score(e.p.baseline[:,None]+CDR*z)
        delta=y[:,1]-y[:,0]
        rows.append(dict(sample='stable_latent_score',day=d,n=n,
                  mean_change=delta.mean(),sd_change=delta.std(ddof=1),correlation=np.corrcoef(z.T)[0,1]))
    write_csv('variability',rows)

def main():
    convergence()
    stability()
    variability()
    print('Integration, visit stability and observed change scales checked.',flush=True)

if __name__=='__main__':main()
