"""[INFERRED BOUND] Donor-level estimates. Render PNG and editable SVG without a display."""
from pathlib import Path
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from matplotlib.lines import Line2D
from atlas import ROOT,OUT,SEED
FIG=ROOT/'figures';FIG.mkdir(exist_ok=True)
ink='#172F46';light='#52697A';grid='#DDE4E7';teal='#007B77';blue='#3267A0';orange='#BD531F';pale='#B7CEDB'
plt.rcParams.update({'font.family':'DejaVu Sans','font.size':11,'text.color':ink,'axes.labelcolor':light,
    'xtick.color':light,'ytick.color':ink,'axes.edgecolor':grid,'axes.spines.top':False,'axes.spines.right':False,
    'axes.spines.left':False,'xtick.major.size':0,'ytick.major.size':0,'svg.fonttype':'none','svg.hashsalt':'adult-brain','axes.unicode_minus':True})
def table(name):return pd.read_csv(OUT/(name+'.csv'))
def canvas(tag,title,subtitle):
    fig=plt.figure(figsize=(15,8.65))
    def t(x,y,s,size=11,c=ink,bold=False,**kw):
        return fig.text(x,y,s,fontsize=size,color=c,weight='bold' if bold else 'normal',**kw)
    t(.043,.943,'[INFERRED BOUND]     /     ADULT HUMAN BRAIN      •      '+tag,10,teal,True)
    t(.043,.88,title,23,ink,True)
    t(.044,.837,subtitle,12,light)
    for yr in (.803,.115):fig.add_artist(Line2D([.043,.958],[yr,yr],transform=fig.transFigure,color=grid,lw=1))
    return fig,t
def forest(ax,rows,labels=True):
    ax.set_xscale('log',base=2)
    ax.axvline(1,lw=1.5,color=light,zorder=1)
    for y,r,c,mark in rows:
        ax.plot([r.low,r.high],[y,y],lw=2.1,c=c,solid_capstyle='round',zorder=2)
        ax.plot(r.ratio,y,marker=mark,color=c,ms=8,mec='white',mew=.7,zorder=3)
        if labels:ax.text(1.05,y,f'{r.ratio:.2f}  ({r.low:.2f}–{r.high:.2f})',color=ink,transform=ax.get_yaxis_transform(),va='center',fontsize=10)
    ax.set_yticks([])
    ax.set_xticks([.5,1,2],['0.5×','1×','2×']);ax.tick_params(pad=7)
    ax.grid(axis='x',color=grid,linewidth=.8,zorder=0)
def write(fig,name):
    for ext in ['png','svg']:
        fig.savefig(FIG/(name+'.'+ext),dpi=210,facecolor='white',metadata={'Date':None} if ext=='svg' else {})
    plt.close(fig)
def regional():
    f,t=canvas('01    REGIONS','Hippocampus has less 2N signal than cerebellum',
        'GTEx measures splice junctions in bulk tissue. SEA-AD separates gene expression by cell group. Each comparison pairs regions within a person.')
    t(.044,.745,'A    MAPT junction shares',15,ink,True)
    t(.044,.703,'GTEx  /  156 hippocampus–cerebellum pairs',11,light)
    d=table('junction_tests').query("reference_region=='Cerebellum' & check=='primary'").set_index('feature')
    ax=f.add_axes([.044,.495,.398,.19])
    ax.set(xlim=(0,100),ylim=(-.49,1.58));ax.axis('off')
    for y,region,lab in [(1,'hip','Hippocampus'),(0,'reference','Cerebellum')]:
        v=d.loc[['f0','f1','f2'],region].to_numpy()
        left=0
        for i,(width,c) in enumerate(zip(v,[pale,blue,orange])):
            ax.barh(y,width,left=left,height=.46,color=c)
            if i<2:ax.text(left+width/2,y,f'{i}N   {width:.1f}%',ha='center',va='center',weight='bold',color=ink if i==0 else 'white')
            left+=width
        ax.text(0,y+.34,lab,weight='bold',fontsize=11)
        ax.text(100,y+.34,f'2N   {v[2]:.2f}%',ha='right',color=orange,weight='bold',fontsize=11)
    t(.044,.455,'B    Exon 3 across reference regions',15,ink,True)
    t(.044,.413,'Hippocampus minus reference  /  percentage points',11,light)
    ax=f.add_axes([.173,.206,.265,.189]);ax.axvline(0,color=light,lw=1.3)
    refs=['Cerebellum','Frontal Cortex (BA9)','Cortex','Amygdala','Caudate (basal ganglia)']
    a=table('junction_tests').query("feature=='f2' & check=='primary'").set_index('reference_region')
    for y,ref,label in zip(range(4,-1,-1),refs,['Cerebellum','Frontal BA9','Cortex','Amygdala','Caudate']):
        r=a.loc[ref];c=teal if r.difference<0 else orange
        ax.plot([r.low,r.high],[y,y],lw=2.25,color=c,solid_capstyle='round')
        ax.plot(r.difference,y,'o',color=c,ms=7)
        ax.text(-.485,y,label,va='center',transform=ax.get_yaxis_transform())
        ax.text(-.045,y,str(int(r.n)),va='center',ha='right',color=light,fontsize=10,transform=ax.get_yaxis_transform())
    ax.set(xlim=(-4.05,1.9),ylim=(-.5,4.55),yticks=[],xticks=[-4,-3,-2,-1,0,1])
    ax.tick_params(pad=6);ax.grid(axis='x',color=grid)
    t(.044,.14,'Pair counts vary with tissue availability and junction depth.',10,light)
    f.add_artist(Line2D([.475,.475],[.144,.763],transform=f.transFigure,color=grid,lw=1))
    t(.506,.745,'C    RNA relative to primary visual cortex',15,ink,True)
    t(.506,.703,'SEA-AD  /  15–20 pairs per estimate',11,light)
    z=table('paired_regions').query("family=='primary'").set_index(['pool','gene','region'])
    rows=[]
    for j,(r,c,mark,lab) in enumerate([('HIP',teal,'o','Hippocampus'),('LEC',blue,'s','Lateral EC'),('MEC',orange,'D','Medial EC*')]):
        t([.506,.666,.809][j],.659,lab,11,c,True)
        for i,key in enumerate([('Micro','C1q'),('Micro','C3'),('Astro','C3'),('Neuron','FYN'),('Neuron','TYK2'),('Micro','TYK2')]):
            rows.append((5-i+.24*(1-j),z.loc[key+(r,)],c,mark))
    ax=f.add_axes([.639,.211,.193,.415])
    ax.set(xlim=(.30,3.3),ylim=(-.5,5.5))
    forest(ax,rows)
    for y,lab in zip(range(5,-1,-1),['Micro-PVM   C1q','Micro-PVM   C3','Astrocyte   C3','Neuron   FYN','Neuron   TYK2','Micro-PVM   TYK2']):
        ax.text(-.69,y,lab,transform=ax.get_yaxis_transform(),va='center',fontsize=10.4,weight='bold')
        if y>0:ax.axhline(y-.5,xmin=-.69,xmax=1.67,clip_on=False,color=grid,lw=.7)
    t(.506,.14,'*Medial entorhinal cortex (EC) uses a frontal reference across assays.',10,light)
    t(.044,.068,'Bars in A show average junction shares. Intervals in B and C are 95% confidence intervals. C1q combines C1QA, C1QB and C1QC RNA.',10.6,light)
    t(.044,.034,'GTEx v8 via recount3  •  SEA-AD Multiregion 2026  •  Micro-PVM includes perivascular macrophages. Junctions cannot identify full-length 1N4R.',10.6,light)
    write(f,'regions')

def cognition():
    f,t=canvas('02    COGNITION','C3 RNA differs by cell group and cohort',
        'Ratios below 1 indicate less RNA in the group without dementia or with preserved cognition. Definitions of resilience differ across studies.')
    t(.044,.743,'A    Individual SEA-AD donors',15,ink,True)
    t(.044,.697,'High AD pathology, Braak V  /  Micro-PVM',11,light)
    z=table('resilience_values').query("pool=='Micro'")
    rng=np.random.default_rng(SEED)
    for i,feat in enumerate(['C1q','C3']):
        ax=f.add_axes([.081+i*.201,.289,.151,.323])
        for j,status in enumerate(['Dementia','No dementia']):
            scores=z[(z.gene==feat)&(z.cognition==status)].score
            c=light if j==0 else teal
            ax.scatter(j+rng.uniform(-.135,.135,len(scores)),scores,s=53,c=c,alpha=.84,linewidths=.5,edgecolor='white',zorder=3)
            ax.plot([j-.24,j+.24],[scores.mean()]*2,color=ink,lw=2.6,zorder=4)
        ax.set_xticks([0,1],['Dementia\n15','No dementia\n10'],fontsize=9.6)
        ax.tick_params(axis='x',pad=10)
        ax.set_title(feat+' RNA',weight='bold',color=ink,pad=12)
        ax.grid(axis='y',color=grid);ax.set_xlim(-.48,1.48)
        if i==0:ax.set_ylabel('Mean log₂ (CPM + 1)',labelpad=7)
        ax.yaxis.set_major_locator(plt.MaxNLocator(5))
    t(.044,.188,'Each dot represents one donor. Dark bars show group means.',10,light)
    t(.044,.151,'The two panels use separate vertical scales.',10,light)
    f.add_artist(Line2D([.46,.46],[.144,.763],transform=f.transFigure,color=grid,lw=1))
    t(.49,.743,'B    RNA ratios by cohort and cell group',15,ink,True)
    t(.49,.697,'Group ratio with 95% confidence interval',11,light)
    a=table('resilience').set_index(['pool','gene'])
    b=table('asym_diagnosis').query("subset=='all' & model=='age_sex' & region=='Entorhinal_Cortex'").set_index('gene')
    d=table('nbb_resilience').query("mode=='median_ratio' & adjusted==True").set_index('gene')
    ax=f.add_axes([.655,.227,.17,.434])
    ax.set(xlim=(.32,2.4),ylim=(-.6,9.3))
    rows=[]
    for y,z1,lab,c in [(8,a.loc['Micro','C1q'],'Micro-PVM   C1q',teal),(7,a.loc['Micro','C3'],'Micro-PVM   C3',teal),
       (6,a.loc['Astro','C3'],'Astrocyte   C3',blue),(4,b.loc['C1q'],'Entorhinal   C1q',orange),(3,b.loc['C3'],'Entorhinal   C3',orange),
       (1,d.loc['C1q'],'Frontal   C1q',orange),(0,d.loc['C3'],'Frontal   C3',orange)]:
        rows.append((y,z1,c,'o'))
        ax.text(-.97,y,lab,va='center',transform=ax.get_yaxis_transform())
    forest(ax,rows)
    for y,lab in [(9,'SEA-AD    /    Three regions    ·    10 vs 15'),(5,'Patel    /    Whole tissue    ·    29 vs 35'),(2,'Netherlands Brain Bank    /    Whole tissue    ·    11 vs 12')]:
        ax.text(-.97,y,lab,va='center',transform=ax.get_yaxis_transform(),color=ink,fontsize=10.5,weight='bold',bbox=dict(facecolor='white',edgecolor='none',pad=2))
    t(.49,.151,'Group counts list preserved cognition or no dementia first.',10,light)
    t(.044,.068,'SEA-AD contrasts donors without and with dementia. Patel contrasts asymptomatic and symptomatic AD. The Netherlands study uses its own resilience criteria.',10.25,light)
    t(.044,.034,'C3 in SEA-AD Micro-PVM is sensitive to the number of tests included. RNA alone cannot establish complement deposition or synapse removal.',10.25,light)
    write(f,'cognition')
if __name__=='__main__':regional();cognition()
