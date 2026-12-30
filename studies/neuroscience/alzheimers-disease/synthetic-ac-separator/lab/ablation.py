"""Paired calendar comparison on the same people and common eligibility."""
from . import bracket as b
from .config import write_csv
from .ordered import coeff,cuts
import numpy as np

CALENDARS=((13,4,12,2),(13,3,12,2),(13,3,1,2),(13,3,12,1),b.LOCKED)
SHIFTS=(0.,.60,-.60)
SIZES=(1024,2048)

def run():
    pools={}
    for seed in range(136000,136064):
        st=b.prep(b.ALL['joint'][0],b.BLOCK,seed)
        measurements=[b.measured(st,d) for d in CALENDARS]
        eligible=np.logical_and.reduce([item[1] for item in measurements])
        del st
        for d,(t,_,y,_,_) in zip(CALENDARS,measurements,strict=True):
            for mode in ('two','three'):
                w=b.coefficients(t,.75) if mode=='three' else np.pad(coeff(t[:,:4],.75),((0,0),(0,2)))
                unshifted=np.einsum('hnk,nk->hn',y,w)
                change=(t*w).sum(-1)/180.
                if mode=='three':assert np.max(abs(change))<1.e-12
                for shift in SHIFTS:
                    x=unshifted+shift*change
                    val=((x>0).astype(np.int8)-(x<0))*eligible
                    for n in SIZES:
                        cnt=eligible.reshape(-1,n).sum(-1)
                        u=val.reshape(len(val),-1,n)
                        k=cuts(n)[cnt]
                        p=((u>0).sum(-1)>=k).astype(np.int8)-((u<0).sum(-1)>=k)
                        pools.setdefault((d,mode,shift,n),[]).append((p,cnt))
    rows=[]
    for (d,mode,shift,n),values in pools.items():
        pred,count=[np.concatenate(ls,axis=-1) for ls in zip(*values)]
        baseline=np.concatenate([q[0] for q in pools[(CALENDARS[0],'two',shift,n)]],axis=-1)
        for i,h in enumerate(b.HS):
            new=pred[i]<0
            before=baseline[i]<0
            diff=new.astype(int)-before.astype(int)
            rows.append(dict(start=d[0],span=d[1],return_hour=d[2],return_end=d[3],
               windows=mode,drift_per_180=shift,N=n,h_days=h,groups=len(count),
               mean_eligible=count.mean(),A_negative=new.mean(),B_middle=np.mean(pred[-1]==0),
               C_positive=np.mean(pred[-2]>0),C_called_A=np.mean(pred[-2]<0),
               gained=int(np.sum(new&~before)),lost=int(np.sum(before&~new)),
               paired_difference=diff.mean(),paired_se=diff.std(ddof=1)/np.sqrt(len(diff))))
    write_csv('bracket_ablation',rows)
    print('Window comparison',len(rows),'paired summaries.',flush=True)

if __name__=='__main__':run()
