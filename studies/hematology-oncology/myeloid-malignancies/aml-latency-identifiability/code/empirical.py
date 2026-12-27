"""Descriptive panels for the four empirical regimes and gene comparisons."""
from pathlib import Path
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd

ROOT = Path(__file__).resolve().parent
STUDIES = ('Fabre','BioVU')
GROUPS = ('DNMT3A','TET2','Splice')
SPLICE = ('SF3B1','SRSF2','U2AF1')
BANDS = ('<40','40–49','50–59','60–69','70–79','80+')
MARKS = 'os^'


def read(name):
    return pd.read_csv(ROOT / f'audit/{name}.csv')


def setup(theme, title, subtitle):
    bg, ink, muted, teal, orange, grid = (
        ('#101e2b','#ecf5fa','#b7c9d5','#5ed6c4','#ffab80','#334857') if theme == 'dark' else
        ('#ffffff','#163246','#466071','#00776e','#ad4a2b','#dce5e9'))
    plt.rcParams.update({'figure.facecolor':bg, 'axes.facecolor':bg,
        'text.color':ink, 'axes.edgecolor':grid, 'xtick.color':muted,
        'ytick.color':muted, 'font.size':9, 'axes.spines.top':False,
        'axes.spines.right':False, 'xtick.major.size':0, 'ytick.major.size':0,
        'legend.fontsize':8, 'legend.frameon':False, 'legend.handlelength':1.6,
        'legend.columnspacing':1.4, 'legend.borderaxespad':.25})
    fig, axes = plt.subplots(2,2,figsize=(10,6.1))
    fig.subplots_adjust(left=.071,right=.975,bottom=.139,top=.765,wspace=.206,hspace=.79)
    fig.text(.035,.937,title,fontsize=15,weight='bold')
    fig.text(.035,.889,subtitle,color=muted)
    for ax in axes.flat:
        ax.grid(axis='y',color=grid,lw=.7)
        ax.set_axisbelow(True)
    return fig, axes.flatten(), (teal,ink,orange), muted


def label(ax, name, desc, muted):
    ax.text(0,1.22,name,transform=ax.transAxes,weight='bold',fontsize=10.6)
    ax.text(0,1.073,desc,transform=ax.transAxes,color=muted,fontsize=8.7)


def bars(ax,x,y,lo,hi,color,mark,name,line='none'):
    ax.errorbar(x,y,yerr=[y-lo,hi-y],color=color,marker=mark,ms=4.5,
                ls=line,lw=1.5,capsize=2.6,elinewidth=1.3,label=name)


def growth(ax, frame, group_by, keys, offset, col, mark, name, line='none'):
    sorted_groups = frame.groupby(group_by).growth
    q = sorted_groups.quantile([.25,.5,.75]).unstack().loc[list(keys)]
    bars(ax,np.arange(len(keys))+offset,q[.5],q[.25],q[.75],col,mark,name,line)
    return sorted_groups.size().loc[list(keys)].to_numpy()


def prevalence(ax,x,k,n,col,mark,name):
    # Marginal Wilson intervals, including bins with no observed carriers.
    z = 1.95996398454
    p = k / n
    center = (k + z*z/2)/(n+z*z)
    half = z*np.sqrt(n*p*(1-p)+z*z/4)/(n+z*z)
    bars(ax,x,100*p,100*np.minimum(center-half,p),100*(center+half),col,mark,name)


def finish(fig, theme, number, note, muted):
    fig.text(.035,.033,note,fontsize=8.6,color=muted)
    fig.savefig(ROOT / f'figures/f{number}_{theme}.png',dpi=300)
    plt.close(fig)


def overview(theme,t,msk):
    fig,(a,b,c,d),cols,muted = setup(theme,'Four observations across the human lifespan',
        'Growth follows individual variants. Lineage concentration, variant counts and AML rates come from separate samples.')
    teal,ink,orange = cols
    label(a,'A   Longitudinal clonal growth','Annual change in logit(2 × VAF)   /   Median and interquartile range',muted)
    for i,study in enumerate(STUDIES):
        growth(a,t[t.study==study],'group',GROUPS,(i-.5)*.24,[teal,orange][i],MARKS[i],study)
    a.set(xlim=(-.48,2.48),xticks=range(3),xticklabels=['DNMT3A','TET2','Spliceosome'],
          ylim=(-.06,.43),yticks=np.arange(5)/10)
    a.legend(loc='upper left',ncol=2)
    label(b,'B   Mitchell lineage concentration','Share of colonies in the ten largest lineages (%)   /   Donor age',muted)
    read_mitchell=read('mitchell')
    for i,cut in enumerate([.25,.5,.75]):
        g=read_mitchell[read_mitchell.fraction==cut].sort_values('age')
        assert len(g)==8
        b.scatter(np.arange(8)+(i-1)*.195,g.top10*100,color=cols[i],marker=MARKS[i],s=24,label=f'{cut:.0%} depth')
    b.set(xlim=(-.48,7.48),xticks=range(8),xticklabels=g.age,ylim=(0,68),yticks=[0,20,40,60])
    b.legend(loc='upper left',ncol=3)
    label(c,'C   MSK20 by treatment history','People with at least two variant calls (%)   /   Age at sampling',muted)
    for i,group in enumerate(['naive','exposed']):
        g=msk[msk.treatment==group].groupby('band')[['n','multi']].sum()
        prevalence(c,np.arange(6)+(i-.5)*.25,g.multi,g.n,[teal,orange][i],
                   MARKS[i],['Treatment-naive','Exposed'][i])
    c.set(xticks=range(6),xticklabels=BANDS,xlim=(-.44,5.44),ylim=(-1.3,None),yticks=[0,10,20,30])
    c.legend(loc='upper left',ncol=2)
    label(d,'D   SEER acute myeloid leukemia','Diagnoses per 100,000 person-years   /   Age at diagnosis',muted)
    rates=read('seer_all')
    x=np.r_[rates.mid.to_numpy()[:-1],87.5]
    for key,col,ls,name in zip(['male','female','both'],[orange,teal,ink],['--',':','-'],
                                ['Male','Female','Both']):
        d.plot(x,rates[key],color=col,ls=ls,marker='o',ms=2.6,lw=1.65,label=name)
    d.set(xticks=[0,20,40,60,80,87.5],xticklabels=[0,20,40,60,80,'85+'],ylim=(0,42),xlim=(-1,90))
    d.legend(loc='upper left',ncol=3)
    finish(fig,theme,1,'B uses fractions of median tree depth. C shows 95% Wilson intervals. D places the open 85+ group at 87.5 for display.',muted)


def genes(theme,t,msk):
    fig,(a,b,c,d),cols,muted = setup(theme,'Longitudinal growth and age-specific carrier prevalence',
        'Growth estimates span the first and last measurements. Cross-sectional prevalence cannot establish when a mutation arose.')
    for j,(ax,study) in enumerate(zip([a,b],STUDIES)):
        label(ax,'AB'[j]+f'   {study} growth by midpoint age',
              'Annual change in logit(2 × VAF)   /   Median and interquartile range',muted)
        counts=[]
        for i,group in enumerate(GROUPS):
            g=t[(t.study==study)&(t.group==group)]
            counts.append(growth(ax,g,'band',[6,7,8],(i-1)*.164,cols[i],MARKS[i],
                                 ['DNMT3A','TET2','Spliceosome'][i],['-','--',':'][i]))
        labels=[f"{band}\n"+' / '.join(map(str,n)) for band,n in zip(BANDS[3:],zip(*counts))]
        ax.set(xticks=range(3),xticklabels=labels,ylim=(-.07,.515),yticks=np.arange(5)/10,xlim=(-.46,2.46))
        ax.legend(loc='upper left',ncol=3)
    n=msk.query("treatment=='naive'").groupby('band').n.sum()
    calls=read('msk_vaf').query("study=='MSK20' and treatment=='naive'")
    people=calls.groupby([(calls.lo//10).clip(3,8),'gene']).people.sum().unstack().reindex(n.index).fillna(0)
    for ax,title,geneset in [(c,'C   MSK20 treatment-naive  /  DNMT3A',['DNMT3A']),
                              (d,'D   MSK20 treatment-naive  /  Spliceosome',SPLICE)]:
        label(ax,title,'Carriers per 100 people   /   Age at sampling and group size',muted)
        for i,gene in enumerate(geneset):
            prevalence(ax,np.arange(6)+(i-(len(geneset)-1)/2)*.215,people[gene],n,cols[i],MARKS[i],gene)
        ax.set(xticks=range(6),xticklabels=[f'{age}\n{nn:,}' for age,nn in zip(BANDS,n)],
               xlim=(-.48,5.48),ylim=((-1,23) if ax is c else (-.32,6.6)),
               yticks=([0,5,10,15,20] if ax is c else [0,2,4,6]))
    d.legend(loc='upper left',ncol=3)
    finish(fig,theme,3,'A–B show trajectory counts in legend order. The spliceosome group pools SF3B1, SRSF2 and U2AF1. C–D show 95% Wilson intervals.',muted)


if __name__ == '__main__':
    trajectories = pd.read_csv(ROOT / 'work/trajectories.csv')
    trajectories['band']=((trajectories.start+trajectories.end)//20).clip(upper=8)
    treatment=read('msk_by_treatment').query("study=='MSK20'").copy()
    treatment['band']=(treatment.lo//10).clip(3,8)
    for mode in ('light','dark'):
        overview(mode,trajectories,treatment)
        genes(mode,trajectories,treatment)
