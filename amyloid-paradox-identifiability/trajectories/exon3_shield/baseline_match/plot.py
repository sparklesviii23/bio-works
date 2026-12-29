"""Generate the figure from frozen inputs and simulation outputs."""
import matplotlib as mpl
mpl.use('Agg')
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from tau_model import D,ROOT,OUT,DATA,H
from match import points
ink='#172F47';gray='#455F76';red='#B24924';green='#007567';blue='#3761A3'
mpl.rcParams.update({'font.size':10,'axes.spines.top':False,'axes.spines.right':False,
                     'axes.spines.left':False,'axes.edgecolor':'#A6B7C7','axes.labelcolor':gray,
                     'text.color':ink,'xtick.color':gray,'ytick.color':gray,'ytick.major.size':0,
                     'legend.fontsize':9,'legend.frameon':False,'svg.fonttype':'none',
                     'svg.hashsalt':'baseline-match'})
def read(name):
    return pd.read_csv(OUT/(name+'.csv'))
def panel(ax,title,desc):
    ax.text(-.01,1.22,title,transform=ax.transAxes,weight='bold',size=12)
    ax.text(-.01,1.10,desc,transform=ax.transAxes,color=gray,size=8.5)
    ax.set_axisbelow(True)
    ax.grid(axis='y',color='#DDE7EE',linewidth=.75)
def run():
    f,axs=plt.subplots(2,2,figsize=(13,9.3))
    f.subplots_adjust(left=.085,right=.963,top=.786,bottom=.105,hspace=.71,wspace=.31)
    f.text(.059,.946,'Does the 1N4R activity loss persist at equal starting activity?',size=19,weight='bold')
    f.text(.059,.904,'[INFERRED BOUND]  Positive gaps indicate greater loss for 1N4R. The experiment measured separate groups after treatment.',color=gray,size=10.4)
    a,b,c,d=axs.flat
    panel(a,'A   Human neuron activity','[OBSERVED HUMAN NEURON]  Fig. 5B–C, individual symbols and means')
    for i,(name,col) in enumerate([('1N4R',red),('2N4R',green)]):
        for j,(cond,panelname) in enumerate([('control','5B'),('amyloid','5C')]):
            y=points(name,panelname)
            x=j+.32*(i-.5)
            mean=D.loc[name,'mean_'+cond]
            a.scatter(x+np.linspace(-.067,.067,len(y)),y,s=29,facecolors='white',edgecolors=col,lw=1.5,zorder=3,
                      label=name if not j else None)
            a.plot([x-.119,x+.119],[mean,mean],color=col,lw=2.3,zorder=4)
            a.text(x,32.2,f'{mean:.2f}%',ha='center',color=col,weight='bold',size=9.6)
    a.set(xlim=(-.48,1.48),ylim=(30,79),xticks=[0,1],xticklabels=['Vehicle','Amyloid'],yticks=[40,50,60,70],ylabel='Cells with calcium activity (%)')
    a.legend(ncol=2,loc='upper right',handletextpad=.1,columnspacing=1.2)
    panel(b,'B   What the group means imply','[INFERRED BOUND]  Common slope, pointwise 95% Welch intervals')
    v=read('slopes').query('0<=beta<=1')
    b.fill_between(v.beta,v.low,v.high,color='#D6E4F6')
    b.plot(v.beta,v.estimate,lw=2.5,color=blue)
    b.axhline(0,color=ink,lw=1,ls='--')
    b.text(.015,11.8,'9.74 pp',color=blue,weight='bold')
    b.text(.98,19.1,'17.47 pp',color=blue,ha='right',weight='bold')
    b.set(xlim=(0,1),ylim=(-5,33),ylabel='Adjusted activity loss gap (pp)',xticks=[0,.25,.5,.75,1],
          xticklabels=['0\nFlat','0.25','0.5','0.75','1\nParallel'],xlabel='Exposed activity change per point of control activity')
    panel(c,'C   Missing links between groups','[IN-SILICO SIMULATION]  Range over hypothetical assignments')
    v=read('proxy_ranges')
    for i,(_,g) in enumerate(v.groupby('feasible_omissions')):
        c.fill_between(g.target,g.unrestricted_low,g.unrestricted_high,color='#D9E1E9',label='Any weights' if not i else None)
        c.fill_between(g.target,g.min_gap,g.max_gap,color='#78B9AA',label='Most even weights' if not i else None)
    c.axhline(0,color=ink,lw=1,ls='--')
    c.axvline(59.875,color='white',lw=2)
    c.set(xlim=(57,64),ylim=(-4,31),ylabel='Possible activity loss gap (pp)',xlabel='Matched control proxy (% active)')
    c.legend(loc='upper right',ncol=2,columnspacing=1.2)
    panel(d,'D   The effect of hiding both outcomes','[IN-SILICO SIMULATION]  Baseline plus molecular model at 60% activity')
    v=read('hybrid').query("model=='free'")
    for i,(held,color,lab) in enumerate([(False,ink,'Fit with pair'),(True,red,'Pair held out')]):
        r=v[v.held_pair==held].set_index('rule').loc[['rescues','WT_rescues','all']]
        x=np.arange(3)+.33*(i-.5)
        d.bar(x,r.gap60,width=.29,color=color,label=lab)
        for t,y in zip(x,r.gap60):
            d.text(t,y+.39,f'{y:.2f}',ha='center',weight='bold',color=color,size=9)
    d.set(xticks=range(3),xticklabels=['Six rescues','Rescues + WT','All incl. KO'],ylabel='Simulated activity loss gap (pp)',ylim=(0,17.4))
    d.legend(loc='upper center',ncol=2)
    f.text(.059,.021,'[INFERRED BOUND]  pp = percentage points. Panel C uses unlinked controls as hypothetical baselines. Only four of five omissions support a 60% target.',size=8.9,color=gray)
    dest=ROOT/'figures';dest.mkdir(exist_ok=True)
    f.savefig(dest/'baseline.png',dpi=320)
    f.savefig(dest/'baseline.svg',metadata={'Date':None})
    plt.close(f)
if __name__=='__main__':
    run()
