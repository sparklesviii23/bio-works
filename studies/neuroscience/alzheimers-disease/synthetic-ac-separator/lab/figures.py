"""Vector scientific figures plus a typeset and bookmarked atlas."""
from __future__ import annotations
from io import BytesIO
import subprocess,sys,os
from .config import *
from .control import H,F,PERIOD
from .biology import LN2
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib import colors as mc
from matplotlib.patches import Rectangle,FancyBboxPatch
from matplotlib.ticker import PercentFormatter,FuncFormatter
from matplotlib.lines import Line2D
# Prefer the active Python environment. On this workstation the packaged
# PDF utilities are also available in the read-only local runtime.
if os.environ.get('SEPARATOR_PDF_PACKAGES'):
    sys.path.append(os.environ['SEPARATOR_PDF_PACKAGES'])
else:
    for folder in (Path.home()/'.cache').glob('*-runtimes/*-primary-runtime/dependencies/python/lib/python3.12/site-packages'):
        if (folder/'reportlab').is_dir() and (folder/'pypdf').is_dir():sys.path.append(str(folder))
from reportlab.pdfgen.canvas import Canvas
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib.colors import HexColor
from pypdf import PdfReader,PdfWriter

HERE=ROOT/'figures'
W,HGT=1008,648
INK='#162f36';MUTED='#4e6568';LINE='#d8e1de';LIGHT='#e7f2eb';PAPER='#fffefa'
A='#00786e';B='#a35b05';C='#6849b3'
COLORS=(A,B,C)
DASH=('-',(0,(5,2.4)),(0,(1.2,2.0)))
plt.rcParams.update({'font.size':10.2,'font.family':'DejaVu Sans',
    'text.color':INK,'axes.labelcolor':MUTED,'xtick.color':MUTED,'ytick.color':MUTED,
    'axes.labelsize':10,'axes.titleweight':'bold','axes.titlesize':12.5,'axes.titlepad':13,
    'xtick.labelsize':9.2,'ytick.labelsize':9.2,'legend.fontsize':9.5,
    'axes.spines.right':False,'axes.spines.top':False,'axes.spines.left':False,
    'axes.edgecolor':LINE,'axes.facecolor':'none','axes.axisbelow':True,
    'xtick.major.size':0,'ytick.major.size':0,'lines.solid_capstyle':'round',
    'lines.dash_capstyle':'round','mathtext.fontset':'dejavusans','pdf.fonttype':42})

def new():
    return plt.figure(figsize=(W/72,HGT/72),dpi=110,facecolor='none')

def ax(f,x,y,w,h,title='',grid=True):
    p=f.add_axes([x/W,y/HGT,w/W,h/HGT])
    if grid:p.grid(axis='y',color=LINE,lw=.75)
    if title:p.set_title(title,loc='left')
    p.tick_params(axis='both',pad=5)
    return p

def text(f,x,y,s,size=10,color=MUTED,bold=False,**kw):
    f.text(x/W,y/HGT,s,fontsize=size,color=color,weight='bold' if bold else 'normal',**kw)

def series(p,t,z,lw=2.2,**kw):
    for i in [1,2,0]:
        p.plot(t,z[i],color=COLORS[i],ls=DASH[i],lw=lw,**kw)

def header(f,i,title,sub,foot1,foot2):
    # All page furniture is typeset separately to keep the graph layer vector.
    raw=BytesIO();c=Canvas(raw,pagesize=(W,HGT),invariant=True)
    def line(x,y,s,size=10,name='Sans',color=INK,align='left'):
        c.setFillColor(HexColor(color));c.setFont(name,size)
        assert pdfmetrics.stringWidth(s,name,size) <= W-82,(s,size)
        if align=='left':c.drawString(x,y,s)
        else:c.drawRightString(x,y,s)
    c.setFillColor(HexColor(PAPER));c.rect(0,0,W,HGT,stroke=0,fill=1)
    line(44,616,LABEL,9,'Bold',A)
    line(W-44,616,'MECHANISM LABORATORY    /    '+str(i).zfill(2),9,'Bold',MUTED,'right')
    c.setStrokeColor(HexColor(LINE));c.setLineWidth(.8);c.line(44,604,W-44,604)
    line(44,565,title,25.5,'Serif')
    line(44,541,sub,11.3,'Sans',MUTED)
    c.setFillColor(HexColor(LIGHT));c.roundRect(44,20,W-88,55,7,stroke=0,fill=1)
    line(58,52,foot1,10.6,'Bold','#174e48');line(58,34,foot2,9.5,'Sans','#345f58')
    c.showPage();c.save()
    base=PdfReader(raw).pages[0]
    layer=BytesIO()
    f.savefig(layer,format='pdf',transparent=True,metadata={'CreationDate':None})
    plt.close(f)
    base.merge_page(PdfReader(layer).pages[0])
    return title,base

def key(f,y=504,x=48):
    for j,(s,dx) in enumerate(zip(['A   Delayed response','B   Retained rate','C   Direct response'],[0,190,360])):
        f.add_artist(Line2D([(x+dx)/W,(x+dx+23)/W],[y/HGT,y/HGT],transform=f.transFigure,
                              lw=2.7,color=COLORS[j],ls=DASH[j]))
        text(f,x+dx+30,y-3,s,10,INK,True)

def ramp(h,r):
    t=np.linspace(0,84,1681)
    u=r+(1-r)*np.clip(abs(t-42)/28-.25,0,1)
    k=LN2/h;dt=t[1]-t[0]
    x=np.ones(len(u))
    for j in range(1,len(x)):
        change=(u[j]-u[j-1])/dt
        x[j]=u[j]+(x[j-1]-u[j-1])*np.exp(-k*dt)+change*np.expm1(-k*dt)/k
    return t,u,x

def one():
    f=new();key(f)
    p=ax(f,81,314,346,141,'01    Six-month clinical scores')
    t=[0,6,12,18];z=[0,.172,.366,.451]
    for j in range(3):p.plot(t,z,ls=DASH[j],lw=6-1.6*j,marker='o',ms=10-2*j,color=COLORS[j])
    p.set(xlim=(-.5,18.75),ylim=(-.02,.54),xticks=t,yticks=[0,.15,.3,.45],xlabel='Month',ylabel='Benefit in CDR-SB points')
    for j in [1,2,3]:p.annotate(f'{z[j]:.3f}',(t[j],z[j]),xytext=(-6 if j==3 else 0,10),textcoords='offset points',ha='center',fontsize=9.6,weight='bold')
    text(f,80,252,'A, B and C coincide at every reference visit.',10.6,INK,True)
    text(f,80,233,'These are the printed FAS+ benefits from Study 301.',9.6)
    text(f,80,217,'The full alignment includes 18 published contrasts,',9.6)
    text(f,80,201,'including 12 at six-month visits. The two analyses',9.6)
    text(f,80,185,'share participants. A common time trend forces the tie.',9.6)
    text(f,80,145,'51.4%',24,A,True)
    text(f,180,156,'A vs C in the earlier 32-point benchmark.',9.4,INK,True)
    text(f,180,140,'The exact match here gives 50% by construction.',9.3)
    x,u,a=ramp(14,.15)
    p=ax(f,535,325,403,132,'02    Exposure and the local benefit rate')
    p.fill(u,a,color='#cce6db',alpha=.7)
    p.plot([1,1],[a[-1],1],ls=':',lw=1,c=A)
    series(p,u,[a,np.ones_like(a),u])
    for j in [334,1290]:
        p.annotate('',xy=(u[j+35],a[j+35]),xytext=(u[j],a[j]),arrowprops=dict(arrowstyle='-|>',mutation_scale=15,color=A,lw=1.5))
    p.text(.36,.52,'A  loops',fontsize=10,color=A,ha='center',weight='bold')
    p.set(xlim=(.1,1.04),ylim=(.08,1.09),yticks=[.15,.5,1],xticks=[.15,.4,.6,.8,1],xlabel='Effective input',ylabel='Benefit rate')
    p=ax(f,535,124,403,117,'03    The same excursion over time')
    series(p,x,[a,np.ones_like(a),u])
    p.set(xticks=[0,7,21,35,49,63,77,84],yticks=[.15,.5,1],xlim=(0,84),ylim=(.08,1.09),xlabel='Elapsed days',ylabel='Benefit rate')
    return header(f,1,'A delay leaves a loop in a chart of rates',
        'Start at full benefit, lower the effective input, then bring it back. The two visits to the same input level reveal the delay.',
        'A takes a different path back. C retraces its path. B keeps its rate when the input falls.',
        'Idealized 14-day half-time and 15% floor. Loop area is positive for A from equilibrium. Distinguishing B from C also requires a level comparison.')


def two():
    f=new();key(f)
    viewer=viewer_cache()
    path=viewer['paths']['gap90'];days=np.array(path['days'])
    v=1+.85*np.array(path['u']);a=1+.85*np.array(path['A'][HGRID.index(14)])
    pos=read_json('designs')['D4']['days']
    p=ax(f,81,309,856,153,'The selected 12-visit chart')
    for t in path['pulse']:p.axvline(t,color='#b5c5c0',lw=.8,zorder=0)
    for left,right in [(15,27),(89,96)]:p.axvspan(left,right,color='#dfefe7',zorder=0)
    series(p,days,[a,np.ones(len(v)),v],lw=2.1)
    for y,c in zip([a,np.ones(len(v)),v],COLORS):
        p.scatter(pos,y[np.array(pos)-DAY0],s=35,fc=c,ec='white',lw=.9,zorder=5)
    p.set(xlim=(-30,149),ylim=(.05,1.51),xticks=[-28,0,17,25,42,63,83,94,103,120,146],
           yticks=[.15,.5,1,1.4],ylabel='Relative benefit rate')
    p.text(21,1.36,'Early gap',fontsize=9.4,weight='bold',ha='center')
    p.text(92,1.36,'Return',fontsize=9.4,weight='bold',ha='center')
    text(f,81,266,'Planned days     −28    −16    0    17    25    83    87    91    94    103    143    146',11.5,INK,True)
    p=ax(f,82,125,393,89,'The sign of the restart difference')
    rows=read_csv('check',ROOT/'contrast')
    x=np.arange(len(rows))
    p.axhline(0,color=MUTED,lw=.8)
    for j,k in enumerate(CLASSES):
        p.bar(x+(j-1)*.23,[float(r['rebound_'+k]) for r in rows],.215,color=COLORS[j])
    p.scatter(x,[float(r['rebound_B']) for r in rows],color=B,s=20,zorder=3)
    p.set(xticks=x,xticklabels=['3.5','7','14','30','90'],yticks=[-.5,0,.3],ylim=(-.56,.36),
          xlabel='Response half-time in days',ylabel='Rate difference')
    text(f,532,220,'One indicator, four planned readings',12.5,INK,True)
    for i,t in enumerate(['Average the rapid readings on days 91 and 94 when','they fall within five days of the recorded return.', 'Subtract the same person’s average on days 17 and 25.', 'Average the differences across eligible people.']):
        text(f,532,198-15*i,t,10)
    text(f,532,117,'Negative → A       Near zero → B       Positive → C',10.8,A,True)
    return header(f,2,'Compare the early gap with the first days back',
      'The input returns at synthetic day 90. Dots mark planned times on the mean 14-day response. Grey lines mark nominal pulses.',
      'With 256 people, four readings alone gave at least 98.6% three-way accuracy under the reference assumptions.',
      'The rapid sensor must measure the benefit rate. Its assumed half-time is 0.75 day. The full chart pairs it with digital cognition. No clinical guidance.')

def three():
    f=new();key(f)
    with np.load(ROOT/'charts/charts.npz',allow_pickle=False) as z:
        j=4
        for key0,title,left,y,ylab in [('cdr','Half-point clinical score',82,331,'CDR-SB points'),
                  ('weekly','Weekly digital test',548,331,'Point-equivalents'),
                  ('rapid','Rapid sensor',82,124,'Signal units'),
                  ('p_tau217','Illustrative plasma p-tau217 signal',548,124,'Change index, pp')]:
            p=ax(f,left,y,389,121,title)
            d=z[key0+'_day'][j]+.5
            v=z[key0][:,j]
            p.axvspan(0,90,color='#f2f3ed',zorder=-4)
            p.axvline(95,color='#8f9e98',ls='--',lw=1)
            for i,k in enumerate(CLASSES):
                p.plot(d,v[i],lw=[3.5,2.4,1.6][i],ls=DASH[i],c=COLORS[i],marker='o',ms=6-i,alpha=.94)
            p.set(xticks=[-28,0,30,60,95,120,146],xlim=(-33,156),ylabel=ylab,xlabel='Recorded day')
    return header(f,3,'A single noisy record hides most of the signal',
       'Synthetic record 005. The same person and noise are reused for all three possible outcomes. The planned return at 90 occurred at 95.',
       'Overlapping symbols are intentional. The classifier compares groups, and the short-term clinical changes can be tiny.',
       'The grey region is the nominal gap. Plasma is an illustrative, benefit-oriented index with a 60-day measurement half-time and 14 pp noise SD.')

def gettable(file,keys,condition=lambda x:True):
    return {tuple(row[k] for k in keys):row for row in read_csv(file) if condition(row)}

def tile(f,x,y,w,h,tab,rows,cols,title,lo=1/3,strings=None,fontsize=10.4):
    p=ax(f,x,y,w,h,title,False)
    v=np.asarray(tab)
    norm=mc.Normalize(vmin=lo,vmax=1.,clip=True)
    colors=mc.LinearSegmentedColormap.from_list('scores',['#f5eee0','#c8e0d4','#007569','#004c48'])
    p.imshow(v,cmap=colors,norm=norm,aspect='auto',interpolation='nearest')
    for j in range(len(cols)):
        for i in range(len(rows)):
            z=v[i,j]
            label=(f'{100*z:.1f}' if z<.9995 else ('100' if z==1. else '>99.9')) if strings is None else strings[i][j]
            p.text(j,i,label,ha='center',va='center',weight='bold',color='white' if norm(z)>.57 else INK,fontsize=fontsize)
    p.set_xticks(range(len(cols)),cols);p.set_yticks(range(len(rows)),rows)
    for side in p.spines.values():side.set_visible(False)
    for j in range(len(cols)-1):p.axvline(j+.5,c=PAPER,lw=2)
    for i in range(len(rows)-1):p.axhline(i+.5,c=PAPER,lw=2)
    return p

def four():
    f=new()
    hold=gettable('holdout',['design','h_days'],lambda r:r['N']=='256')
    hours=['3.5','7','14','30','90']
    names=['Coarse score','Gap + digital','Switch + digital','Paired chart']
    for i,(k,title) in enumerate([('blind_ac_accuracy','A vs C   ·   chance 50%'),('blind_three_accuracy','A vs B vs C   ·   chance 33⅓%')]):
        a=[[float(hold[d,h][k]) for h in hours] for d in DESIGNS]
        tile(f,150+i*470,337,333,141,a,names,hours,title,.5 if i==0 else 1/3)
        text(f,225+i*470,294,'Response half-time in days',9.8)
    s=gettable('requirements',['design','h_days'],lambda r:r['target']=='0.95')
    t=[[int(s[d,h]['N_three_power']) for h in hours] for d in DESIGNS]
    vals=[[f'{q/1.e9:.1f} billion' if q>1.e9 else f'{q:,}' for q in row] for row in t]
    tile(f,150,129,802,116,1-np.log10(np.array(t))/11,names,hours,
         'Reference group size for 95% power to identify the correct mechanism',0,vals,10.6)
    text(f,436,91,'Response half-time in days',9.8)
    return header(f,4,'Timing alone cannot replace a responsive readout',
       'Balanced accuracy in percent with speed hidden. Each cell uses 5,000 resampled groups of 256 per mechanism, from 12,000 held-out people.',
       'The paired chart separates the mechanisms under the simulated sensor assumptions. A displayed 100 means no observed errors.',
       'Lower table uses the known-speed Gaussian model and a stricter rejection rule. Coarse estimates are unstable extrapolations. Forced ties need infinite N.')


def five():
    f=new()
    rows=read_csv('adversarial')
    readable=read_csv('readable_rules')
    pairs=[('two_speed','Two speeds'),('four_hill','Four Hill components'),('up_20','Drift +0.020 points'),
        ('informative','Selective early pause'),('joint','All four above'),('wide_windows','Up to 8 days of jitter'),
        ('missed','Many missed events'),('noise_x2','Double the noise'),('half_residual','50% residual activity'),
        ('high_residual','90% residual activity'),('sensor3','Sensor lag 3 days'),('alias','C sensor copies A'),
        ('input_only','Exposure-only reading'),('joint_brutal','Combined severe attack')]
    for j,(k,title) in enumerate([('three_accuracy','Three-way accuracy'),('ac_accuracy','A vs C accuracy')]):
        a=[]
        for code,name in pairs:
            s=min(float(t['blind_'+k]) for t in rows if t['scenario']==code and t['design']=='D4')
            x=[min(float(t[k]) for t in readable if t['scenario']==code and t['method']==m and t['N']=='256')
                for m in ['full','four']]
            a.append([s,*x])
        tile(f,[213,680][j],152,254,330,a,[z for code,z in pairs],['Full rule','3 contrasts','4 readings'],
             title,[1/3,.5][j],fontsize=10)
    text(f,48,100,'Each cell takes the lowest balanced accuracy over the five speeds. The event-aligned rules use actual return dates and only the rapid sensor.',9.8)
    return header(f,5,'A sensor can imitate the very delay we want to detect',
       'Accuracy in percent for the selected chart and two simpler alternatives. All rules stay frozen as conditions change. Group size is 256.',
       'Timing and participation errors cost precision. A hidden sensor delay can erase the A versus C distinction entirely.',
       'The severe attack includes slow and weak readout, misses, dropout, drift and extra noise. A displayed 100 means no errors observed in that test.')

def six():
    f=new();key(f)
    t=np.linspace(0,84,1500)
    p=ax(f,81,332,386,124,'Fast and slow switching')
    # Periodic rectangular low and high plateaus, drawn in two stacked bands.
    for T,base in [(14,1.25),(84,0)]:
        k=LN2/14
        s=t%T
        a=np.exp(-k*T/2)
        u=(s>=T/2).astype(float)
        x=np.where(s<T/2,np.exp(-k*s)/(1+a),1-np.exp(-k*(s-T/2))/(1+a))
        series(p,t,[base+x,base+np.ones_like(t),base+u],lw=1.85)
    p.set(xlim=(0,84),ylim=(-.05,2.38),xticks=[0,14,28,42,56,70,84],yticks=[.5,1.75],yticklabels=['84 d','14 d'],xlabel='Elapsed days')
    p=ax(f,548,332,389,124,'Response at one frequency')
    q=np.geomspace(.5,180,400);z=H(1,q)
    p.semilogx(q,abs(z),lw=2.15,c=INK,label='Amplitude')
    p.semilogx(q,z.imag,lw=2.45,c=A,label='Scaled loop area')
    p.axvline(F,ls='--',color=MUTED,lw=.9)
    p.annotate('Peak at 9.065',xy=(F,.5),xytext=(29,.57),arrowprops=dict(arrowstyle='->',color=MUTED),fontsize=9.6)
    p.set(xticks=[.5,2,10,50,180],xlim=(.5,180),ylim=(0,1.07),yticks=[0,.5,1],xlabel='Period divided by response half-time')
    p.xaxis.set_major_formatter(FuncFormatter(lambda v,i:f'{v:g}'))
    p.legend(loc='upper left',frameon=False,fontsize=8.5)
    p=ax(f,81,125,386,120,'After cancelling a shared sensor delay')
    x=H(np.geomspace(.01,2.e4,800),PERIOD)
    p.plot(x.real,x.imag,color='#9fc8be',lw=1.6)
    for i,h in enumerate(HS):
        v=H(h,PERIOD)
        p.scatter(v.real,v.imag,color=A,s=34)
        p.annotate(f'{h:g} d',(v.real,v.imag),xytext=[(9,0),(8,0),(1,8),(-34,3),(-29,9)][i],textcoords='offset points',fontsize=8.6)
    p.scatter([0,1],[0,0],color=[B,C],s=36)
    p.text(-.04,.055,'B',weight='bold',color=B)
    p.text(1.015,.035,'C',weight='bold',color=C)
    p.set(xlim=(-.12,1.14),ylim=(-.035,.59),yticks=[0,.25,.5],xticks=[0,.25,.5,.75,1],xlabel='In-phase component',ylabel='Delayed component')
    rows=read_csv('control_experiment')
    p=ax(f,547,125,392,120,'A vs C with a reference channel')
    names=['Shared lag','C imitates A','Calibrated C']
    for code,z,name in zip(('shared','alias','calibrated_alias'),[A,C,B],names):
        vals=[float(r['ac_accuracy']) for r in rows if r['known_speed']=='0' and r['visits']=='48'
              and r['scenario']==code and r['N']=='256']
        p.plot(range(5),vals,lw=2,marker='o',ms=4,color=z,label=name)
    p.set(xlim=(-.1,4.2),ylim=(.42,1.05),xticks=range(5),xticklabels=['3.5','7','14','30','90'],
          yticks=[.5,.75,1],xlabel='Response half-time in days')
    p.yaxis.set_major_formatter(PercentFormatter(1))
    p.legend(loc='lower center',bbox_to_anchor=(.5,.16),ncol=3,fontsize=8,frameon=False,handlelength=1.5)
    return header(f,6,'Use a reference signal to locate the source of lag',
      'A follows slowly changing inputs more closely. In a separate sinusoidal experiment, comparing two channels cancels a shared linear filter.',
      'A single 160.88-day cycle length maximizes geometric separation across 3.5–90 days under the ideal harmonic model.',
      'Lower right uses 48 observations over two steady cycles, 256 people and 4,000 trials per class. Calibration adds another 48 readings. Gains must be known.')


def seven():
    f=new()
    hold=read_csv('channels')
    pairs=[('paired','Paired chart'),('rapid_only','Rapid only'),('digital_only','Digital only'),
           ('p_tau217','p-tau217'),('GFAP','GFAP'),('YWHAG_NPTX2','YWHAG:NPTX2'),('TMS_EEG_P30','TMS-EEG P30')]
    tab=[[float(z['blind_three_accuracy']) for z in hold if z['channel']==ch] for ch,_ in pairs]
    tile(f,150,310,352,166,tab,[q for _,q in pairs],['3.5','7','14','30','90'],'Three-way accuracy in percent')
    text(f,215,266,'Response half-time in days',9.8)
    text(f,566,489,'What the sensor has to do',12.6,INK,True)
    for i,t in enumerate(['Follow the benefit rate quickly and reproducibly.',
             'The first row assumes a 0.75-day measurement',
             'half-time, full coupling and noise SD of 0.8 times',
             'the full change. Removing digital readings costs little.',
             '',
             'The four named examples are hypothetical. Their',
             'assumed half-times are 60, 90, 14 and 1 day, with',
             'noise SDs of 1.4, 1.8, 1.8 and 2.5 times the change.',
             'Each is paired with the digital channel.']):
        text(f,566,464-i*18,t,10.6)
    table=read_csv('tolerance')
    ref=[r for r in table if r['N']=='256' and r['design']=='D4' and r['target']=='0.95']
    for i,(k,title) in enumerate([('sigma_three_accuracy','Largest sensor SD at 15% residual'),
                ('residual_three_accuracy','Largest residual at sensor SD 0.8')]):
        p=ax(f,81+461*i,124,396,98,title)
        vals=[float(r[k]) for r in ref]
        p.bar(range(5),vals,width=.65,color=[A,A,A,A,B])
        p.set(xticks=range(5),xticklabels=['3.5','7','14','30','90'],ylim=(0,[3.65,1.][i]),
          yticks=([0,1,2,3] if i==0 else [0,.25,.5,.75,1]),xlabel='Response half-time in days')
        if i:p.yaxis.set_major_formatter(PercentFormatter(1))
        for j,q in enumerate(vals):
            p.annotate(f'{q:.1%}' if i else f'{q:.2f}',(j,q),xytext=(0,4),textcoords='offset points',
                       fontsize=9.6,ha='center',weight='bold')
    return header(f,7,'The fast measurement carries nearly all the information',
        'Top panel uses 3,000 resampled groups of 256 per mechanism. Every biological transfer and gain in this comparison is a simulation assumption.',
        'Bottom panels each vary one quantity to the 95% accuracy boundary, with the speed known and the rule recalibrated.',
        'A delayed sensor used without recalibration can fail far earlier. A displayed 100 means no errors observed. No named readout is validated for this purpose.')

def eight():
    f=new()
    z=read_csv('rank_tests')
    sizes=sorted(set(int(row['N']) for row in z))
    p=ax(f,85,318,428,151,'Accuracy and the hardest case')
    for k,color,title in [('forced_accuracy',INK,'Average accuracy'),('three_power',A,'Minimum correct declaration')]:
        v=[min(float(r[k]) for r in z if int(r['N'])==n) for n in sizes]
        p.plot(sizes,v,lw=2.2,ms=4,color=color,marker='o',label=title)
    p.axhline(.95,lw=.8,c=B,ls='--')
    p.set(xlim=(12,520),xticks=[16,64,128,192,256,352,416,512],yticks=[0,.25,.5,.75,.95],ylim=(0,1.04),xlabel='Synthetic people per group')
    p.yaxis.set_major_formatter(PercentFormatter(1))
    p.legend(loc='lower right',frameon=False,fontsize=8.6)
    text(f,569,485,'A group can get an inconclusive result',12,INK,True)
    for i,t in enumerate(['Accuracy forces an answer every time. The stricter',
        'test can abstain if a competing explanation is still',
        'plausible. Each choice must defeat the other two.',
        '',
        'The curves show the lowest performance across',
        'five response speeds. The hardest case is slow A,',
        'which can look much like permanent protection.']):
        text(f,569,459-i*18,t,10.5)
    text(f,52,234,'Independent confirmation with the scoring rule frozen',13,INK,True)
    xs=[55,242,418,603,791]
    for x,label in zip(xs,['Group size','Mean accuracy','Worst declaration','Lower bound','False declaration']):
        text(f,x,202,label,10.3,INK,True)
    for j,(n,file) in enumerate([(352,'confirmation'),(416,'confirmation_416')]):
        v=[z for z in read_csv(file) if z['rule']=='rank']
        def low(k):return min(float(s[k]) for s in v)
        worst=max(float(s['worst_false_declaration']) for s in v)
        for i,(x,val) in enumerate(zip(xs,[str(n),f"{low('three_accuracy'):.2%}",f"{low('three_power'):.2%}",
                     f"{low('simultaneous_min_lower'):.2%}",f"{worst:.2%}"])):
            text(f,x,172-j*28,val,12.6,A if i==2 else INK,True)
    text(f,54,104,'Each row uses 5,120 disjoint groups per class. Lower bounds cover all five speeds, three labels and two rules within that fixed-size check.',9.8)
    return header(f,8,'Give the test permission to say “inconclusive”',
      'The test receives no speed label. A separate set of simulated groups supplies cutoffs for each competing explanation.',
      'Reported accuracy is the lowest balanced accuracy over the five speeds. Worst declaration takes the least successful class too.',
      'Bounds reflect Monte Carlo uncertainty within the stated model. No synthetic classification result determines the mechanism in humans.')

def nine():
    f=new();key(f)
    h=14.;k=LN2/h;r=.15
    t=np.linspace(-14,84,1961)
    g=1-r
    q=np.clip(t,0,42)
    restor=np.maximum(0,t-42)
    amount=g*(-np.expm1(-k*q))*np.exp(-k*restor)
    u=1-g*((t>=0)&(t<42))
    a=1-amount
    p=ax(f,82,329,386,126,'A sharp step changes the local slope')
    p.axvspan(0,42,color='#f2f3ed',zorder=-4)
    series(p,t,[a,np.ones_like(t),u])
    p.set(xlim=(-14,84),ylim=(.05,1.08),xticks=[-14,0,14,28,42,56,70,84],yticks=[.15,.5,1],
           ylabel='Normalized rate',xlabel='Elapsed days')
    p=ax(f,546,329,392,126,'The cumulative clinical changes are small')
    c=-GAIN*g*q
    y=c+GAIN*amount/k
    series(p,t,[y,np.zeros_like(t),c])
    p.set(xlim=(-14,84),ylim=(-.034,.003),xticks=[-14,0,14,28,42,56,70,84],yticks=[0,-.01,-.02,-.03],
        ylabel='Departure in points',xlabel='Elapsed days')
    p=ax(f,82,124,386,113,'Four slopes from five score readings')
    for j,z in enumerate([a,np.ones_like(t),u]):
        means=[1]+([r+g*(-np.expm1(-k*h))/(k*h)*2**(-i) for i in range(3)] if j==0 else
           [1 if j==1 else r]*3)
        p.plot(range(4),means,c=COLORS[j],ls=DASH[j],marker='o',ms=5,lw=2.2)
    p.set(xlim=(-.12,3.12),ylim=(.05,1.09),yticks=[.15,.5,1],xticks=range(4),
        xticklabels=['Before','First','Second','Third'],ylabel='Window mean',xlabel='Successive 14-day windows')
    text(f,528,249,'Two differences remove a linear rate trend',12.1,INK,True)
    text(f,528,223,'P  =  first  −  2 × second  +  third',11.3,A,True)
    text(f,528,202,'Q  =  before  −  2 × first  +  second',11.3,A,True)
    for i,t0 in enumerate(['With exact readings, A gives P > 0. For the other two,',
           'P is zero. Then Q separates B (zero) from C (positive).',
           'True exposure must hold a plateau. Residual drug in',
           'the body can make the apparent slope bend by itself.']):
        text(f,528,176-16*i,t0,10.2)
    return header(f,9,'A five-reading test works in the ideal step experiment',
       'A single synthetic person starts at equilibrium. The input falls to 15% for 42 days, then returns. The response half-time is 14 days.',
       'By day 42 the full clinical separation between the plotted mechanisms is under 0.03 points, far below a half-point step.',
       'Cumulative curves subtract the unchanged-input path. The exact sign test applies to a known input plateau. See the error bounds in the proof notes.')

def ten():
    f=new()
    rows=[r for r in read_csv('screen') if r['design']=='D4' and r['h_days']=='90']
    p=ax(f,85,306,388,161,'The closest other pattern is an 84-day gap')
    lengths=[28,42,56,70,84,90]
    for mode,c,name in [('gap',A,'Gap'),('step',C,'Partial step')]:
        dd=[float(next(z for z in rows if z['waveform']==mode+str(t) and z['method']=='optimized_12')['worst_d']) for t in lengths]
        p.plot(lengths,dd,color=c,lw=2.5,marker='o',ms=5,label=name)
    p.set(xticks=lengths,yticks=[0,.05,.1,.15,.2,.25],xlim=(25,93),ylim=(0,.26),
        xlabel='Nominal gap or partial-step duration in days',ylabel='Worst distance')
    p.legend(loc='upper left',frameon=False)
    p=ax(f,552,306,382,161,'Selected times and regular visits')
    q=[r for r in rows if r['waveform']=='gap90']
    for z,col,label in [('optimized',A,'Selected visits'),('every',B,'Regular visits')]:
        a=sorted((int(t['visits']),float(t['worst_d'])) for t in q if t['method'].startswith(z))
        x,y=zip(*a)
        p.plot(x,y,marker='o',color=col,lw=2.4,ms=5,label=label)
    p.set(xticks=[8,12,16,20,25],yticks=[.15,.2,.25,.30],ylim=(.145,.30),xlabel='Number of visits',ylabel='Worst distance')
    p.legend(loc='lower right',frameon=False)
    total=sum(int(t['total']) for t in read_csv('discrete_search'))
    a=read_json('designs')['D4']
    text(f,54,211,f'{total/1e12:.2f} trillion',23,A,True)
    text(f,54,188,'allowed input and schedule combinations',10,INK,True)
    text(f,54,151,f"{a['worst_d']:.6f}",23,A,True)
    text(f,54,128,'largest minimum standardized distance',10,INK,True)
    text(f,469,220,'How the numerical certificate works',12.4,INK,True)
    for i,sentence in enumerate(['Any candidate’s worst distance is at most its distance between',
            'slow A and B. Bounding that single pair removes nearly all',
            'choices. The winning schedule reaches that bound at 90 days.',
            'The same dates maximize the minimum over all 15 comparisons',
            'in the finite discovery model with four dates fixed.']):
        text(f,469,197-i*17,sentence,10.1)
    return header(f,10,'The search picks the same dates twice',
       'The discovery criterion protects the weakest pair at the hardest speed. Larger distances mean clearer separation under the fitted noise model.',
       'A separate branch-and-bound search confirmed the 12-visit optimum within the specified 19-pattern library.',
       'Discovery cohort of 2,048. Curves show discovery scores. The certificate uses floating-point arithmetic and only applies at 12 visits.')


def eleven():
    f=new();key(f)
    rows=read_csv('timing_window')
    for x0,h in [(84,3.5),(555,14.)]:
        q=[r for r in rows if float(r['h_days'])==h]
        t=[float(r['post_time']) for r in q]
        z=np.array([[float(r[key]) for r in q] for key in CLASSES])
        p=ax(f,x0,311,384,145,f'{h:g}-day response half-time')
        p.axvspan(1.0,6.0,color=LIGHT,zorder=-2)
        series(p,t,z,lw=2.2,marker='o',ms=3.1)
        p.set(xlim=(0,14),ylim=(-.69,.55),xticks=range(0,15,2),yticks=[-.6,-.4,-.2,0,.2,.4],
           ylabel='Change from early gap',xlabel='Days since the actual return')
    text(f,52,224,'Read the sign while it lasts',12.1,INK,True)
    for i,t in enumerate(['Each dot compares a fresh reading with the mean on',
         'days 17 and 25. At the fastest speed the two signals',
         'have opposite signs from +1.5 through +5.5 days on',
         'this grid. Earlier, the instrument is still catching up.',
         'Later, the delayed response has caught up too.']):
        text(f,52,201-i*17,t,10.1)
    data=read_csv('compact_confirmation')
    text(f,517,224,'Independent groups with speed hidden',12.1,INK,True)
    for j,(xx,lab) in enumerate([(517,'Rapid readings'),(697,'Group'),(762,'Accuracy'),(892,'Lower*')]):
        text(f,xx,198,lab,9.5,MUTED,True)
    for j,(mode,name) in enumerate([('full','Three comparisons'),('four','One comparison')]):
        q=[r for r in data if r['rule']==mode]
        a=[100*float(r['three_accuracy']) for r in q]
        bound=100*min(float(r['simultaneous_min_lower']) for r in q)
        for xx,lab in [(517,name),(697,q[0]['N']),(762,f'{min(a):.2f}–{max(a):.2f}%'),(892,f'{bound:.2f}%')]:
            text(f,xx,173-j*24,lab,10.2,INK,xx==762)
    text(f,517,119,'* Simultaneous lower limit on the weakest correct declaration.',9.3)
    return header(f,11,'A short window reveals opposite responses',
        'Mean rapid signal in 10,532 eligible simulated people. The curves include the 0.75-day instrument response and omit random reading error.',
        'Three comparisons reached at least 99.1% three-way accuracy in new groups of 128. Four readings also worked at 256.',
        'Accuracy averages the three mechanisms. The limits cover 30 class, speed and rule combinations within the simulation. The green band marks days 1 to 6.')

def twelve():
    f=new()
    rows=[r for r in read_csv('recalibrated') if r['N']=='256']
    labels=[('reference','Reference'),('sensor3','3-day sensor'),('sensor14','14-day sensor'),
            ('wide_windows','Wider visits'),('half_coupling','Half coupling'),
            ('high_residual','High residual'),('joint_brutal','Combined severe'),('input_only','Input only'),('alias','C copies A')]
    for j,(metric,title) in enumerate([('three','All three mechanisms'),('ac','A versus C only')]):
        x0=157+j*460
        p=ax(f,x0,145,315,307,title)
        p.set(xlim=(.295,1.023),ylim=(-.53,len(labels)-.47),xticks=[1/3,.5,.75,.95],
              xticklabels=['33⅓%','50%','75%','95%'],yticks=range(len(labels)),
              yticklabels=[s for _,s in labels[::-1]],xlabel='Worst accuracy across five speeds')
        p.axvline([1/3,.5][j],color=MUTED,lw=1.1,ls=(0,(3,3)))
        p.axvline(.95,color=A,lw=1.1,ls=(0,(2,4)),alpha=.5)
        for k,(key0,_) in enumerate(labels[::-1]):
            r0=[r for r in rows if r['scenario']==key0]
            vals=[min(float(r[q+'_'+metric+'_accuracy']) for r in r0) for q in ['frozen','informed']]
            p.plot(vals,[k,k],lw=3.2,c='#b6c8c0',zorder=1)
            p.plot(vals[0],k,ls='',marker='o',color=B,ms=8.5,zorder=3,mfc=PAPER,mew=1.8)
            p.plot(vals[1],k,ls='',marker='D',color=A,ms=5.1,zorder=4)
    for xx,c,m,lab in [(50,B,'o','Fixed reference model'),(290,A,'D','Calibrated on separate data for each scenario')]:
        f.add_artist(Line2D([xx/W],[506/HGT],transform=f.transFigure,marker=m,ms=7.6 if c==B else 5.2,
            color=c,mfc=PAPER if c==B else c,mew=1.6))
        text(f,xx+14,503,lab,10,INK,True)
    text(f,789,503,'Dashed line   /   chance',9.4)
    return header(f,12,'Calibration can rescue a slow instrument',
        'The full paired chart uses both digital and rapid readings. Each point shows the lowest average accuracy over the five response speeds.',
        'For a three-day sensor, calibration lifted the lowest three-way result from 62.4% to 96.0%. A hidden copy of A still defeated A/C.',
        '512 groups of 256 per class and speed. Correct calibration assumes the scenario is known. When rapid signals coincide, only the digital channel can help.')


def thirteen():
    f=new()
    rows=read_csv('matched_repeats')
    n=[128,256,512,1024,2048]
    p=ax(f,79,302,390,173,'Different delays across people')
    for scenario,name,c,style in [('matched','Matched',A,'-'),('staggered','Staggered phases',C,'--'),('slow_common','Long shared delay',B,':')]:
        y=[min(float(r['three_accuracy']) for r in rows if r['scenario']==scenario and int(r['N'])==k) for k in n]
        p.plot(range(5),y,lw=2.3,color=c,marker='o',ms=4.2,label=name,ls=style)
    p.set(xticks=range(5),xticklabels=['128','256','512','1,024','2,048'],ylim=(.3,1.025),
          yticks=[1/3,.5,.75,.95],yticklabels=['33⅓%','50%','75%','95%'],ylabel='Three-way accuracy',xlabel='People in each group')
    p.legend(loc='lower right',frameon=False,fontsize=8.5)
    p=ax(f,555,302,385,173,'A deliberate cross-record bias')
    q=read_csv('phase_confirmation')
    widths=[min(float(r['three_accuracy']) for r in q if r['scenario']==k) for k in
            ['serial_bias','phase_randomized','phase_locked_lag']]
    p.bar(range(3),widths,color=[B,A,C],width=.55)
    p.set(xticks=range(3),xticklabels=['Biased repeats','Random signs','Unequal filters\n+ random signs'],
           ylim=(0,1.15),yticks=[0,1/3,.75,1],yticklabels=['0%','33⅓%','75%','100%'],ylabel='Three-way accuracy')
    p.axhline(1/3,ls=(0,(4,4)),color=MUTED,lw=1)
    for i,x in enumerate(widths):p.text(i,x+.033,f'{100*x:.2f}%',ha='center',color=INK,weight='bold',fontsize=10.4)
    for j,(x0,title,ex) in enumerate([(49,'First pair the signals within each person',[
          'The response and effective input pass through the same',
          'filter. We compare one record with the other before',
          'averaging people. Their starting phases can differ.',
          'A shared delay can still make both signals too weak.']),
        (510,'Then reverse the wave at random',[
          'Each record starts at one of two opposite phases.',
          'After alignment, the signal keeps its direction while',
          'additive errors have randomized signs. A delay tied',
          'to the response itself survives this correction.'])]):
        text(f,x0,213,title,12.3,INK,True)
        for i,sentence in enumerate(ex):text(f,x0,187-i*18,sentence,10.4)
    return header(f,13,'Random phase separates a signal from a recording error',
        'Each person contributes two steady records with 24 paired observations each. The figures show the lowest accuracy across seven speed distributions.',
        'In a fresh test with 2,048 people per decision, the randomized design reached 98.62% under the additive recording error.',
        'The right panel uses 4,096 groups per class and speed distribution. In the last condition a response-only delay replaces the additive error. A/C fell to 50.02%.')

def fourteen():
    f=new()
    rows=read_csv('shared_errors')
    def val(n,b,sd,mode='narrow'):
        return min(float(r['correct_all']) for r in rows if int(r['batches'])==b and int(r['N'])==n
                  and r['mode']==mode and float(r['shared_SD'])==sd)
    p=ax(f,85,306,390,169,'A common error survives averaging')
    for n,b,c,lab,style in [(128,1,B,'128 people, 1 batch','-'),(1024,1,C,'1,024 people, 1 batch','--'),(128,16,A,'128 people, 16 batches','-')]:
        sd=sorted(set(float(r['shared_SD']) for r in rows if r['mode']=='narrow' and float(r['shared_SD'])<=.4))
        p.plot(sd,[val(n,b,s) for s in sd],c=c,lw=2.4,ms=4.6,marker='o',ls=style,label=lab)
    p.set(xticks=[0,.1,.2,.3,.4],xticklabels=['0','0.1','0.2','0.3','0.4'],ylim=(.52,1.03),yticks=[.6,.7,.8,.9,1],
        yticklabels=['60%','70%','80%','90%','100%'],xlabel='Extra error SD for a shared batch at each visit',ylabel='Three-way accuracy')
    p.legend(frameon=False,loc='lower left',fontsize=8.7)
    p=ax(f,559,306,379,169,'Timing and batch error together')
    for i,(sd,c,lab) in enumerate([(0,A,'Independent noise'),(.08,C,'Plus shared error SD 0.08')]):
        y=[val(128,1,sd,mode) for mode in ('narrow','independent','time')]
        p.plot(np.arange(3)+.30*(i-.5),y,ls='',marker='o' if i==0 else 'D',ms=7.8,color=c,label=lab)
        for j,h in enumerate(y):p.text(j+.30*(i-.5),h+.004,f'{100*h:.1f}%',ha='center',fontsize=8.6,color=INK,weight='bold')
    p.set(xlim=(-.48,2.48),xticks=range(3),xticklabels=['±1 day','±8 days','±8 days\nregrouped'],ylim=(.90,1.012),yticks=[.90,.95,1],
          yticklabels=['90%','95%','100%'],ylabel='Three-way accuracy')
    p.legend(loc='lower left',frameon=False,ncol=2,fontsize=8.7)
    for x0,title,ex in [(49,'Change the source of the error',[
          'Everyone in a batch receives the same extra offset at',
          'a scheduled visit. Each new visit gets its own offset.',
          'A constant bias would cancel. A shifting bias remains.',
          'The 16-batch simulation uses independent errors.']),
        (512,'Use the actual timestamps',[
          'In the wider windows, every visit moves independently.',
          'The last comparison often loses usable pairs.',
          'Regrouping uses the actual dates to calculate only',
          'depth and rebound. Both versions use 128 people.'])]:
        text(f,x0,216,title,12.5,INK,True)
        for i,sentence in enumerate(ex):text(f,x0,190-i*18,sentence,10.4)
    return header(f,14,'More people cannot remove a shared recording error',
       'Each plotted value is the lowest three-way accuracy over five response speeds. The scales differ between panels to show small changes in timing.',
       'At shared SD 0.20, one batch gave 81.5% with 128 people or 83.9% with 1,024. Sixteen batches of eight gave 98.1%.',
       'Separate check with 524,288 synthetic profiles. The 16-batch comparison assumes independent batch effects. All group scores use the original rapid-channel centers.')

def fifteen():
    f=new()
    sample=read_csv('order_replay')
    data=read_csv('order_confirmation')
    def item(key):
        return next(t for t in sample if t['band']=='0' and t['channel']==key)
    p=ax(f,86,301,371,174,'First group  /  689 usable records',False)
    p.spines['bottom'].set_visible(False)
    p.set(xlim=(0,540),ylim=(-.55,2.76),yticks=[2,1,0],yticklabels=['A','B','C'],
          xlabel='Number of people',xticks=[0,100,200,300,400,500])
    for j,key0 in enumerate(['A3.5','B','C']):
        r=item(key0)
        for k,(col,label,color) in enumerate([('negative','Fell',A),('positive','Rose',C)]):
            v=int(r[col])
            y=2-j+.31*(.5-k)
            p.barh(y,v,height=.26,color=color,label=label if j==0 else '')
            p.text(int(r['cutoff'])+7 if abs(int(r['cutoff'])-v)<30 else v+7,y,str(v),ha='left',va='center',color=color,fontsize=9.4,weight='bold')
    k=int(r['cutoff'])
    p.axvline(k,color=INK,lw=1,ls=(0,(3,3)))
    p.text(k+6,2.53,str(k)+' needed',fontsize=9.2,color=INK,weight='bold')
    p.legend(loc='upper left',ncol=2,frameon=False,bbox_to_anchor=(-.04,1.05),fontsize=9.2)
    p=ax(f,559,301,380,174,'How often did the test find a drop?')
    for h,color,ls,marker in [('3.5',A,'-','o'),('90',INK,'--','s')]:
        rows=[r for r in data if r['h_days']==h and int(r['N'])<=1536]
        p.plot([int(r['N']) for r in rows],[float(r['A_negative']) for r in rows],
            color=color,lw=2.1,marker=marker,ms=5,ls=ls,label=h+'-day response')
    p.set(xticks=[128,512,1024,1536],xticklabels=['128','512','1,024','1,536'],
       yticks=[0,.25,.5,.75,1],yticklabels=['0%','25%','50%','75%','100%'],
       xlim=(54,1620),ylim=(-.02,1.04),xlabel='People per group',ylabel='Groups with negative evidence')
    p.legend(loc='lower right',frameon=False,fontsize=9.2)
    for x0,title,lines in [(48,'Four readings plus two input checks',[
      'First window, days 13.5 to 17.5. Second window,',
      '0.5 to 2.5 days after the actual return. Two exposure',
      'reports verify that the input was higher throughout',
      'the second window. The calculation corrects sensor lag.']),
      (511,'Why the sign matters',[
      'With a fixed response that rises or stays flat as input',
      'rises, a true drop is impossible. Independent symmetric',
      'noise can produce drops. The false alarm limit is 0.5%',
      'for each direction. A flat result remains inconclusive.'])]:
        text(f,x0,213,title,12.5,INK,True)
        for j,s in enumerate(lines):text(f,x0,187-j*18,s,10.4)
    return header(f,15,'When a drop rules out a direct response',
         'The test allows a different nondecreasing response curve for each person. A is the 3.5-day case in the left panel. B is flat and C is direct.',
         'At 1,024 people, the test detected the delayed pattern in 98.4–100% of groups across five speeds under reference conditions.',
         '4,096 disjoint groups per speed. Imperfect exposure reports have a 10% error bound. A hidden sensor delay or systematic drift can invalidate this test.')

def sixteen():
    f=new()
    rows=[r for r in read_csv('bracket_ablation') if r['h_days']=='3.5' and r['N']=='2048']
    settings=[('4','12','2'),('3','12','2'),('3','1','2'),('3','12','1'),('3','1','1')]
    def value(j,mode,shift,k):
        return float(next(r[k] for r in rows if (r['span'],r['return_hour'],r['return_end'])==settings[j]
                      and r['windows']==mode and float(r['drift_per_180'])==shift))
    p=ax(f,81,303,385,168,'Earlier readings catch the fastest lag')
    x=np.arange(len(settings))
    for mode,c,shift,lab in [('two',C,-.17,'Two windows'),('three',A,.17,'Three windows')]:
        v=[value(int(i),mode,0,'A_negative') for i in x]
        p.bar(x+shift,v,.31,color=c,label=lab)
    p.set(xticks=x,xticklabels=['4d, 12–60','3d, 12–60','3d, 1–60','3d, 12–36','3d, 1–36'],
          yticks=[0,.25,.5,.75,1],yticklabels=['0%','25%','50%','75%','100%'],
          xlabel='Outside span in days, then return window in hours',ylim=(0,1.08),ylabel='Groups detecting a fall in A')
    p.tick_params(axis='x',labelsize=8.2)
    p.legend(loc='upper left',frameon=False,fontsize=9.0,ncol=1)
    p=ax(f,559,303,380,168,'A steady drift can manufacture a change')
    for mode,color,marker,ls in [('three',A,'s','-'),('two',C,'o','--')]:
        vals=[1-value(4,mode,s,'B_middle') for s in (-.6,0,.6)]
        p.plot([-.6,0,.6],vals,color=color,marker=marker,ms=6.5,lw=2.2,ls=ls)
    p.text(-.42,.88,'Two windows',color=C,fontsize=9.8,weight='bold')
    p.text(.55,.085,'Three windows',ha='right',color=A,fontsize=9.8,weight='bold')
    p.set(yticks=[0,.25,.5,.75,1],yticklabels=['0%','25%','50%','75%','100%'],
          xticks=[-.6,0,.6],xticklabels=['−0.60','None','+0.60'],ylim=(-.04,1.06),xlim=(-.70,.70),
          xlabel='Sensor drift over 180 days',ylabel='Flat B called a rise or fall')
    for x0,title,lines in [(48,'Which change mattered?',[
        'With two windows, detection rose from 45.3% to 98.0%',
        'when the return reading started earlier and the windows',
        'were shortened. The third window raised this to 99.2%.',
        'All comparisons used the same eligible people.']),
        (510,'What the third window adds',[
        'Compare the return with a line drawn through the early',
        'and late readings, after correcting the instrument’s lag.',
        'Any constant offset and straight-line trend cancel out.',
        'A curved drift or shared visit shock can still mislead.'])]:
        text(f,x0,213,title,12.5,INK,True)
        for j,s in enumerate(lines):text(f,x0,187-j*18,s,10.4)
    return header(f,16,'Earlier timing catches lag. A third window removes drift.',
         'Same 256 groups of 2,048 in the combined challenge. The early and late windows start 13.5 days after their respective input events.',
         'A separate six-reading confirmation detected the fastest delayed response in 99.46% of 2,048-person groups under the combined challenge.',
         'Both tests use the known sensor half-time. The paired comparison above requires eligibility under all five calendars. The separate confirmation uses the selected calendar only.')

def seventeen():
    f=new()
    rows=[r for r in read_csv('digital_confirmation') if r['h_days']=='3.5']
    p=ax(f,82,302,395,172,'Fastest response  /  3.5 days')
    t=np.array([int(r['N']) for r in rows])
    for col,name,color,style,m in [('mean_oracle','Ideal observer, A/C',MUTED,':','s'),
                                  ('three_accuracy','All three',C,'--','D'),
                                  ('ac_accuracy','A vs C',A,'-','o')]:
        y=[float(r[col]) for r in rows]
        p.plot(t,y,ls=style,lw=2.1,marker=m,ms=5.1,color=color,label=name)
    p.set(xticks=[0,5000,10000,16000,20000],xticklabels=['0','5,000','10,000','16,000','20,000'],
        yticks=[.4,.6,.8,1],yticklabels=['40%','60%','80%','100%'],ylim=(.375,1.04),xlim=(-350,20500),
        xlabel='People per group',ylabel='Balanced accuracy')
    p.legend(loc='lower right',frameon=False,fontsize=9.2)
    p=ax(f,626,302,314,172,'What breaks the long chart?',False)
    z=[r for r in read_csv('digital_stress') if r['N']=='20000']
    for i,(tag,label) in enumerate([('reference','Reference'),('joint','Combined'),('double_error','Double noise'),
             ('half_residual','50% residual'),('joint_half','Both¹'),('no_signal','No change')]):
        q=min(float(r['three_accuracy']) for r in z if r['scenario']==tag)
        p.barh(5-i,q,height=.50,color=A if i<=1 else B if i<5 else MUTED)
        p.text(-.022,5-i,label,va='center',ha='right',fontsize=9.4,color=INK)
        p.text(q+.022,5-i,f'{100*q:.1f}%',va='center',fontsize=9.4,color=INK,weight='bold')
    p.set(yticks=[],xticks=[0,.25,.5,.75,1],xticklabels=['0','25%','50%','75%','100%'],
          ylim=(-.55,5.55),xlim=(0,1.2),xlabel='Worst-speed three-way accuracy at 20,000')
    p.axvline(1/3,color=INK,ls=(0,(2,3)),lw=1)
    for x0,title,lines in [(48,'Only memory readings and event times',[
          'The longer experiment uses 575 planned daily scores.',
          'A fixed model predicts six response shapes from the',
          'recorded events. The rule removes each person’s own',
          'starting level, straight-line trend and practice effect.']),
        (510,'What an ideal observer gets to know',[
          'The dotted line gives an upper limit with every personal',
          'parameter and the true response time supplied. The',
          'fitted rule never sees these. The left panel averages 512',
          'noise realizations for each of 100 disjoint groups.'])]:
        text(f,x0,213,title,12.5,INK,True)
        for j,s in enumerate(lines):text(f,x0,187-j*18,s,10.4)
    return header(f,17,'Daily memory scores can work at much larger scale',
       'A separate 18-month simulation with a 28-day lead-in. Nine 56-day intervals precede the final short intervals. The fast biological sensor is absent.',
       'For a 3.5-day lag, A/C accuracy rose from 56.1% with 128 people to 93.4% with 10,000 and 98.5% with 20,000.',
       '¹ Combined challenge with 50% residual activity. The stress panel uses six separate groups per setting, 2,048 noise draws each. The dashed line marks three-way chance.')

def eighteen():
    f=new()
    err=read_csv('calendar_errors')
    p=ax(f,81,302,385,170,'Shared error on the same calendar date')
    for span,lab,c,style,m in [('1','Same start',B,'-','o'),('56','56-day spread',A,'--','s'),('112','112-day spread',C,':','D')]:
        v=[r for r in err if r['h_days']=='3.5' and r['enrollment_days']==span and r['decay_days']=='16']
        p.plot([float(r['shared_day_sd']) for r in v],[float(r['ac_accuracy']) for r in v],
              label=lab,color=c,lw=2.1,marker=m,ms=5.1,ls=style)
    p.set(xticks=[0,.005,.01,.015,.02],xticklabels=['0','0.005','0.010','0.015','0.020'],
          yticks=[.5,.6,.7,.8,.9,1],yticklabels=['50%','60%','70%','80%','90%','100%'],
          xlabel='Shared digital error SD, with 16-day correlation',ylabel='A/C accuracy at 3.5 days',ylim=(.49,1.04))
    p.legend(loc='lower left',frameon=False,fontsize=8.6)
    p=ax(f,565,302,373,170,'Remove all common additive date effects')
    rows=read_csv('balanced_confirmation')
    for s,k,c,off,name in [('1','reference',B,-.26,'Same start'),('196','reference',A,0,'Staggered'),('196','joint',C,.26,'Staggered + challenge')]:
        v=[float(r['three_accuracy']) for r in rows if r['start_days']==s and r['scenario']==k]
        p.bar(np.arange(5)+off,v,width=.235,color=c,label=name)
    p.set(xticks=range(5),xticklabels=['3.5','7','14','30','90'],ylim=(0,1.27),
          yticks=[0,.25,.5,.75,1],yticklabels=['0%','25%','50%','75%','100%'],
          ylabel='Three-way accuracy',xlabel='Response half-time in days')
    p.legend(frameon=False,fontsize=8.1,ncol=3,loc='upper center',handlelength=1,handletextpad=.4,columnspacing=1.1)
    for x0,title,lines in [(48,'A shared error survives a large group',[
          'If everyone starts together, the same calendar date',
          'corresponds to the same part of the experiment.',
          'A shared error of SD 0.005 lowered fast A/C accuracy',
          'from 98.6% to 80.2%. Spreading start dates helped.']),
        (510,'Keep the signal while canceling the error',[
          'Weights sum to zero on each actual date. With starts',
          'spread across 196 days, different response stages can',
          'coexist on one date. The correction removes every',
          'shared additive shift, along with any fully shared signal.'])]:
        text(f,x0,213,title,12.5,INK,True)
        for j,s in enumerate(lines):text(f,x0,187-j*18,s,10.4)
    return header(f,18,'The calendar can hide a signal or reveal it',
        'Each digital-only group contains 20,000 people. The left panel uses the original memory rule. The right panel recomputes the weights and calibration.',
        'After balancing each calendar date, lowest three-way accuracy was 80.0% with aligned starts and 98.4% with staggered starts.',
        'Four groups in the left panel. The right panel compares four aligned and 12 staggered groups per condition. A combined challenge reduced staggered accuracy to 89.3%.')

def build():
    HERE.mkdir(exist_ok=True,parents=True)
    loc=Path(matplotlib.get_data_path())/'fonts/ttf'
    for name,file in [('Sans','DejaVuSans'),('Serif','DejaVuSerif'),('Bold','DejaVuSans-Bold')]:
        pdfmetrics.registerFont(TTFont(name,str(loc/(file+'.ttf'))))
    writer=PdfWriter()
    names=['01_loop','02_selected_chart','03_observations','04_accuracy','05_attacks','06_frequency','07_sensor','08_confirmation','09_step_test','10_design_search','11_sign_window','12_calibration','13_random_phase','14_shared_error','15_ordered_test','16_three_windows','17_daily_memory','18_calendar']
    for i,func in enumerate([one,two,three,four,five,six,seven,eight,nine,ten,eleven,twelve,thirteen,fourteen,fifteen,sixteen,seventeen,eighteen]):
        title,p=func()
        writer.add_page(p)
        writer.add_outline_item(title,i)
        print(i+1,title,flush=True)
    writer.add_metadata({'/Title':'Three mechanisms, one experiment','/Subject':LABEL,'/Author':'Experimental design laboratory'})
    dest=BytesIO()
    writer.write(dest)
    publish(HERE/'atlas.pdf',dest.getvalue())
    pdf=PdfReader(HERE/'atlas.pdf')
    assert len(pdf.pages)==18
    for i,(n,page) in enumerate(zip(names,pdf.pages),start=1):
        assert LABEL in page.extract_text()
        png=subprocess.check_output(['pdftoppm','-f',str(i),'-l',str(i),'-singlefile','-scale-to','2600',
                                      '-png',str(HERE/'atlas.pdf')])
        assert png[:4]==b'\x89PNG'
        publish(HERE/(n+'.png'),png)
    if os.environ.get('SEPARATOR_PROOFS')=='1':
        subprocess.run(['pdftoppm','-scale-to','1060','-png',str(HERE/'atlas.pdf'),str(ROOT/'.tmp/page')],check=True)
if __name__=='__main__':build()
