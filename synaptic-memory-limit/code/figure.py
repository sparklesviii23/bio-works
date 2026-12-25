"""Published envelope, proved limits and best models found."""
import numpy as np, re, matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
from scipy.special import ive
plt.rcParams.update({'font.family':'serif','font.size':9})
LG=lambda t,M: np.where(t<M-1,np.exp(-t/(M-1)),(M-1)/np.e/t)
def new(t,M): return np.where(t<=np.log(27/16),np.exp(-t),np.minimum(np.sqrt(ive(0,2*t)),np.sqrt(2*np.log(M)/t)))
fig,ax=plt.subplots(1,2,figsize=(6.6,2.9))
t=np.logspace(-1,2,600); ax[0].loglog(t,LG(t,12),'--',c='0.45',label='envelope of 2013 (fails at late times)'); y=new(t,12); ax[0].loglog(t,y,c='k',label='new limits')
q=np.array([[float(v) for v in re.findall(r't=([\d.]+) best found=([\d.]+)',l)[0]] for l in open('../logs/optimise_M12.txt')]); ax[0].loglog(q[:,0],q[:,1],'o',ms=4,mfc='w',mec='k',label='best model found')
M=10**4; t=np.logspace(-1,9,900); ax[1].loglog(t,LG(t,M),'--',c='0.45'); ax[1].loglog(t,new(t,M),c='k')
s=t[(t>1)&(t<(M/2)**2/2)]; ax[1].loglog(s,1/(2*np.ceil(np.sqrt(2*s))),':',c='k',label='serial chain'); ax[1].set_ylim(1e-5,2)
for a,T in zip(ax,('$M=12$','$M=10^4$')): a.set_title(T,fontsize=9); a.set_xlabel('$rt$'); a.spines[['top','right']].set_visible(False); a.legend(frameon=False,fontsize=7.5,loc='lower left')
ax[0].set_ylabel(r'SNR$/\sqrt{N}$'); ax[0].set_ylim(.02,1.3); fig.tight_layout(); fig.savefig('../figure.pdf')
