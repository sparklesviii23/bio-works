"""Generate four matched figures in print and screen formats."""
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from observations import ROOT,DATA,OUT,OBS,SIM,BOUND
from matplotlib.lines import Line2D

HUMAN='[OBSERVED HUMAN SINGLE-CELL/TISSUE]'
TRIAL='[OBSERVED HUMAN TRIAL]'
INK='#132f43';SEA='#08776e';RUST='#b34720';BLUE='#4265a7';SLATE='#657786';LIGHT='#dfe6e9'
plt.rcParams.update({'font.family':'DejaVu Sans','font.size':10.5,'axes.labelcolor':INK,'text.color':INK,
 'axes.spines.top':False,'axes.spines.right':False,'axes.edgecolor':LIGHT,'axes.spines.left':False,
 'xtick.color':INK,'ytick.color':INK,'axes.axisbelow':True,'xtick.major.size':0,'ytick.major.size':0,
 'axes.labelpad':6,'legend.frameon':False,'pdf.fonttype':42,'legend.fontsize':9,'lines.linewidth':2.2})
def read(name,part=''):
    return pd.read_csv(ROOT/part/'results'/(name+'.csv'))
def canvas(index,title,sub,foot):
    f,a=plt.subplots(2,2,figsize=(14,9.3))
    f.subplots_adjust(left=.101,right=.965,top=.771,bottom=.132,hspace=.78,wspace=.31)
    f.text(.042,.94,'MECHANISM LAB     /     '+index,fontsize=11,color=SEA,weight='bold')
    f.text(.042,.883,title,fontsize=22,weight='bold')
    f.text(.043,.843,sub,fontsize=11.2,color=SLATE)
    f.add_artist(Line2D([.042,.96],[.075,.075],transform=f.transFigure,color=LIGHT))
    f.text(.043,.036,foot,fontsize=9.4,color=SLATE)
    for ax in a.flat:
        ax.tick_params(pad=6);ax.grid(axis='y',color=LIGHT,linewidth=.7)
    return f,a.ravel()
def header(ax,s,t):
    ax.text(0,1.203,t,transform=ax.transAxes,color=SEA,weight='bold',fontsize=8.6)
    ax.text(0,1.071,s,transform=ax.transAxes,weight='bold',fontsize=13.7)
def save(f,name):
    folder=ROOT/'figures';folder.mkdir(exist_ok=True)
    f.savefig(folder/(name+'.png'),dpi=208)
    f.savefig(folder/(name+'.pdf'),metadata={'CreationDate':None,'ModDate':None})
    plt.close(f)
def line(a,x,y,c,label,style='-'):
    a.plot(x,y,style,color=c,marker='o',ms=4.5,label=label)
def one():
    f,(a,b,c,d)=canvas('01    MOLECULE TO CIRCUIT','A surviving synapse can still fire abnormally',
        BOUND+'    Calcium activity, phosphatidylserine exposure and electrical transmission describe different endpoints.',
        BOUND+'    Sources by panel    A  Buchholz et al. Fig. 5    B  Fast scrambling model    C  Rueda-Carrasco et al. Fig. 2G    D  Coupled model')
    header(a,'A   Active cells after amyloid exposure',HUMAN)
    z=pd.read_csv(ROOT/'molecular/data/cultures.csv').iloc[:6]
    for j,(key,label,col) in enumerate([('control','Control',SLATE),('amyloid','Amyloid',RUST)]):
        a.errorbar(np.arange(6)+.18*(j-.5),z['mean_'+key],yerr=z['sem_'+key],color=col,fmt='o',capsize=3,ms=6,label=label)
    a.set_xticks(range(6),z.form);a.set_xlim(-.48,5.48);a.set_ylim(38,77);a.set_ylabel('Active cells (%) ± SEM')
    a.legend(ncol=2,loc='upper left')
    header(b,'B   Equal calcium exposure, different PS peaks',SIM)
    z=read('pulse_trains','molecular')
    for row,col in zip([4,15,52],[SEA,BLUE,RUST]):
        t=z[z.half_min==row]
        line(b,np.arange(len(t)),t.peak*100,col,str(row)+' min recovery')
    b.set_xticks(range(len(t)),t.pulses.astype(int));b.set_xlabel('Pulses in 120 min  ·  2 min total on-time at 2 µM')
    b.axhline(10,ls=':',color=SLATE);b.set_ylabel('Peak external fraction (%)')
    b.legend(loc='upper right',ncol=3,fontsize=7.6,handlelength=1.6,columnspacing=1.05);b.set_ylim(0,56)
    header(c,'C   Amyloid-challenged mouse cultures',OBS)
    x=read('mouse_activity')
    for k,color,title in [('microglia',SEA,'With microglia'),('masked',RUST,'With microglia + PS mask'),('alone',BLUE,'Neurons only')]:
        u=x[x.arm==k].groupby('hour')['mean'].mean()
        line(c,u.index,u-u.iloc[0],color,title)
    c.set(xticks=[0,24,48],xlabel='Hours',ylabel='Change in events/min')
    c.legend(loc='upper left',fontsize=8.3)
    header(d,'D   The trade-off after 48 hours',SIM)
    z=read('circuit').set_index('arm')
    for k,xlabel,xpad,ypad,col in [('untreated','Unmodified',4,7,SLATE),('block','Broad block',7,0,RUST),
           ('select','Brake + selection',-58,15,SEA),('clear','Clearance',4,7,BLUE),('gate','Lipid stabilization',6,0,RUST),('combo','Combined',-33,11,SEA)]:
        v=z.loc[k]
        d.scatter(100*v.healthy,v.excess,s=85,color=col)
        d.annotate(xlabel,(100*v.healthy,v.excess),xytext=(xpad,ypad),textcoords='offset points',color=col,fontsize=9)
    d.set(xlim=(42,76),ylim=(-.06,1.05),xlabel='Healthy contacts (%)',ylabel='Excess activity index')
    save(f,'01_synapse')
def two():
    f,(a,b,c,d)=canvas('02    MEMORY AND SPREAD','Memory recovery depends on the information that survives',
        SIM+'    Random loss in 48 networks per level. Recall scores use only hidden details. The clock has no patient calibration.',
        SIM+'    HCP, Allen and FlyWire supply wiring priors. Shuffling within a network preserves lesion severity. Dotted lines mark illustrative loss levels.')
    z=read('memory').query("species=='human' & lesion=='random'")
    header(a,'A   Recovery after functional loss',SIM)
    for k,lab,col in [('silent','Silent contacts',SEA),('copies','Second copy',BLUE),('tags','Excitability',RUST),('core','Core',INK)]:
        r=z[z.method==k];r=r[r.eligible>=20]
        line(a,r.loss*100,r.fraction*100,col,lab)
    a.set(ylabel='Failed items rescued (%)',xlabel='Effective connections lost (%)',ylim=(-5,105))
    a.legend(loc='upper center',ncol=4,fontsize=8.1,columnspacing=1.2,handlelength=1.3);a.set_ylim(-5,119)
    header(b,'B   Replacing a count can damage recall',SIM)
    for k,lab,col in [('damage','Unrepaired',SLATE),('core','Core',SEA),('shuffled','Shuffled',RUST),('copies','Second copy',BLUE)]:
        r=z[z.method==k]
        line(b,r.loss*100,r.accuracy*100,col,lab)
    b.set(ylabel='Accuracy on hidden details (%)',xlabel='Effective connections lost (%)')
    b.legend(loc='lower left',fontsize=8.4)
    header(c,'C   Release changes the modeled loss clock',SIM)
    v=read('spread').query("species=='human'")
    for k,label,col in [('block','Broad block',RUST),('untreated','Unmodified',SLATE),('combo','Combined',SEA)]:
        t=v[(v.arm==k)&(v.month<=360)]
        c.plot(t.month/12,t.loss*100,color=col,label=label)
    for level in [50,75]:c.axhline(level,color=SLATE,ls=':',lw=1)
    c.set(xlabel='Model years',ylabel='Mean loss (%)',ylim=(15,100))
    c.legend(loc='lower right')
    header(d,'D   Shuffling scores makes little difference',SIM)
    v=read('marker_validation').query("lesion=='random'").set_index('species').loc[['human','mouse','fly']]
    q=np.arange(3)
    d.errorbar(q-.08,v.auc,yerr=[v.auc-v.lo,v.hi-v.auc],fmt='o',color=SEA,capsize=4,label='Cue stability · 95% interval')
    d.scatter(q+.08,v.sham_auc,marker='D',color=RUST,label='Within-network shuffle')
    d.axhline(.5,ls=':',color=SLATE);d.set_xticks(q,['HCP','Allen','FlyWire'])
    d.set(ylim=(.45,.95),ylabel='Held-out AUROC',xlabel='Wiring prior')
    d.legend(loc='upper center',ncol=2,fontsize=8)
    save(f,'02_memory')
def three():
    f,(a,b,c,d)=canvas('03    ADULT HUMAN TISSUE','A promising lipid signal still needs a direct human test',
        BOUND+'    The atlas measures gene expression and sampled cell fractions. These cannot identify which living synapses were removed.',
        BOUND+'    A  Shroff et al., preprint    B  SEA-AD donor split    C  GTEx human hippocampus and cerebellum    D  SEA-AD, high pathology and Braak V')
    header(a,'A   Annexin near ANO3 and ITPR1',HUMAN)
    s=pd.read_csv(ROOT/'molecular/data/shroff_annexin.csv').query("system=='Coculture' & direction=='V5-ITPR1'")
    for j,(u,v) in enumerate(s.groupby('unit')):
        color=[BLUE,RUST,SEA][j]
        for r in v.itertuples():a.plot([0,1],[r.solo*100,r.together*100],'-o',color=color,alpha=.46,ms=4,lw=1)
        line(a,[0,1],[100*v.solo.mean(),100*v.together.mean()],color,'Well '+str(j+1))
    a.set_xticks([0,1],['ANO3 alone','ANO3 + ITPR1 cluster'])
    a.set(xlim=(-.28,1.4),ylabel='Associated with Annexin (%)')
    a.legend(loc='upper left',fontsize=8.2)
    header(b,'B   Baseline RNA versus subtype decline',BOUND)
    t=read('subtype_prediction','adult').set_index('feature')
    u=read('split_bootstrap','adult').set_index('feature').iloc[:3]
    for i,k in enumerate(u.index):
        b.plot([u.loc[k,'low'],u.loc[k,'high']],[2-i]*2,color=SLATE)
        b.scatter(t.loc[k,'rank_association'],2-i,color=SEA,s=60,zorder=3)
    b.set_yticks(range(3),u.index[::-1]);b.axvline(0,color=SLATE,ls=':')
    b.set(xlim=(-.65,.78),ylim=(-.5,2.6),xlabel='Rank correlation · 95% donor bootstrap')
    b.text(.97,.04,'34 subtypes  /  ANO3 q = 0.21',transform=b.transAxes,ha='right',color=SLATE,fontsize=9)
    header(c,'C   Tau junction shares across 156 pairs',BOUND)
    t=read('gtex_paired','adult').query("reference=='Cerebellum'").set_index('feature').loc[['0N','1N','2N']]
    for shift,k,label,color in [(-.18,'hip_mean','Hippocampus',SEA),(.18,'ref_mean','Cerebellum',BLUE)]:
        bars=c.bar(np.arange(3)+shift,t[k],width=.33,color=color,label=label)
        c.bar_label(bars,fmt='%.1f',padding=2,fontsize=9)
    c.set_xticks([0,1,2],t.index)
    c.set(ylabel='Junction fraction (%)',ylim=(0,70))
    c.legend()
    header(d,'D   Engulfment signals in Micro-PVM nuclei',BOUND)
    u=read('sea_resilience','adult').query("pool=='Micro' & model=='pathology'").iloc[:7].iloc[::-1]
    d.axvline(1,color=SLATE,ls=':')
    for j,t in enumerate(u.itertuples()):
        col=SEA if j==0 else BLUE
        d.plot([t.low,t.high],[j,j],color=col,lw=2)
        d.scatter(t.estimate,j,color=col,s=42)
    d.set_yticks(range(7),['Composite','CD68','ITGAM','MERTK','TREM2','C3','C1q'])
    d.set(xlim=(.5,1.65),ylim=(-.6,6.6),xlabel='No dementia / dementia  ·  ratio and 95% interval')
    save(f,'03_tissue')
def four():
    f,(a,b,c,d)=canvas('04    TRIAL CONSTRAINTS','Multiple mechanisms can reproduce the same trial endpoint',
        BOUND+'    Drug effects, target markers, clinical scores and MRI have different scales. Only the week 79 clinical gap sets the model scale.',
        BOUND+'    A  FDA CLARITY Table 6    B  GENERATION group summaries    C  CLARITY MRI at week 79    D  Assumed residual benefit and cost')
    header(a,'A   Lecanemab · less worsening',TRIAL+'  +  '+SIM)
    o=pd.read_csv(DATA/'clarity.csv')
    a.errorbar(o.week,o.gap,yerr=[o.gap-o.lo,o.hi-o.gap],fmt='o',ms=5,color=INK,capsize=4,label='Observed · 95% interval')
    t=read('clinical_bridge','clinical')
    for model,label,col in [('proportional','Proportional',SEA),('two_year_lag','Delayed',RUST)]:
        z=t[(t.model==model)&(t.study=='CLARITY')];a.plot(z.week,z.predicted,color=col,label=label)
    a.axhline(0,color=SLATE,ls=':');a.set(xticks=o.week,xlabel='Week',ylabel='CDR-SB advantage (points)')
    a.legend(loc='upper left',fontsize=8.4)
    header(b,'B   Umibecestat · change after withdrawal',TRIAL)
    t=pd.read_csv(ROOT/'clinical/data/washout.csv').iloc[:4]
    b.bar(np.arange(4),t.active-t.placebo,color=[RUST,RUST,RUST,SEA],width=.55)
    b.set_xticks(range(4),['Week 13','Week 26','Last on','Last off'])
    b.set(ylabel='Treated minus placebo (RBANS)',ylim=(-3.25,.25))
    b.axhline(0,color=SLATE,lw=1)
    for i,x in enumerate(t.active-t.placebo):b.text(i,x-.11,f'{x:.1f}',ha='center',va='top')
    header(c,'C   Same excess volume loss of 4.077 mL',SIM)
    t=read('identical_endpoints').iloc[:3]
    left=np.zeros(3);negative=np.zeros(3)
    for k,label,col in [('neuropil','Neuropil',RUST),('soma','Soma','#e39a68'),('plaque','Plaque',INK),
                        ('glia','Glia',SEA),('interstitial_fluid','Fluid',BLUE)]:
        c.barh([2,1,0],t[k],left=np.where(t[k].values<0,negative,left),color=col,height=.5,label=label)
        left+=np.maximum(0,t[k].values);negative+=np.minimum(0,t[k].values)
    c.set_yticks([2,1,0],['Non-neural','Neural loss','Preserved'])
    c.set(xlabel='Components of excess loss (mL)',ylim=(-.46,3.04))
    c.axvline(4.077,color=INK,lw=1,ls=':',ymax=.8);c.axvline(0,lw=1,color=SLATE);c.legend(loc='upper center',ncol=5,fontsize=8,columnspacing=.8,handlelength=1.1)
    header(d,'D   What would exceed 36% slowing?',SIM)
    x=np.arange(101)/100
    for cost,col in [(0,SEA),(.03,BLUE),(.08,RUST)]:
        y=(.451/1.663+(1-.451/1.663)*x-cost)*100
        d.plot(x*100,y,color=col,label=f'{cost*100:.0f} point cost')
    d.axhline(36,color=INK,ls=':');d.set(xlim=(0,50),ylim=(15,67),xlabel='Fraction of residual worsening prevented (%)',ylabel='Modeled slowing (%)')
    d.legend(fontsize=8,loc='upper left')
    save(f,'04_trials')
def build():
    one();two();three();four()
if __name__=='__main__':build()
