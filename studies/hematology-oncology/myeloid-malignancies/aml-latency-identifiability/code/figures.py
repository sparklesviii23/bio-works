"""Score and transfer figures for light and dark media."""
from pathlib import Path
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.ticker import FixedLocator
import pandas as pd
import numpy as np
from cohorts import D,ROOT

def load(k):return pd.read_csv(D/(k+'.csv'))
def setup(theme,title,subtitle):
    global bg,fg,muted,teal,orange,grid
    bg,fg,muted,teal,orange,grid=('#101e2b','#ecf5fa','#b7c9d5','#5ed6c4','#ffab80','#314553') if theme=='dark' else (
        '#ffffff','#163246','#46657b','#00776e','#bd4a25','#d6e0e5')
    plt.rcParams.update({'font.size':9,'text.color':fg,'axes.labelcolor':muted,'axes.spines.right':False,
        'axes.spines.top':False,'axes.spines.left':False,'axes.edgecolor':grid,'axes.facecolor':bg,
        'figure.facecolor':bg,'axes.axisbelow':True,'xtick.color':muted,'ytick.color':muted,
        'xtick.major.size':0,'ytick.major.size':0,'legend.frameon':False,'legend.fontsize':8})
    f,axs=plt.subplots(2,2,figsize=(10,6.1))
    f.subplots_adjust(left=.085,right=.97,top=.76,bottom=.15,wspace=.31,hspace=1.05)
    f.text(.035,.937,title,fontsize=15,weight='bold')
    f.text(.035,.89,subtitle,fontsize=9,color=muted)
    return f,axs.flatten()

def label(ax,h,s):
    ax.text(0,1.26,h,fontsize=10.6,weight='bold',transform=ax.transAxes)
    ax.text(0,1.11,s,color=muted,transform=ax.transAxes,fontsize=8.7)
    ax.grid(axis='y',color=grid,linewidth=.7)

def export(f,n,theme,foot):
    f.text(.035,.037,foot,fontsize=8.7,color=muted)
    folder=ROOT/'figures'
    folder.mkdir(exist_ok=True)
    f.savefig(folder/f'f{n}_{theme}.png',dpi=300)
    plt.close(f)

def scores(theme):
    s=load('scorecard')
    f,(a,b,c,d)=setup(theme,'Model ranking changes with the observation model',
          'M0 constant growth    /    M1 pool decline    /    M2 gene-specific change    /    M3 background decline    /    M4 added cooperation')
    label(a,'A   Calibration across three data sources','BIC difference from best within each specification')
    i=np.arange(5)
    y=load('yule')
    for j,(z,col,t) in enumerate([(s.train_bic,teal,'Random threshold'),(y.bic,orange,'Yule branching')]):
        a.bar(i+(j-.5)*.37,z-z.min(),.35,color=col,label=t)
    a.set_xticks(i,s.model)
    a.set_ylim(0,15)
    a.legend(loc='upper center',ncol=2,borderaxespad=.2)
    label(b,'B   Gene-specific change versus constant growth','BIC of M0 minus BIC of M2    /    Positive favors M2')
    q=load('stress')
    v=np.r_[q.advantage_M2.iloc[0],s.train_bic.iloc[0]-s.train_bic.iloc[2],q.advantage_M2.iloc[1:5]]
    b.bar(np.arange(6),v,color=[teal if u>=0 else orange for u in v],width=.66)
    b.axhline(0,color=fg,lw=.8)
    b.set_xticks(np.arange(6),['0.5%','1%','2%','60 yr','70 yr','No Fabre'],fontsize=8)
    b.set_ylim(-11,11)
    label(c,'C   Pair sharing in donor trees','Probability for two different sampled HSCs    /    Log scale')
    tr=load('tree_transfer')
    z=tr[tr.model=='M0']
    c.scatter(z.age,z.obs,s=24,color=fg,label='Observed',zorder=4)
    for m,col,ls in [('M0',teal,'-'),('M2',orange,'--')]:
        z=tr[tr.model==m]
        c.plot(z.age,z.predicted,color=col,lw=2,ls=ls,label=m)
    c.set_yscale('log')
    c.set_ylim(.000075,.045)
    c.set_xticks([30,40,50,60,70,80])
    c.set_xlabel('Donor age')
    c.legend(loc='upper left',ncol=3,handlelength=1.5,borderaxespad=.2)
    label(d,'D   SEER age-pattern error','Centered log RMSE    /    Lower indicates closer transfer')
    for j,(z,col) in enumerate([(s.seer_log_shape_rmse,teal),(y.seer,orange)]):
        d.bar(i+(j-.5)*.37,z,.35,color=col)
    d.set_xticks(i,s.model)
    d.set_ylim(0,.55)
    export(f,2,theme,'B varies the trajectory threshold, transition center and training cohort. C uses half-depth sections. A and D share the same colors.')

def transfer(theme):
    s=load('scorecard')
    f,(a,b,c,d)=setup(theme,'Transfer from clonal hematopoiesis to AML',
          'Parameters use Fabre, BioVU, adult donor trees and untreated MSK records. AML data enter only the comparisons shown here.')
    label(a,'A   Population age pattern','Log rate relative to the geometric mean across adult bins')
    tab=load('seer_transfer')
    for m,col,ls in [('SEER',fg,':'),('M0',teal,'-'),('M2',orange,'--')]:
        z=tab[tab.model==('M0' if m=='SEER' else m)]
        x=np.log(z.observed if m=='SEER' else z.mean_count)
        a.plot(z.age,x-x.mean(),ls,color=col,label=m,lw=2,marker='o' if m=='SEER' else None,ms=3)
    a.legend(ncol=3,loc='upper left',handlelength=1.6,borderaxespad=.1)
    a.set_xticks([25,35,45,55,65,75,85])
    label(b,'B   Origins by age 20 in UKCTOCS','Expected count among 47 cases    /    Conditional 95% range')
    i=np.arange(5)
    b.errorbar(i,s.origin,yerr=np.stack([s.origin-s.origin_lo,s.origin_hi-s.origin]),fmt='o',ms=4,color=teal,capsize=4,lw=1.5,zorder=3)
    for pos,col,t in [(32,fg,'Any   32'),(22,orange,'Fastest   22')]:
        b.axhline(pos,color=col,ls='--',lw=1)
        b.text(4.44,pos+1,t,fontsize=8,color=col,ha='left')
    b.set_xlim(-.5,6.2)
    b.set_ylim(19,43)
    b.set_xticks(i,s.model)
    h=load('diagnosis_density')
    for ax,study,title in [(c,'beat','C   BeatAML'),(d,'tcga','D   TCGA')]:
        k=h[(h.study==study)&(h.model=='M0')]
        label(ax,title,'Cumulative share of diagnoses at ages 20–84')
        ax.step(k.age,k.observed.cumsum(),where='mid',color=fg,label='Observed',lw=1.6)
        for m,col,ls in [('M0',teal,'-'),('M2',orange,'--')]:
            z=h[(h.study==study)&(h.model==m)]
            ax.plot(z.age,z.predicted.cumsum(),ls,color=col,label=m,lw=2)
        ax.set_ylim(-.03,1.06)
        ax.set_yticks([0,.5,1],['0','50%','100%'])
        ax.set_xticks([20,30,40,50,60,70,80])
        ax.set_xlabel('Age at diagnosis')
        ax.legend(loc='upper left',ncol=3,borderaxespad=.1,handlelength=1.3)
    export(f,4,theme,'B contrasts any inferred lineage with the fastest fitted branch. C and D assume stable births and US life-table survival.')

if __name__=='__main__':
    for t in ['light','dark']:
        scores(t)
        transfer(t)
