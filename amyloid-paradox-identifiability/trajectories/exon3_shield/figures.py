"""Generate vector and print-resolution figures from the exported tables."""
import os
from pathlib import Path
ROOT=Path(__file__).resolve().parent
os.environ.setdefault('MPLCONFIGDIR',str(ROOT/'.cache/mpl'))
import matplotlib as mpl
mpl.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.lines import Line2D
import numpy as np
import pandas as pd

INK='#142F46'; TEXT='#466075'; RED='#B54819'; TEAL='#00746B'; BLUE='#3264AF'; GRAY='#8A9DA9'
SIM='[IN-SILICO SIMULATION]';BOUND='[INFERRED BOUND]'
plt.rcParams.update({'font.family':'DejaVu Sans','font.size':10,'axes.spines.top':False,
                     'axes.spines.right':False,'axes.spines.left':False,'axes.edgecolor':'#A1B3C0',
                     'text.color':INK,'axes.labelcolor':TEXT,'xtick.color':TEXT,'ytick.color':TEXT,
                     'axes.titleweight':'bold','axes.labelsize':10,'legend.fontsize':9,
                     'legend.frameon':False,'ytick.major.size':0,'xtick.major.size':3,
                     'svg.fonttype':'none','svg.hashsalt':'exon3-figures'})
def load(name):
    return pd.read_csv(ROOT/'results'/(name+'.csv'))
def source(name):
    return pd.read_csv(ROOT/'data'/(name+'.csv'))
def layout(title,sub,ratio=(1,1)):
    f=plt.figure(figsize=(13,9.3),facecolor='white')
    f.text(.061,.952,title,fontsize=20,weight='bold',va='top')
    f.text(.061,.904,sub,fontsize=10,color=TEXT,va='top')
    gs=f.add_gridspec(2,2,left=.098,right=.965,top=.779,bottom=.104,
                      hspace=.70,wspace=.31,width_ratios=ratio)
    return f,[f.add_subplot(g) for g in gs]
def heading(ax,letter,title,label):
    ax.text(-.015,1.215,letter+'   '+title,transform=ax.transAxes,weight='bold',fontsize=12,va='bottom')
    ax.text(-.015,1.105,label,transform=ax.transAxes,fontsize=8.5,color=TEXT,va='bottom')
    ax.set_axisbelow(True)
def grid(ax,axis='x'):
    ax.grid(which='major',axis=axis,color='#E4EBEF',linewidth=.75)
def done(fig,name,foot):
    fig.text(.061,.021,foot,color=TEXT,fontsize=8.6)
    d=ROOT/'figures'; d.mkdir(exist_ok=True)
    for ext in ['png','svg']:
        fig.savefig(d/(name+'.'+ext),dpi=320,metadata={'Date':None} if ext=='svg' else {})
    plt.close(fig)
def cultures():
    fig,(a,b,c,d)=layout('Which explanations survive the human neuron data?',
        '[OBSERVED HUMAN NEURON]  Buchholz et al. 2025, Fig. 5B–C, G     /     Calcium activity after one hour of amyloid exposure     /     pp = percentage points')
    x=load('contrasts')[:8]; y=np.arange(8)
    heading(a,'A','Loss of spontaneous activity',BOUND+'  Means and approximate 95% Welch intervals')
    a.axvline(0,color=GRAY,lw=1)
    for j,row in x.iterrows():
        color=RED if j==4 else TEAL if j==5 else INK
        a.plot([row.low,row.high],[j,j],color=color,lw=1.6)
        a.scatter(row.pp,j,s=47,c=color,zorder=3)
        a.text(28,j,f'{row.pp:+.1f}',va='center',color=color,fontsize=9)
    a.set(yticks=y,yticklabels=[*x.contrast[:7],'GFP KO'],ylim=(7.55,-.55),xlim=(-16,35),xticks=[-10,0,10,20],
          xlabel='Control − exposed (% active, pp)')
    grid(a)
    heading(b,'B','Can baseline alone mimic the gap?',SIM+'  Fitted baseline model, separate GFP KO response')
    z=source('cultures'); grid(b,'y')
    fit=load('fits').query("model=='H4_baseline' and scope=='with_WT'").iloc[0]
    b.axhline(58-fit.g,color=BLUE,lw=1.8,ls='--')
    b.plot([49,69],[49,69],lw=1,color=GRAY,ls=':')
    for j,row in z.iterrows():
        co=RED if j==4 else TEAL if j==5 else INK
        b.errorbar(row.mean_control,row.mean_amyloid,xerr=row.sem_control,yerr=row.sem_amyloid,
                   fmt='o',color=co,ecolor=co,elinewidth=1,ms=5)
        offset=[(-23,-16),(-20,17),(25,1),(10,-16),(7,4),(5,5),(-15,-15),(-34,6)][j]
        b.annotate(row.form if j!=7 else 'GFP KO',(row.mean_control,row.mean_amyloid),
                   xytext=offset,textcoords='offset points',color=co,fontsize=8.4,
                   bbox=dict(facecolor='white',alpha=.9,edgecolor='none',pad=.4),
                   arrowprops=dict(arrowstyle='-',color=co,lw=.6) if j in (1,2,3) else None)
    b.text(68.9,55.94,f'{58-fit.g:.2f}%',ha='right',color=BLUE,fontsize=9,weight='bold')
    b.set(xlim=(49,69),ylim=(44.5,70.5),xlabel='Control (% active)',ylabel='Exposed (% active)',xticks=[50,55,60,65])
    heading(c,'C','How much attenuation is required?',SIM+'  Conditional profile with a common background')
    z=load('profiles');grid(c,'y')
    for key,label,color in [('primary','Basal pSer262',INK),('sorting','Plus sorting proxy',TEAL),
                            ('twice_variance','Double variance',RED)]:
        g=z[z.case==key];c.plot(g.ratio,g.delta,label=label,lw=2.3,color=color)
    c.axhline(3.84,ls='--',color=GRAY,lw=1)
    c.text(.03,4.04,'3.84 reference',color=TEXT,fontsize=8.5)
    c.legend(loc='upper left',borderaxespad=0)
    c.set(xlim=(0,1.02),ylim=(-.15,6.8),ylabel='Increase in weighted residual sum',xlabel='2N multiplier   (0 = full attenuation, 1 = none)')
    heading(d,'D','Predicting held-out responses',SIM+'  Seven holdouts across the six rescues and wild type')
    grid(d,'y')
    z=load('background')
    for i,(h,label,color) in enumerate([('H1_access','H1–H3',TEAL),('H4_baseline','H4 baseline',BLUE),('H4_noise','H4 noise',GRAY)]):
        pts=np.arange(2)+(i-1)*.23
        vals=z[z.model==h].cv7.to_numpy()
        d.bar(pts,vals,width=.20,color=color,label=label)
        for pos,v in zip(pts,vals):
            d.text(pos,v+.18,f'{v:.2f}',ha='center',fontsize=9)
    d.set(xticks=[0,1],xticklabels=['Common KO rule','Separate KO response'],ylabel='Held-out RMSE (pp)',ylim=(0,9.7))
    d.legend(loc='upper center',ncols=3,fontsize=8.5,columnspacing=1.3)
    done(fig,'01_cultures',BOUND+'  Panel B shows group means ± SEM. The dotted diagonal marks no effect. Intervals assume independent groups and four experiments per arm.')
def molecules():
    f,(a,b,c,d)=layout('One functional result, three different molecular explanations',
        SIM+'  Same fitted effective attenuation in each mechanism     /     Sequence coordinates use 441-residue tau     /     No measured spine kinetics')
    heading(a,'A','Where the insert sits',BOUND+'  UniProt P10636-8 and published binding regions')
    a.set(xlim=(0,450),ylim=(0,1),yticks=[],xticks=[1,100,200,300,400,441],xlabel='Residue on 2N4R tau')
    a.plot([1,441],[.50,.50],color='#C8D6DF',lw=10,solid_capstyle='butt')
    for l,h,col in [(45,73,GRAY),(74,102,RED),(176,182,TEAL),(213,219,TEAL),(241,253,TEAL),(275,305,BLUE)]:
        a.plot([l,h],[.50,.50],color=col,lw=15,solid_capstyle='butt')
    for x,label,xy,col in [(18,'Y18',(12,.84),INK),(29,'Y29',(23,.14),INK),(59,'E2',(70,.27),TEXT),(88,'Exon 3',(100,.85),RED),
                            (216,'Fyn SH3',(205,.87),TEAL),(262,'S262',(220,.14),INK),(290,'Exon 10',(322,.86),BLUE)]:
        a.annotate(label,(x,.50),xy,arrowprops=dict(arrowstyle='-',lw=1,color=col),ha='center',va='center',fontsize=9,color=col,weight='bold')
    a.plot([243,400],[.35,.35],color=TEXT,lw=1)
    a.text(340,.22,'Repeat-region test',ha='center',color=TEXT,fontsize=8.5)
    heading(b,'B','Distance-only contact estimates',SIM+'  Refit after constraining the contact ratio')
    g=load('geometry');grid(b,'y')
    for site,color,label in [(18,TEAL,'Fyn anchors, Y18'),(29,BLUE,'Repeat anchors, Y29')]:
        u=g[g.site==site]; b.scatter(u.contact_ratio,u.predicted_gap,s=42,color=color,label=label)
    b.axhline(17.469,color=RED,ls='--',lw=1.2)
    b.text(.69,16.3,'[INFERRED BOUND] Observed gap 17.47 pp',color=RED,fontsize=9,va='top')
    b.legend(loc='center right',bbox_to_anchor=(1,.60),fontsize=8.4)
    b.set(xlim=(.68,.91),ylim=(0,20),ylabel='Predicted gap (pp)',xlabel='Relative contact probability, 2N4R / 1N4R')
    heading(c,'C','Identical predicted activity curves',SIM+'  Simulated 2N4R loss above the fitted background')
    ts=load('traces'); grid(c,'y')
    for h,l,col,lw,ls in [('H1_access','H1 access',INK,5,'-'),('H2_coupling','H2 coupling','#EB965B',3,'--'),('H3_residence','H3 residence',TEAL,1.6,':')]:
        u=ts[(ts.model==h)&(ts.s<.1)];c.plot(u.minute,u.extra_pp,color=col,lw=lw,ls=ls,label=l)
    c.set(xlim=(0,60),ylim=(0,.64),xlabel='Time from exposure (minutes)',ylabel='Added loss (pp)')
    c.legend(loc='lower right',ncols=1)
    heading(d,'D','Which restoration closes the gap?',SIM+'  Matched starting activity and basal gate, gap in pp')
    r=load('rescue_test');r=r[r.match_basal_gate]
    v=r.gap_pp.to_numpy().reshape(4,4)
    d.imshow(v,cmap=mpl.colors.LinearSegmentedColormap.from_list('teal',['#E4F4F1',INK]),vmin=0,vmax=16,aspect='auto')
    for i,j in np.ndindex(v.shape):
        d.text(j,i,f'{v[i,j]:.1f}',ha='center',va='center',weight='bold',color=INK if v[i,j]<5 else 'white')
    d.set(xticks=range(4),xticklabels=['None','Access','Coupling','Residence'],yticks=range(4),
          yticklabels=['H1','H2','H3','H4'],xlabel='Restored 2N4R property')
    done(f,'02_mechanisms',BOUND+'  H1–H4 refer to mechanisms. Restoration denotes an ideal selective intervention. The repeat-region test does not locate a TYK2 binding residue.')
def brain():
    f,(a,b,c,d)=layout('A larger exon 3 signal can move a small fraction of total tau',
           '[OBSERVED HUMAN BRAIN]  GTEx v8 junction medians and Caffrey et al. allele ratios     /     H1 and H2 in this figure denote haplotypes')
    heading(a,'A','Regional 2N signal',BOUND+'  GTEx ratio of median junction counts into exon 4')
    r=load('regions').sort_values('f2')
    labels=['Cord','Putamen','Nigra','Caudate','Hippocampus','Amygdala','Cingulate','Accumbens',
            'Cortex','Hypothalamus','Frontal BA9','Cerebellum','Cerebellar hem.']
    cols=[TEAL if 'Cerebell' in i else RED if i=='Hippocampus' else INK for i in labels]
    a.barh(np.arange(len(r)),100*r.f2,color=cols,height=.6)
    a.set(yticks=range(len(r)),yticklabels=labels,ylim=(-.6,12.6),xlabel='2N proxy (% of 0N + 1N + 2N)',xlim=(0,6.8))
    a.tick_params(axis='y',labelsize=8);grid(a)
    heading(b,'B','Allelic expression in 14 brains','[OBSERVED HUMAN BRAIN]  Mean H2 / H1 transcript ratio ± SD')
    z=source('alleles');grid(b,'y');b.axhline(1,color=GRAY,ls='--')
    for i,(area,label,col) in enumerate([('BA46','Frontal BA46',TEAL),('pallidum','Globus pallidus',BLUE)]):
        x=np.arange(3)+.19*(i-.5);v=z[z.region==area]
        b.errorbar(x,v.H2_over_H1,yerr=v.SD,fmt='o',ms=7,lw=1.5,capsize=4,c=col,label=label)
    b.set(xticks=range(3),xticklabels=['0N','1N','2N'],xlim=(-.48,2.48),ylim=(.6,2.65),ylabel='H2 / H1')
    b.legend(loc='upper left')
    heading(c,'C','Which tau molecules change?',SIM+'  One H2 copy, direct mixture of observed drops')
    q="area=='BA46' and anchor=='Frontal_Cortex_BA9' and q==0.2 and model=='raw_drops'"
    z=load('brain_intervals').query(q).set_index('case')
    v=load('brain_effects').query(q).set_index('case')
    c.axvline(0,color=GRAY,ls='--');grid(c)
    order=['exchange','4R_only','3R_only','from_zero','all_ratios']
    for i,case in enumerate(order):
        g=z.loc[case]
        co=TEAL if i==0 else INK
        c.plot([g.low,g.high],[i,i],color=co,lw=2)
        c.scatter(v.loc[case].one_copy_pp,i,s=52,c=co,zorder=3)
    c.set(yticks=range(5),yticklabels=['Both R forms','4R only','3R only','From 0N','All ratios'],ylim=(4.5,-.5),
          xlabel='Change in activity loss (pp, negative = less loss)')
    c.tick_params(axis='y',labelsize=9)
    heading(d,'D','Disease associations differ in scale',BOUND+'  Published H2 odds ratios and 95% intervals')
    z=source('risk');grid(d);d.axvline(1,color=GRAY,ls='--')
    for i,row in z.iterrows():
        d.plot([row.lower,row.upper],[i,i],color=INK,lw=2)
        d.scatter(row.OR,i,c=RED if i==0 else TEAL,s=65,zorder=3)
        d.text(row.OR,i-.24,f'{row.OR:.2f}',ha='center',weight='bold',fontsize=9)
    d.set(xscale='log',yticks=range(3),yticklabels=z.disease,xlim=(.145,1.24),ylim=(2.45,-.58),xlabel='Odds ratio (log scale)')
    d.set_xticks([.2,.3,.5,.7,1],['0.2','0.3','0.5','0.7','1.0']);d.minorticks_off()
    done(f,'03_brain',BOUND+'  Panel C shows central inputs and 95% simulation ranges using a BA9 mixture. Panel D shows case–control associations from Zhang et al. 2017.')
if __name__=='__main__':
    cultures()
    molecules()
    brain()
