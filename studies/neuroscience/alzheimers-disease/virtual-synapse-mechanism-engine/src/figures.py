"""Small accessible vector plates. Every quantitative layer is computed."""
import math
from html import escape
import numpy as np
from .io import ROOT,read,publish,budget
from .engine import S,F,P,contact,controls,run,fast,series,ACTIONS
from .experiments import stage_states
from .pause import schedule
from .locked import selected

INK='#12283b'; DIM='#4b6376'; TEAL='#087c71'; RED='#c64e3e'; GOLD='#b47314'
BLUE='#2f62a4'; VIOLET='#8052a5'; PAPER='#ffffff'; GRID='#dce6eb'; PALE='#f2f7f8'
W,H=1280,920
TITLES=['architecture','boundaries','circuit','restart','rescue','neptune','observations','memory','discrimination','spiking','activity','return','history','energy','pulses','optical']
def num(x):return f'{float(x):.2f}'.rstrip('0').rstrip('.')

class Plate:
    def __init__(self,index,category,title,subtitle):
        self.index=index
        self.name=f'Fig{index}_{TITLES[index-1]}.svg'
        self.items=[f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}" role="img" aria-labelledby="ttl desc">',
            '<title id="ttl">'+escape(title)+'</title><desc id="desc">'+escape(subtitle)+'</desc>',
            '<style>text{font-family:Arial,Helvetica,sans-serif;font-variant-numeric:tabular-nums} .title{font-family:Georgia,serif}</style>']
        self.rect(0,0,W,H,PAPER)
        self.rect(0,0,10,H,TEAL)
        self.text(50,42,'FIGURE  '+str(index)+'     /     '+category.upper(),15,TEAL,700)
        self.text(W-48,42,'VIRTUAL SYNAPSE     ·     TIER 2',14,DIM,600,'end')
        self.text(48,91,title,39,INK,400,cls='title')
        self.text(50,127,subtitle,18,DIM)
        self.line(50,149,W-50,149,GRID,1.5)
    def line(self,x,y,x2,y2,c=INK,w=1,dash=''):
        self.path(f'M{num(x)} {num(y)}L{num(x2)} {num(y2)}',c,w,dash=dash)
    def path(self,d,stroke=INK,w=1,fill='none',op=1,dash=''):
        dash=f' stroke-dasharray="{dash}"' if dash else ''
        self.items.append(f'<path d="{d}" fill="{fill}" stroke="{stroke}" stroke-width="{w}" stroke-linejoin="round" stroke-linecap="round" opacity="{num(op)}"{dash}/>')
    def rect(self,x,y,w,h,fill,edge='none',r=0):
        self.items.append(f'<rect x="{num(x)}" y="{num(y)}" width="{num(w)}" height="{num(h)}" rx="{r}" fill="{fill}" stroke="{edge}"/>')
    def dot(self,x,y,r,color,edge='none'):
        self.items.append(f'<circle cx="{num(x)}" cy="{num(y)}" r="{r}" fill="{color}" stroke="{edge}"/>')
    def text(self,x,y,msg,size=16,c=INK,wt=400,anchor='start',cls='',rotate=0):
        trans=f' transform="rotate({rotate} {num(x)} {num(y)})"' if rotate else ''
        self.items.append(f'<text x="{num(x)}" y="{num(y)}" font-size="{size}" fill="{c}" font-weight="{wt}" text-anchor="{anchor}" class="{cls}"{trans}>{escape(str(msg))}</text>')
    def panel(self,x,y,code,title):
        self.rect(x,y-20,25,25,INK,r=4)
        self.text(x+12.5,y-1,code,15,PAPER,700,'middle')
        self.text(x+37,y,title,20,INK,600)
    def legend(self,x,y,labels):
        for label,col,width in labels:
            self.line(x,y-5,x+20,y-5,col,3.8)
            self.text(x+28,y,label,15,DIM,500)
            x+=width
    def arrow(self,x,y,a,b,col=TEAL):
        self.line(x,y,a,b,col,2)
        theta=math.atan2(b-y,a-x)
        for t in (theta-.54,theta+.54):self.line(a,b,a-9*math.cos(t),b-9*math.sin(t),col,2)
    def end(self,remark):
        self.line(50,H-65,W-50,H-65,GRID,1.5)
        self.text(50,H-30,remark,16,DIM)
        self.items.append('</svg>')
        return self.name,'\n'.join(self.items)+'\n'

def plot(f,x,y,w,h,xt,yt,xlabel,ylabel,xlim=None,ylim=None):
    if xlim is None:xlim=(xt[0],xt[-1])
    if ylim is None:ylim=(yt[0],yt[-1])
    X=lambda v:x+w*(v-xlim[0])/(xlim[1]-xlim[0])
    Y=lambda v:y+h-h*(v-ylim[0])/(ylim[1]-ylim[0])
    for v in yt:
        f.line(x,Y(v),x+w,Y(v),GRID,1)
        f.text(x-12,Y(v)+4,num(v),14,DIM,400,'end')
    f.line(x,y,x,y+h,DIM);f.line(x,y+h,x+w,y+h,DIM)
    for v in xt:
        f.line(X(v),y+h,X(v),y+h+5,DIM)
        f.text(X(v),y+h+23,num(v),14,DIM,400,'middle')
    f.text(x+w/2,y+h+47,xlabel,16,DIM,500,'middle')
    f.text(x-60,y+h/2,ylabel,16,DIM,500,'middle',rotate=-90)
    return X,Y

def curve(f,transform,xs,ys,col,width=3,dash='',marker=False):
    X,Y=transform
    xy=[(X(a),Y(b)) for a,b in zip(xs,ys) if b is not None and np.isfinite(b)]
    f.path('M'+'L'.join(num(a)+' '+num(b) for a,b in xy),col,width,dash=dash)
    if marker:
        for xx,yy in xy:f.dot(xx,yy,4.4,col,PAPER)
def shade(c1,c2,q):
    q=np.clip(q,0,1)
    return '#'+''.join(f'{round(int(c1[i:i+2],16)*(1-q)+int(c2[i:i+2],16)*q):02x}' for i in [1,3,5])

def heat(f,x,y,w,h,rows,labelsX,labelsY,color,xlabel,ylabel):
    ny,nx=len(rows),len(rows[0]);dx=w/nx;dy=h/ny
    for i,row in enumerate(rows):
        for j,r in enumerate(row):
            f.rect(x+j*dx,y+(ny-1-i)*dy,dx+.12,dy+.12,color(r))
    for j,c in labelsX:
        f.text(x+(j+.5)*dx,y+h+23,c,14,DIM,400,'middle')
    for i,c in labelsY:
        f.text(x-10,y+(ny-i-.5)*dy+5,c,14,DIM,400,'end')
    f.text(x+w/2,y+h+47,xlabel,16,DIM,500,'middle')
    f.text(x-55,y+h/2,ylabel,16,DIM,500,'middle',rotate=-90)
    return dx,dy
def scales(f,x,y,w,a,b,c1,c2,lab):
    for i in range(75):f.rect(x+i*w/75,y-11,w/75+.3,11,shade(c1,c2,i/74))
    f.text(x-7,y,a,14,DIM,500,'end');f.text(x+w+7,y,b,14,DIM)
    f.text(x+w+67,y,lab,14,DIM,500)

def architecture():
    p=selected()
    f=Plate(1,'Architecture','A fast electrical probe inside a slow remodeling model',
        'The current balance drives a single-event calculation. Its integrated fluxes feed a slower, shared excitatory and inhibitory circuit.')
    f.panel(50,192,'A','Fluxes and conserved pools')
    f.panel(732,192,'B','Electrical challenge')
    nodes=[
      (55,232,'Aβ occupancy','Binding   •   excess leak','Glial glutamate uptake',RED),
      (385,232,'Receptor current','AMPA   •   NMDA   •   GluN2B','Na⁺, K⁺ and Ca²⁺ fluxes',BLUE),
      (55,384,'Circuit feedback','Excitation   ↔   PV inhibition','Tau   •   Fyn   •   spillover',VIOLET),
      (385,384,'Calcium handling','Head   ↔   ER   ↔   mitochondria','PMCA, NCX and SERCA',BLUE),
      (55,536,'Postsynaptic response','Scaffold   •   actin   •   kinases','Synaptic + reserve + internal = 1',TEAL),
      (385,536,'Energy budget','Synthesis + neck flux = demand','ATP + ADP = 3 mM',TEAL),
      (55,688,'Immune decision','PS and C1q/C3 against CD47','Progress from 0 to 1',GOLD),
      (385,688,'Lipid traffic','Scrambling vs. inward transport','Inner PS + outer PS = 1',GOLD)]
    for x,y,title,r1,r2,c in nodes:
        f.rect(x,y,285,109,shade(PAPER,c,.062),shade(PAPER,c,.26),8)
        f.rect(x,y,5,109,c,r=2)
        f.text(x+17,y+31,title,19,c,700)
        f.text(x+17,y+59,r1,15.5,INK)
        f.text(x+17,y+84,r2,15.5,DIM)
    for start,end in [((340,286),(385,286)),((529,341),(529,384)),((529,493),(529,536)),((529,645),(529,688)),
          ((385,742),(340,742)),((385,590),(340,590)),((196,536),(196,493)),((196,341),(196,384)),
          ((385,438),(340,438))]:
        f.arrow(*start,*end)
    f.path('M210 384V363H363V306H385',VIOLET,1.8)
    f.arrow(362,306,385,306,VIOLET)
    f.text(57,827,'Arrows show selected dependencies. Substrate pools exchange with named reservoirs.',15,DIM)
    t,y=fast.trajectory(method='Radau',tol=5.e-9,duration=20.,sample=.05)
    a=plot(f,803,248,405,155,[0,5,10,15,20],[-80,-40,0,40],'Time after release (ms)','Voltage (mV)',ylim=(-85,55))
    curve(f,a,t,y[:,F['vh']],TEAL)
    curve(f,a,t,y[:,F['vp']],VIOLET,2.4)
    f.legend(804,226,[('Spine head',TEAL,140),('PV cell',VIOLET,100)])
    f.panel(732,499,'C','Calcium remains after the spike')
    c=plot(f,803,556,405,152,[0,5,10,15,20],[0,1,2,3],'Time after release (ms)','Bulk Ca²⁺ (µM)',ylim=(0,3.2))
    curve(f,c,t,y[:,F['bulk']],BLUE)
    f.text(804,531,'One glutamate release plus a dendritic pulse at 3–6 ms',15,DIM)
    peak=max(y[:,F['nano']]);bulk=max(y[:,F['bulk']])
    f.text(749,796,f'Peaks   ·   bulk {bulk:.2f} µM    /    nanodomain {peak:.1f} µM',18,BLUE,600)
    f.text(749,823,'The calcium compartments use effective buffer capacities.',15,DIM)
    return f.end('Tier 1 laws constrain the ledgers. The coupling rates, population closure and irreversible removal rule are Tier 2 assumptions.')

def load_ticks(g):
    return [(i,num(g['abeta_nM'][i]) if i in (0,24) else f"{g['abeta_nM'][i]:.1f}") for i in [0,5,10,15,20,24]]

def boundaries():
    f=Plate(2,'State dependence','The last safe withdrawal depends on the future input',
            'A narrow neck steepens the energy gradient. A separate accumulated signal decides removal. Only the latter is absorbing.')
    data=read('selected_landscape');g=data['grid']
    grid=np.array(g['energy']);pair=data['pair']
    f.panel(50,196,'A','Local ATP at 72 hours')
    f.panel(658,196,'B','Outer PS at 72 hours')
    radii=[(i,f"{1000*g['radius_um'][i]:.0f}") for i in [0,4,8,12,17]]
    for x,k,c,extreme,unit in [(112,0,TEAL,2.,'ATP (mM)'),(725,1,RED,.36,'Outer PS (%)')]:
        u=grid[:,:,k]
        heat(f,x,247,488,165,u,load_ticks(g),radii,
             lambda y:shade('#eff5f5',c,y/extreme),'Aβ (nM, log spacing)','Neck radius (nm)')
        scales(f,x+32,227,175,0,'2' if k==0 else '36','#eff5f5',c,unit)
    f.panel(50,511,'C','Two spines on the same branch')
    f.panel(658,511,'D','Withdrawal at 50 nM, then 14 days of washout')
    a=plot(f,112,572,488,174,[0,9,18,27,36,45],[0,.25,.5,.75,1],'Time under 7 nM exposure (days)','Removal progress')
    f.legend(112,548,[('19 nm neck',RED,167),('75 nm neck',TEAL,151)])
    for i,c in enumerate([RED,TEAL]):
        t=np.array(pair['hours'])/24
        z=np.array(pair['progress'])[:,i]
        curve(f,a,t,z,c)
    f.dot(a[0](pair['loss'][0]/24),a[1](1),5,RED)
    f.text(113,830,f"Loss at {pair['loss'][0]/24:.2f} days for the narrower neck only.",16,RED,600)
    b=data['boundary'][1]
    near=[q for q in b['probes'] if q['stop_h']>=148]
    a=plot(f,729,572,474,174,[148,156,164,172,178],[.80,.85,.90,.95,1.],
          'Exposure time at withdrawal (h)','Progress',ylim=(.76,1.006))
    f.legend(729,548,[('At withdrawal',BLUE,170),('Survival cutoff',RED,160)])
    for k,c in [('actual_progress',BLUE),('boundary',RED)]:
        curve(f,a,[r['stop_h'] for r in near],[r[k] for r in near],c)
    xx=a[0](b['first_unsafe_h'])
    f.line(xx,571,xx,746,DIM,1.4,'4 4')
    f.text(730,830,f"Stop at {b['last_safe_h']:.2f}–{b['first_unsafe_h']:.2f} h. Loss without a stop at {b['absorption_h']:.2f} h.",16,RED,600)
    return f.end('Each row changes neck radius at fixed 0.85 µm length. Panel D uses a standard 0.50 µm neck. The immune brake can still avert loss at the switch.')

def circuit():
    f=Plate(3,'Circuit response','A weak contact can sit in a more active circuit',
          'The mean excitatory rate reflects inhibition and extrasynaptic drive as well as recurrent transmission. A rate change does not establish bursting.')
    g=read('selected_landscape')['grid'];r=np.array(g['rates'])
    scale=g['reference_E_Hz']
    f.panel(50,193,'A','The same contact at 72 hours')
    f.panel(658,193,'B','Excitatory population rate at 72 hours')
    ylabels=[(i,f"{g['brakes'][i]:.2f}") for i in [0,4,8,12,17]]
    for x,k,c,hi,title in [(112,0,BLUE,1.,'Gain (% of baseline)'),(725,1,RED,10.,'E rate (Hz)')]:
        heat(f,x,247,488,165,r[:,:,k],load_ticks(g),ylabels,
             lambda y:shade('#eff5f5',c,y/hi),'Aβ (nM, log spacing)','GABA multiplier')
        scales(f,x+32,227,175,0,'100' if k==0 else '10','#eff5f5',c,title)
    f.panel(50,513,'C','Where both thresholds are crossed')
    f.panel(658,513,'D','Separate the two sources of excess activity')
    joint=(r[:,:,0]<.25)&(r[:,:,1]>scale*1.50)&(r[:,:,3]==0)
    labs=np.where(joint,3,np.where(r[:,:,0]<.25,1,np.where(r[:,:,1]>scale*1.50,2,0)))
    f.legend(81,550,[('Neither',GRID,104),('Gain <25%',BLUE,127),('E >1.5×',RED,117),('Both',TEAL,107)])
    heat(f,112,572,488,168,labs,load_ticks(g),ylabels,
         lambda k:[GRID,BLUE,RED,TEAL][int(k)],'Aβ (nM, log spacing)','GABA multiplier')
    f.text(96,825,f"Both cutoffs in {int(joint.sum())} of {joint.size} cells of the input grid.",17,TEAL,600)
    ab=read('obstructions')['ablations']['circuit']
    f.text(698,551,'Excitatory rate at 50 nM (Hz)',16,DIM)
    x0=922
    for i,(label,v) in enumerate(zip(['No intervention','Block extrasynaptic','Restore PV support','Both actions'],ab)):
        y=580+50*i
        f.text(699,y+12,label,16)
        f.rect(x0,y-6,64*v['eRate'],23,[RED,BLUE,VIOLET,TEAL][i],r=3)
        f.text(x0+64*v['eRate']+9,y+12,f"{v['eRate']:.2f}",16,INK,600)
    f.line(x0+64*scale,564,x0+64*scale,762,DIM,1.35,'5 3')
    f.text(x0+64*scale,787,f'Start {scale:.2f} Hz',15,DIM,400,'middle')
    ev=read('rechallenge')['evoked']
    f.text(698,825,f"Matched electrical test   ·   identical E spike counts at all {ev['grid_n']} inputs.",16,INK,500)
    return f.end('The map varies Aβ load and inhibitory strength. The cellular test applies an external current from 3 to 90 ms and counts upward crossings of 0 mV.')

def restart():
    f=Plate(4,'Pause and restart','Immediate, delayed and structural effects can coexist',
      'The first three panels follow the same surviving contact at 5 nM. The final panel tracks twelve heterogeneous contacts at a nominal 10 nM.')
    data=read('selected_pause')
    obs=schedule(selected(),5.,dt=.08)
    z=obs['s'][:,0];day=obs['days'];mask=day>=0
    x=(1.-z[mask,S['occ']])*100
    d=z[mask,S['direct']]*100;y=z[mask,S['syn']]/obs['base'][0,S['syn']]*100
    f.panel(50,193,'A','Story C   ·   Direct effect follows binding')
    f.panel(658,193,'B','Story A   ·   Receptors retain history')
    for origin,val,label,yt,lims in [(112,d,'Direct factor (%)',[96,97,98,99,100],(96,100.2)),
                 (730,y,'Receptors (% of start)',[70,80,90,100],(min(min(y)-2,70),102))]:
        a=plot(f,origin,243,475,176,[89,91,93,95,97,99],yt,
               'Unoccupied sites (%)',label,xlim=(88,100),ylim=lims)
        f.legend(origin,223,[('Pause',BLUE,120),('Restart',GOLD,136)])
        for ix,col in [(day[mask]<=90,BLUE),(day[mask]>=90,GOLD)]:
            curve(f,a,x[ix],val[ix],col,3.8 if col==BLUE else 2.4,'6 4' if col==GOLD else '')
        for daypoint in (17.5,91.5):
            i=np.argmin(abs(day[mask]-daypoint))
            f.dot(a[0](x[i]),a[1](val[i]),5,BLUE if daypoint<90 else GOLD,PAPER)
    f.panel(50,512,'C','Direction depends on what is measured')
    f.panel(658,512,'D','Story B   ·   Structural history persists after restart')
    f.legend(96,545,[('Direct',BLUE,116),('Receptors',RED,133),('Total gain',TEAL,133)])
    a=plot(f,112,569,475,185,[1.5,2.5,3.5,4.5,5.5],[-4,-3,-2,-1,0,1],
           'Days since restart','Change (points)',xlim=(1.34,5.66),ylim=(-4.4,1.1))
    f.line(a[0](1.34),a[1](0),a[0](5.66),a[1](0),DIM,1.25,'4 4')
    for name,color in [('direct',BLUE),('receptors',RED),('function',TEAL)]:
        vals=np.asarray(data['loads']['5.0']['readouts'][name]['daily'])
        curve(f,a,np.arange(1.5,6.),100*vals,color,2.9,marker=True)
    f.legend(715,545,[('Always on',TEAL,142),('Pause',GOLD,102),('No agent',RED,125)])
    a=plot(f,730,569,473,185,[-28,0,45,90,146],[0,3,6,9,12],
           'Days relative to start of pause','Intact contacts',ylim=(0,12.5))
    for ix in [0,90]:f.line(a[0](ix),568,a[0](ix),754,DIM,1.3,'4 4')
    for key,color in [('protected',TEAL),('pause',GOLD),('unprotected',RED)]:
        arr=data['ensemble']
        t=np.repeat(arr['day'],2)[1:]
        n=np.repeat(arr[key]['surviving'],2)[:-1]
        curve(f,a,t,n,color,3,'7 3' if key=='pause' else '')
    f.text(111,833,'Reference for change   ·   average on pause days 17.5 and 25.5.',15,DIM)
    f.text(730,833,'Activity decays while paused and resets at day 90.',15,DIM)
    return f.end('The pause protocol changes a simulated soluble bath. The graphs do not establish clinical timing, a treatment effect or a universal sequence in patients.')

def order_path(p,order):
    y=stage_states(p)[1]['late']
    m=contact()[None]
    times=[0.];z=[float(y[0,S['progress']])];gain=[]
    for h,act in [(24.,controls(50.,ACTIONS[order[0]])),(24.,controls(50.,ACTIONS[order[1]])),(72.,controls())]:
        t=np.arange(.25,h+.025,.25)
        q=series(m,act,p,t,y)
        times.extend(t+times[-1]);z.extend(q[:,0,S['progress']])
        y=q[-1]
    return times,z

def rescue():
    f=Plate(5,'Rescue order','The same two actions can give opposite outcomes',
       'Each action lasts 24 hours. Rows show the first action and columns the second. Success here requires six responses within 5% after 28 days.')
    state=read('selected_orders')['stages'];strict=read('strict_orders')['stages'];p=selected()
    names=['Clear Aβ','Energy','Scrambling ↓','Flipping ↑','PV support','Extra NMDAR ↓','Tau–Fyn ↓','Immune brake']
    for i,(stage,name) in enumerate([('early','Early'),('late','Near removal'),('removed','Removed')]):
        start=56+406*i
        f.panel(start,196,'ABC'[i],name)
        block=strict[stage]['2'];out=block['trials'].get('28',{})
        ok=lambda key:bool(out.get(key,[0,0])[1])
        ox=start+120;oy=243;size=28
        for r in range(8):
            f.text(ox+size*(r+.5),oy-9,str(r),15,DIM,600,'middle')
            f.text(ox-10,oy+size*r+19,str(r)+'  '+names[r],14,DIM,400,'end')
            for c in range(8):
                k=str(r)+str(c)
                color=TEAL if ok(k) and ok(k[::-1]) else BLUE if ok(k) else '#e4e9ec'
                f.rect(ox+c*size,oy+r*size,size-1,size-1,color,r=2)
                if ok(k) and not ok(k[::-1]):f.text(ox+c*size+13.5,oy+r*size+19,'✓',16,PAPER,700,'middle')
                elif not ok(k) and ok(k[::-1]):f.text(ox+c*size+13.5,oy+r*size+19,'×',20,RED,700,'middle')
        f.text(start+119,493,f"{block['days']['28']['strict']} / 64 pass at {state[stage]['hour']:.1f} h",16,INK,600)
    f.legend(96,532,[('Both orders pass',TEAL,232),('Only this order passes',BLUE,276),('Only the reverse passes',RED,281),('Unmarked gray cells fail',GRID,249)])
    f.line(50,551,1230,551,GRID,1.3)
    f.panel(50,591,'D','Crossing happens before the second action')
    a=plot(f,112,639,508,145,[0,24,48,72,96,120],[.6,.7,.8,.9,1.],
                 'Hours from the late trigger','Removal progress',ylim=(.60,1.02))
    for k in (24.,48.):f.line(a[0](k),639,a[0](k),784,DIM,1.2,'3 4')
    for order,col in [([7,4],TEAL),([4,7],RED)]:
        hours,pr=order_path(p,order)
        curve(f,a,hours,pr,col)
    f.legend(118,619,[('Immune → PV',TEAL,190),('PV → immune',RED,204)])
    f.panel(681,591,'E','Survival comes before full recovery')
    f.text(688,628,'Late-stage sequences',16,DIM)
    for x,label in [(942,'Tested'),(1052,'Day 14'),(1175,'Day 28')]:
        f.text(x,628,label,16,DIM,500,'end')
    for i,k in enumerate(['1','2','3']):
        group=strict['late'][k]
        y=669+40*i
        f.line(687,y-24,1185,y-24,GRID)
        f.text(688,y,['Single','Ordered pair','Ordered triple'][i],17)
        f.text(942,y,group['total'],18,INK,500,'end')
        for d,x in [('14',1052),('28',1175)]:
            f.text(x,y,group['days'][d]['strict'],19,TEAL if d=='28' else RED,700,'end')
    f.text(687,792,'Day counts refer to time after the last intervention.',15,DIM)
    f.text(687,821,'The late sham failed. Repeated actions are included.',15,DIM)
    return f.end('Absorption is irreversible by construction. In the late state the immune-first result occurred in 71 of 512 perturbations. No clinical sequence follows.')

def motif(f,x,y,key):
    # Schematics of hypotheses under test, never inferred atomic structures.
    if key=='coop':
        f.line(x,y+47,x+57,y+47,INK);f.line(x,y+47,x,y,INK)
        for n,c in [(2,BLUE),(4,TEAL)]:
            t=np.linspace(0,2.4,48);v=t**n/(1+t**n)
            f.path('M'+'L'.join(num(x+24*k)+' '+num(y+46-44*q) for k,q in zip(t,v)),c,2.2)
    if key=='transducer':
        for k in [0,7]:
            f.path(f'M{x} {y+30+k}q30 -43 64 0',TEAL,3)
        f.dot(x+32,y+12,7,GOLD)
        f.arrow(x+32,y+48,x+32,y+24,GOLD)
    if key=='valve':
        for k in [17,41]:f.line(x+k,y,x+k,y+51,BLUE,3)
        f.line(x+10,y+22,x+49,y+22,VIOLET,6)
        for k in [7,15,37]:f.dot(x+29,y+k,3,TEAL)
    if key=='proof':
        for k in [2,29,56]:f.dot(x+k,y+23,7,TEAL if k<50 else RED)
        for k in [10,37]:f.arrow(x+k,y+23,x+k+11,y+23,DIM)
        f.text(x+29,y+49,'ATP',12,INK,600,'middle')
    if key=='tether':
        f.rect(x,y+7,61,13,'#d7e9fd',BLUE,6);f.rect(x,y+33,61,15,'#feebce',GOLD,7)
        for k in (13,24,35,46):f.line(x+k,y+20,x+k,y+33,TEAL,2)
    if key=='shear':
        for k in [0,10,20]:
            f.dot(x+7+k,y+10,4,BLUE);f.rect(x+31+k,y+35,7,12,TEAL,r=2)
        f.arrow(x+13,y+25,x+50,y+25,RED)

def neptune():
    f=Plate(6,'Neptune atlas','The twelve internal tests do not force a new molecule',
         'A vector without added operators reaches zero benchmark deficit. The six mechanisms below are alternatives to challenge, with no Tier 3 assignments.')
    n=read('neptune');atlas=read('theoretical_atlas')
    f.panel(50,193,'A','Search for incompatible objectives')
    f.panel(654,193,'B','Number of missed tests on two axes')
    x=np.log10(1+np.asarray(n['pareto']['points']))
    a=plot(f,112,252,472,167,[0,.3,.6,.9,1.2],[0,2,4,6,8,10],
          'log₁₀(1 + pause deficit)','log₁₀(1 + other max)',xlim=(-.035,1.255),ylim=(-.25,10))
    coords=set()
    for u,v in x:
        # De-duplicate glyphs smaller than a pixel at publication scale.
        key=round(a[0](u)),round(a[1](v))
        if key in coords:continue
        f.dot(*key,2.4,'#748eae')
        coords.add(key)
    f.dot(a[0](0),a[1](0),5.4,TEAL)
    f.text(107,227,f"{n['global_total']:,} screens   ·   coincident points overlap",15,DIM)
    f.text(315,300,'Zero residual is attainable',17,TEAL,600)
    f.arrow(308,307,a[0](.02),a[1](.18),TEAL)
    g=n['two_axis_grid']
    dx,dy=heat(f,728,246,475,173,g['misses'],
            [(i,int(g['diffusion'][i])) for i in [0,4,9,13,16]],
            [(i,int(g['hours'][i])) for i in [0,3,7,14,20]],
            lambda k:[TEAL,'#e2e8ea','#c2d0db','#8aa9bd','#56758c'][k],
            'ATP mobility (µm²/s)   ·   tested values','Tau time (h)')
    px=g['diffusion'].index(n['optimal']['params']['diff'])
    py=g['hours'].index(n['optimal']['params']['tauHours'])
    f.dot(728+dx*(px+.5),246+(len(g['hours'])-py-.5)*dy,4.2,GOLD,PAPER)
    for i,c in enumerate([TEAL,'#e2e8ea','#c2d0db','#8aa9bd','#56758c']):
        f.rect(728+49*i,215,19,12,c)
        f.text(753+i*49,226,i,14,DIM)
    f.dot(1010,221,5,GOLD);f.text(1023,226,'Selected vector',15,DIM)
    f.panel(50,517,'C','Optional mechanism tests')
    f.text(1224,517,'Icons show functional ideas, without inferred molecular shapes.',16,DIM,400,'end')
    short=['Calcium cooperativity','Curvature sensing','Neck mobility','Recognition delay','Oxidative support','Nanocolumn displacement']
    desc=['Hill exponent 2 → 4','Bending gates lipid exchange','Limit ATP transport','Add an ATP-dependent step','Couple supply to load','Shift the release axis']
    for i,op in enumerate(n['grammar']['operations']):
        x0=50+397*(i%3);y0=542+146*(i//3)
        f.rect(x0,y0,383,131,PALE,GRID,8)
        f.text(x0+17,y0+27,short[i],18,INK,600)
        motif(f,x0+16,y0+50,op['name'])
        f.text(x0+99,y0+55,desc[i],15,DIM)
        f.text(x0+99,y0+81,f"{op['screen_passes']} / {op['tested']} screens pass",15,INK)
        f.text(x0+99,y0+107,f"After removal   ·   {op['removed']['passed']} / 12 tests pass",15,TEAL,600)
    assert not atlas['accepted_tier3']
    return f.end('Removal uses the matched vector for each selected extension. An unsuccessful finite search would also be insufficient to establish molecular necessity.')

def observations():
    f=Plate(7,'External check','A doubled lipid signal does not settle a spine’s fate',
      'Independent analysis of public mouse hippocampal-slice data. PSVue was measured at baseline and 2 hours. The outcome was visibility at 24 hours.')
    h=read('public_holdout');q=h['amyloid'];s=q['counts']
    f.panel(50,195,'A','Spines with at least doubled fluorescence')
    f.panel(653,195,'B','Disappearance by pretreatment proximity')
    f.legend(80,235,[('Still visible',TEAL,156),('Disappeared',RED,155)])
    n=sum(s[k][1] for k in ['doubled_near','doubled_far'])
    kept=n-sum(s[k][0] for k in ['doubled_near','doubled_far'])
    for j in range(n):
        f.dot(76+j%39*13,266+13*(j//39),4.8,TEAL if j<kept else RED)
    f.text(71,440,f'{kept} of {n} retained   ·   {kept/n:.1%}',23,TEAL,600)
    f.text(71,467,'Each dot represents one spine. Dots are grouped by outcome.',15,DIM)
    f.legend(701,235,[('Near astrocyte',BLUE,181),('Far',GOLD,118)])
    for i,(label,k) in enumerate([('Below 2×','lower'),('At least 2×','doubled')]):
        yy=283+i*86
        f.text(674,yy+22,label,17,INK,600)
        for j,(name,c) in enumerate([('near',BLUE),('far',GOLD)]):
            a,b,_=s[k+'_'+name]
            top=yy+j*30
            f.rect(793,top-12,a/b*474,20,c,r=2)
            f.text(803+a/b*474,top+3,f'{a}/{b} ({a/b:.1%})',15,INK)
    f.text(676,467,'The proximity association does not identify a causal effect.',15,DIM)
    f.line(50,495,1230,495,GRID)
    f.panel(50,544,'C','Risk ranking on each held-out mouse')
    f.panel(653,544,'D','What fraction recovered original function?')
    a=plot(f,113,606,477,158,[1,3,5,7,9,12],[.4,.5,.6,.7,.8,.9],
        'Held-out mouse (ordered by AUC)','AUC',xlim=(.5,12.5),ylim=(.38,.95))
    idx=h['model_order'].index('full')
    aucs=sorted(row[idx][0] for row in q['per_mouse'].values())
    y=q['averages'][idx][0]
    f.line(a[0](.5),a[1](y),a[0](12.5),a[1](y),TEAL,2,'5 4')
    for j,r in enumerate(aucs):
        f.line(a[0](j+1),a[1](.5),a[0](j+1),a[1](r),BLUE,2.5)
        f.dot(a[0](j+1),a[1](r),5,BLUE)
    f.text(112,584,f'Mean AUC {y:.3f}   ·   balanced accuracy {q["averages"][idx][1]:.1%}',16,TEAL,600)
    f.rect(661,579,552,233,PALE,GRID,9)
    f.text(685,620,'If the same spine must remain visible',18,INK,600)
    f.text(685,680,f'0 to {kept} of {n}',38,TEAL,400,cls='title')
    f.text(685,718,'Any count in that interval fits this structural census.',17)
    f.text(685,748,'There is no shared slice between the activity and lipid tables.',16,DIM)
    f.text(685,777,'The model’s six electrical tests cannot fill in these records.',16,DIM)
    return f.end('Gobbo et al.   ·   Edinburgh DataShare   ·   doi.org/10.7488/ds/8077   ·   Aβ-containing human brain homogenate applied to mouse slices.')


def memory():
    f=Plate(8,'Mechanism comparison','Two different states can carry the restart delay',
       'Both parameter sets pass the same twelve internal tests. Replacing just one state at restart can reverse the sign of the later deficit.')
    f.panel(50,192,'A','Change in gain after restart')
    f.panel(655,192,'B','Which reset reverses the deficit on day 1.5?')
    s=read('separate')
    f.legend(110,229,[('Selected',BLUE,130),('Scaffold variant',TEAL,191)])
    a=plot(f,115,258,466,158,[1.5,2.5,3.5,4.5,5.5],[-10,-5,0],
        'Days since restart','Change (points)',xlim=(1.34,5.66),ylim=(-10,1.2))
    for k,color in [('selected',BLUE),('variant',TEAL)]:
        curve(f,a,np.arange(1.5,6.),np.asarray(s[k]['control'])[:,2]*100,color,marker=True)
    f.legend(694,229,[('Selected',BLUE,135),('Scaffold variant',TEAL,186)])
    x0=1065
    for i,(k,name) in enumerate([(None,'No reset'),('tau','Tau only'),('scaffold','Scaffold only'),('receptors','Receptor block')]):
        y=271+i*51
        f.text(672,y+7,name,16)
        for j,(group,color) in enumerate([('selected',BLUE),('variant',TEAL)]):
            q=s[group]
            value=100*(q['control'] if k is None else q['one_reset'][k])[0][2]
            x1=x0+value*21
            f.rect(min(x0,x1),y-13+16*j,abs(x0-x1),12,color)
            f.text(x1+(-8 if value<0 else 8),y-2+16*j,f'{value:+.2f}',14,color,600,'end' if value<0 else 'start')
    f.line(x0,247,x0,448,DIM)
    f.text(x0,469,'0 points',14,DIM,400,'middle')
    f.line(50,491,1230,491,GRID)
    f.panel(50,533,'C','Strict recovery after immune brake → PV support')
    f.panel(655,533,'D','A change of timing can break a reading rule')
    f.legend(111,567,[('Selected',BLUE,130),('Scaffold variant',TEAL,170),('5% tolerance',RED,100)])
    a=plot(f,115,594,475,170,[10,14,18,22,26,30,34,38,42],[0,5,10,15,20,25],
          'Days after the last action','Largest error (%)',ylim=(0,27))
    f.line(a[0](10),a[1](5),a[0](42),a[1](5),RED,1.6,'4 4')
    for k,color in [('memory',BLUE),('structural_fine',TEAL)]:
        q=read(k)['recovery'];v=q['daily'][10:]
        curve(f,a,[r['days'] for r in v],[100*r['error'] for r in v],color)
        f.dot(a[0](q['cutoffs']['0.05']['first_pass']['days']),a[1](5),5,color,PAPER)
    d=read('challenge_rule')
    grid=np.array([[v['balanced'] for v in group] for group in d['altered']])
    scales(f,784,569,170,'50','100','#f8e5ce',TEAL,'Balanced accuracy (%)')
    dx,dy=heat(f,736,593,455,171,grid,[(j,num(v)) for j,v in enumerate(d['hours'])],
           [(j,num(v)) for j,v in enumerate(d['levels'])],
           lambda t:shade('#f8e5ce',TEAL,(t-.5)*2),'Pulse duration (h)','Aβ (nM)')
    for j,k in np.ndindex(*grid.shape):
        f.text(736+dx*(k+.5),593+dy*(len(d['levels'])-j-.5)+5,f'{100*grid[j,k]:.1f}',14,
             PAPER if grid[j,k]>.84 else INK,600,'middle')
    return f.end('Panel D applies the fixed bound-tau rule to simulated exclusive classes only. The original classification pulse was 50 nM for 24 hours.')

def discrimination():
    f=Plate(9,'Identification','A different input exposes a hidden difference',
        'Two synthetic models have the same tau kinetics. Only one reverses the restart deficit after the scaffold is reset.')
    d=read('matched_readings')
    q=d['cases']['same_rates']
    r=read('redesign')
    e=read('two_readings')
    f.panel(50,193,'A','How close are the original observations?')
    a=np.abs(np.array(q['tau']['signals'])-np.array(q['scaffold']['signals'])).T
    scales(f,181,231,123,'0','0.01','#f1f5f7',BLUE,'Absolute gap')
    labels=['Bound tau','Scaffold','AMPA','Gain','Outer PS','Tag','Tau − PSD']
    dx,dy=heat(f,155,251,440,174,a,list(enumerate(d['wash_h'])),list(enumerate(labels)),
        lambda v:shade('#f1f5f7',BLUE,v/.01),'Hours after washout','')
    for j in range(len(labels)):
        f.rect(156,251+j*dy,dx-1,dy-1,'none','#a2b8c5')
    f.panel(654,193,'B','Scaffold remaining under different inputs')
    f.legend(682,231,[('Tau case',TEAL,146),('Scaffold case',VIOLET,158)])
    pre=r['challenge']['same_rates']
    for i,(tag,label) in enumerate([('pulse','Original 24 h'),('short','Lower, 24 h'),
          ('equal_occupancy','Same occupancy integral'),('equal_nominal','Same nM × h'),('psd','Lower, 168 h')]):
        y=267+i*34
        f.text(659,y+5,label,15,INK)
        left,right=[pre[k][tag]['refined']['psd'] for k in ('tau','scaffold')]
        xx=lambda v:867+318*v
        f.line(867,y,1185,y,GRID,1)
        f.line(xx(left),y,xx(right),y,DIM,2)
        f.dot(xx(right),y,6,VIOLET);f.dot(xx(left),y,4,TEAL,PAPER)
        f.text(xx(right)-10,y+5,f'{100*right:.1f}',13,VIOLET,600,'end')
        f.text(xx(left)+10,y+5,f'{100*left:.1f}',13,TEAL,600)
    for i in [0,.5,1.]:f.text(xx(i),449,num(100*i),13,DIM,400,'middle')
    f.text(1026,471,'Percent of concurrent control',15,DIM,400,'middle')
    f.line(50,494,1230,494,GRID)
    f.panel(50,532,'C','Where the three example pairs separate')
    g=r['design'];w=g['winners']['psd']
    data=np.array(w['valid_signed_gaps'])
    scales(f,151,563,130,'0','0.4','#f2f6f7',TEAL,'Scaffold gap across cases')
    dx,dy=heat(f,123,585,455,185,data,
         [(i,t) for i,t in enumerate(g['hours']) if i not in (2,4,6,9)],
         [(i,t) for i,t in enumerate(g['levels']) if i in (0,2,4,6,9,12,14,16,18)],
         lambda v:shade('#f2f6f7',TEAL,max(0.,v/.4)),'Duration (h)','Aβ (nM)')
    for j,k in np.ndindex(*data.shape):
        x=123+k*dx;y=585+(len(data)-1-j)*dy
        if not g['survive'][j][k]:f.rect(x,y,dx+.1,dy+.1,'#667889')
        if (g['levels'][j],g['hours'][k])==(w['level'],w['h']):
            f.dot(x+dx/2,y+dy/2,4,GOLD,PAPER)
    f.panel(654,532,'D','How well do the tests generalize?')
    f.text(660,565,'Balanced accuracy on previously unseen simulated cases',15,DIM)
    items=[('Original tau rule',e['controls']['locked']['balanced'],BLUE),
        ('Tau after one week',e['plans']['2_single']['holdout']['balanced'],BLUE),
        ('Scaffold, new input',r['scores']['psd']['with_losses'],TEAL),
        ('Gain, new input',r['scores']['viability']['with_losses'],TEAL),
        ('Two readings, three classes',e['plans']['3_pair']['holdout']['balanced'],VIOLET)]
    for i,(title,number,color) in enumerate(items):
        y=599+42*i
        f.text(659,y+6,title,15)
        f.rect(870,y-8,292,16,PALE,r=2)
        f.rect(870,y-8,292*number,16,color,r=2)
        f.text(1224,y+5,f'{100*number:.1f}%',15,color,600,'end')
    f.text(659,816,'Only the last row includes the mixed cases.',15,DIM)
    return f.end('C · Gray marks removal. Gold marks the best grid point. White includes overlapping ranges. Neither axis is uniformly spaced.')

def spiking():
    d=read('spiking');pr=d['protocol'];grid=d['grid'];summary=d['metrics']
    f=Plate(10,'Electrical challenge','Extra spikes depend on the inhibitory input',
        'Both cells receive the same test currents before and after the modeled exposure. Each excitatory input includes one transmitter packet.')
    f.panel(50,193,'A','Change in excitatory spike count')
    f.panel(650,193,'B','Spike times at the marked input')
    a=np.array([v['e'][1]-v['e'][0] for v in grid]).reshape(len(pr['e']),len(pr['pv'])).T
    scales(f,132,230,146,num(a.min()),num(a.max()),'#eef3f8',TEAL,'Exposed minus control')
    axes=lambda steps,n:[(i,x) for i,x in enumerate(steps) if not i%n]
    dx,dy=heat(f,116,249,462,172,a,axes(pr['e'],2),axes(pr['pv'],4),
           lambda v:shade('#eef3f8',TEAL,v/max(1.,a.max())),
           'Excitatory current (pA/pF)','PV current (pA/pF)')
    e,pv=pr['focus']
    cx=116+(pr['e'].index(e)+.5)*dx;cy=249+(len(a)-.5-pr['pv'].index(pv))*dy
    f.dot(cx,cy,5,GOLD,PAPER)
    f.text(659,231,'E input '+num(e)+' pA/pF    ·    PV input '+num(pv)+' pA/pF',16,DIM)
    x0=801;x1=1190
    tx=lambda v:x0+(x1-x0)*v/pr['horizon_ms']
    f.rect(tx(pr['command_ms'][0]),251,tx(pr['command_ms'][1])-tx(pr['command_ms'][0]),164,PALE)
    for i,(tag,line,field) in enumerate([('E · control','healthy','exc'),('E · exposed','exposed','exc'),
              ('PV · control','healthy','pv'),('PV · exposed','exposed','pv')]):
        q=d['focal'][line][field]
        y=271+i*41
        col=TEAL if line=='healthy' else RED
        f.text(658,y+5,tag,16,col,600)
        f.line(x0,y,x1,y,GRID)
        for t in q:f.line(tx(t),y-11,tx(t),y+11,col,3)
        f.text(1224,y+5,len(q),16,col,700,'end')
    for t in range(0,101,20):
        f.text(tx(t),442,t,14,DIM,400,'middle')
    f.text((x0+x1)/2,469,'Time (ms) · one stroke per spike',15,DIM,500,'middle')
    f.line(50,490,1230,490,GRID)
    f.panel(50,531,'C','When does the excess disappear?')
    f.text(54,568,f'Of {summary["dual"]} drive pairs with at least two extra spikes and a ≥50% rise',15,DIM)
    for i,(k,label) in enumerate([('PV_both','Both PV factors restored'),('PV_sodium','PV sodium restored'),
               ('tau_zero','No tau at initialization'),('PV_inhibition','Only GABA restored'),('no_extra','No extrasynaptic input')]):
        y=612+i*44
        v=summary['removed_by'][k]
        f.text(54,y+4,label,15,INK)
        f.rect(266,y-9,275,16,PALE,r=2)
        f.rect(266,y-9,275*v/summary['dual'],16,TEAL,r=2)
        f.text(591,y+4,str(v),16,TEAL,650,'end')
    f.panel(650,531,'D','How much depends on the chosen current?')
    s=d['sensitivity']
    f.text(654,568,f'{s["eligible"]} models with simultaneous parameter variation of up to 25%',15,DIM)
    rows=[('Excess spikes alone','reversal','jittered_dual'),('With weak transmission','weak_and_more','jittered_and_weak')]
    f.legend(664,610,[('Marked currents',BLUE,183),('Currents also varied by up to 25%',VIOLET,280)])
    for i,(name,first,second) in enumerate(rows):
        y=653+i*91
        f.text(660,y,name,16,INK,600)
        for j,(k,col) in enumerate([(first,BLUE),(second,VIOLET)]):
            v=100*s[k]/s['eligible'];h=y+12+j*23
            f.rect(660,h,454,16,PALE,r=2)
            f.rect(660,h,454*v/100,16,col,r=2)
            f.text(1130,h+13,f'{v:.1f}%',15,col,600)
    return f.end('Post hoc perturbation of a conductance model. Extra evoked spikes do not establish spontaneous bursts or a unique molecular cause.')

def activity():
    f=Plate(11,'Public data   •   calcium and survival','How often does activity return to its old rate by chance?',
        'Panel A includes both experimental arms. The other panels use Aβ-containing material. Lipid records cover different slices.')
    d=read('public_activity')
    arm=d['amyloid'];q=arm['either'];row=q['consistent'];full=q['cohort']
    f.panel(50,193,'A','Do the labels agree across files?')
    f.text(51,228,'Follow-up records across both conditions',16,DIM)
    width=520;x=51
    counts=[d['strict'],d['retained']-d['strict'],d['lost'],d['unknown']+d['unmatched']]
    cats=['Survived, dates agree','Survived, dates differ','Listed as lost','Unknown or unlinked']
    for n,c in zip(counts,[TEAL,BLUE,RED,GOLD]):
        w=width*n/d['late']
        f.rect(x,249,w,44,c,PAPER)
        x+=w
    for i,(v,c,k) in enumerate(zip(counts,[TEAL,BLUE,RED,GOLD],cats)):
        xx=52+264*(i%2);y=329+39*(i//2)
        f.dot(xx+5,y-5,5,c)
        f.text(xx+20,y,k,15,INK)
        f.text(xx+244,y,v,17,c,650,'end')
    f.text(50,416,'Matching label, animal, slice and early rates cannot',16,DIM)
    f.text(50,440,'resolve disagreements about which spine survived.',16,DIM)
    f.panel(661,193,'B','How often does chance produce as many?')
    z=arm['permutation']
    ps=np.array([100*int(t)/int(z['denominator']) for t in z['weights']])
    X,Y=plot(f,736,242,453,163,[0,3,6,9,12,15],[0,5,10,15,20,25],
              'Number within 20% of baseline','Permutations (%)',xlim=(-.6,15.6))
    for j,p in enumerate(ps[:z['possible'][1]+1]):
        if p>0:f.rect(X(j)-9,Y(p),18,Y(0)-Y(p),TEAL if j>=row['hits'] else '#bcced9')
    f.line(X(row['hits'])-13,226,X(row['hits'])-13,Y(0),TEAL,1.3,'4 4')
    f.text(X(row['hits'])+3,228,f'{row["hits"]} observed  ·  {z["at_least"]:.1%} at least this many',15,TEAL,600)
    f.line(50,482,1230,482,GRID)
    f.panel(50,526,'C','How much rests on the pairing?')
    f.text(50,561,f'{full["survived"]} listed survivors doubled or halved their early rate.',16,DIM)
    f.text(50,585,f'{row["eligible"]} can be followed by label and date. The rest are uncertain.',16,DIM)
    left=249;w=296;point=lambda c:left+w*c/full['survived']
    band=[('Keep strict pairings',full['fixed_lower'],full['fixed_upper'],BLUE),
          ('Keep slice only',q['free_slice']['lower'],q['free_slice']['upper'],TEAL),
          ('Keep slice + proximity',q['free_near']['lower'],q['free_near']['upper'],VIOLET)]
    for i,(name,lo,hi,col) in enumerate(band):
        y=638+51*i
        f.text(50,y+5,name,16,INK)
        f.line(left,y,left+w,y,GRID,3)
        f.line(point(lo),y,point(hi),y,col,7)
        for v in [lo,hi]:f.dot(point(v),y,5,col)
        f.text(618,y+5,f'{lo}–{hi}',16,col,600,'end')
    for j in [0,30,60,full['survived']]:f.text(point(j),776,j,14,DIM,400,'middle')
    f.text(50,817,'Bounds allow arbitrary outcomes for unpaired survivors.',15,DIM)
    f.panel(661,526,'D','Proximity and survival under uptake block')
    f.text(662,562,'Each point is a mouse. The thick tick is the mean.',16,DIM)
    dr=d['transporter']['amyloid']
    xpos=lambda v:757+392*(v+.45)/1.0
    for j in [-40,-20,0,20,40]:
        f.line(xpos(j/100),594,xpos(j/100),743,GRID if j else DIM,1.2)
        f.text(xpos(j/100),764,j,14,DIM,400,'middle')
    for i,(name,tag,c) in enumerate([('No block','no_block',BLUE),('Block','block',RED)]):
        y=626+76*i
        f.text(660,y+4,name,15,INK)
        g=dr[tag]
        for j,v in enumerate(sorted(g['values'])):f.dot(xpos(v),y+9*(j%3-1),5.5,c,PAPER)
        f.line(xpos(g['mean']),y-22,xpos(g['mean']),y+22,INK,4)
        f.text(1224,y+6,f'{g["percentage_points"]:+.1f}',16,c,650,'end')
    f.text(972,789,'Near minus far survival (percentage points)',15,DIM,500,'middle')
    f.text(662,817,f'Only {dr["same_mouse_difference"]["n"]} mice had both conditions in this arm.',15,DIM)
    return f.end('Event frequency is a proxy. The association under transporter blockade cannot establish a causal rescue or confirm individual spine identity.')

def same_binding():
    d=read('crossing');x=d['selected'];f=Plate(12,'Mechanism test   •   a return to the same input',
       'One binding level, two electrical responses',
       'Model prediction for one retained contact. Receptor occupancy is continuous across the late challenge.')
    f.panel(50,193,'A','The later challenge crosses the old input')
    f.legend(58,228,[('Later pulse',TEAL,142),('Earlier reading',RED,177),('Exact crossing',VIOLET,158)])
    data=np.array(x['pulse'])
    X,Y=plot(f,118,259,440,187,[0,.5,1,1.5,2,2.5,3],[0,2,4,6,8,10],
             'Time in the second challenge (min)','Occupied sites (%)')
    bound=x['early'][0]*100
    f.line(X(0),Y(bound),X(3),Y(bound),RED,2,'5 5')
    curve(f,(X,Y),data[:,0],100*data[:,1],TEAL,3.8)
    f.line(X(x['crossing_min']),Y(0),X(x['crossing_min']),Y(bound),VIOLET,1.8,'3 4')
    f.dot(X(x['crossing_min']),Y(bound),6,VIOLET,PAPER)
    f.text(X(x['crossing_min'])+12,Y(bound)+31,f'{x["crossing_min"]:.3f} min',16,VIOLET,650)
    f.panel(655,193,'B','The full response stays above its old value')
    f.legend(663,228,[('Later gain',TEAL,139),('Earlier gain',RED,149),('Lower bound',GOLD,154)])
    X,Y=plot(f,731,259,450,187,[0,2,4,6,8,10],[70,80,90,100],
           'Occupied sites (%)','Normalized gain (%)',ylim=(70,102))
    ylow=x['bound']['lower_gain']*100
    f.rect(X(data[0,1]*100),Y(ylow),X(data[-1,1]*100)-X(data[0,1]*100),Y(70)-Y(ylow),'#fff4e2')
    f.line(X(0),Y(ylow),X(10),Y(ylow),GOLD,2,'4 4')
    curve(f,(X,Y),data[:,1]*100,data[:,2]*100,TEAL,3.6)
    a=100*x['early'][1];b=100*x['matched'][1]
    f.line(X(bound),Y(a),X(bound),Y(b),VIOLET,2.4,'4 4')
    f.dot(X(bound),Y(a),6,RED,PAPER);f.dot(X(bound),Y(b),6,TEAL,PAPER)
    f.text(X(bound)+15,Y(b)+25,f'+{b-a:.2f} points',16,VIOLET,650)
    f.text(X(bound)-13,Y(a)+5,f'{a:.1f}%',15,RED,600,'end')
    f.text(X(.25),Y(ylow)-8,f'Bound {ylow:.1f}%',15,GOLD,650)
    f.line(50,523,1230,523,GRID)
    f.panel(50,567,'C','An independent electrical reading')
    f.legend(55,601,[('First reading',RED,155),('Same binding later',TEAL,200)])
    y=x['electrical']['Radau_carry']['relative']
    for i,(name,lo,hi) in enumerate([('AMPA charge',y[1][0],y[-1][0]),('Dendritic EPSP',y[1][1],y[-1][1])]):
        pos=648+i*84
        f.text(53,pos+11,name,16,INK)
        for j,(value,col) in enumerate([(lo,RED),(hi,TEAL)]):
            f.rect(198,pos-15+j*21,299,14,PALE)
            f.rect(198,pos-15+j*21,299*value,14,col)
            f.text(511,pos-3+j*21,f'{value:.2%}',15,col,600)
    f.text(50,806,'Responses to a single quantum relative to the healthy value.',15,DIM)
    f.panel(655,567,'D','What survives the broader parameter search?')
    s=d['stress']
    boxes=[('Original contact still present',s['available']['count'],DIM),
           ('More gain at matched binding',s['matched']['count'],TEAL),
           ('Endpoint bracket at ±1 point',s['endpoints']['count'],BLUE),
           ('Whole interval clears the bound',s['tube']['count'],VIOLET)]
    for i,(label,n,c) in enumerate(boxes):
        y=615+43*i
        f.text(656,y,label,15,INK)
        f.rect(909,y-12,239,14,PALE)
        f.rect(909,y-12,239*n/d['protocol']['draws'],14,c)
        f.text(1224,y,f'{n}/{d["protocol"]["draws"]}',15,c,600,'end')
    f.text(655,806,'Contacts lost before the test cannot contribute a positive result.',15,DIM)
    return f.end('One acute input and nonincreasing capacity cannot explain this matched gain. Other unmeasured inputs could still produce a difference.')

def history_limits():
    f=Plate(13,'Mechanism test   •   what restart changes','A delayed recovery can still be a benefit',
        'The effect of restarting clearance compares two branches from the same paused contact. The earlier reference answers a different question.')
    d=read('residual_bounds');s=d['selected']['5'];q=read('history_limit')['selected']
    f.panel(50,193,'A','The same restart, two comparisons')
    f.legend(58,228,[('Versus early pause',RED,213),('Versus continued pause',TEAL,245)])
    X,Y=plot(f,119,255,449,185,[1.5,2.5,3.5,4.5,5.5],[-5,0,5,10,15,20],
          'Days after restart','Gain change (points)',xlim=(1.35,5.65),ylim=(-6,21))
    f.line(X(1.35),Y(0),X(5.65),Y(0),DIM)
    for name,c in [('early_pp',RED),('continued_pp',TEAL)]:
        curve(f,(X,Y),d['protocol']['days'][1:6],s['contrast']['gain'][name][1:6],c,3,marker=True)
    f.panel(650,193,'B','How much error can conceal recovery?')
    f.legend(657,228,[('Gain only',BLUE,137),('Gain + direct factor',VIOLET,209)])
    X,Y=plot(f,727,255,447,185,[5,6,7],[0,2,4,6,8],
          'Nominal load (nM)','Error per reading (points)',xlim=(4.5,7.5),ylim=(-.4,9))
    f.line(X(4.5),Y(1),X(7.5),Y(1),DIM,1.3,'4 4')
    for j,key in enumerate(['5','6','7']):
        for k,(metric,c) in enumerate([('declining',BLUE),('paired_declining',VIOLET)]):
            v=d['selected'][key]['windows']['all'][metric]['points']
            x=X(5+j)-22+44*k
            f.rect(x-18,Y(v),36,max(.9,Y(0)-Y(v)),c)
            f.text(x,Y(v)-(20 if .25<v<1.6 else 7),f'{v:.2f}',14,c,600,'middle')
    f.line(50,508,1230,508,GRID)
    f.panel(50,551,'C','What if external inputs stay fixed?')
    f.legend(58,586,[('Direct response',VIOLET,189),('Gain',TEAL,118),('Memory bound',RED,135)])
    X,Y=plot(f,119,619,449,151,[0,14,28,42,56],[75,80,85,90,95,100],
          'Days after fixing the bath','% of healthy value',ylim=(73,101))
    data=np.array(q['trace'])
    for j,c in [(2,VIOLET),(1,TEAL)]:curve(f,(X,Y),data[:,0],100*data[:,j],c,3)
    v=q['main']['finite']
    f.line(X(v['days'][0]),Y(73),X(v['days'][0]),Y(100*v['values'][0]),RED,1.5,'3 4')
    f.dot(X(v['days'][0]),Y(100*v['values'][0]),5,RED,PAPER)
    f.text(X(v['days'][0])+11,Y(89),f'Beyond {v["days"][0]:.2f} d at ±1 point',15,RED,600)
    f.panel(650,551,'D','Which samples reveal the delay?')
    f.text(650,585,'Gain alone, ±1 point. Residual direct factors may vary freely',15,DIM)
    f.text(650,607,'from 0.72 to 1. Counts include only retained contacts.',15,DIM)
    f.legend(661,649,[('With pre-restart reading',BLUE,230),('Without',GOLD,110)])
    for i,k in enumerate(['5','6','7']):
        a=d['screen'][k]['measures']
        y=691+i*49
        f.text(662,y+5,k+' nM',16,INK,600)
        for j,(metric,c) in enumerate([('radius',BLUE),('without_trough',GOLD)]):
            n,t=a[metric]['above_error'],a[metric]['n']
            f.rect(733,y-13+j*16,350,10,PALE)
            f.rect(733,y-13+j*16,max(1.3,350*n/t),10,c)
            f.text(1107,y-3+j*16,f'{n} / {t}',14,c,600)
    return f.end('B and D use the restart schedule. C uses a separate constant bath. The memory bound depends on the input definition and the measurement error.')

def rate_limits():
    f=Plate(14,'Biophysical audit   •   ATP and uptake','The energy threshold depends on the time scale',
        'The reduced equation balances average supply and cost. The electrical replay delivers spikes and glutamate packets individually.')
    p=read('periodic');b=read('energy_limits');a=read('coherence')
    f.panel(50,193,'A','Spine ATP with a 19 nm neck radius')
    f.legend(58,227,[('Steady approximation',BLUE,215),('Resolved pulses',TEAL,160)])
    X,Y=plot(f,117,257,446,177,[0,200],[0,.5,1,1.5,2],'Nominal load (nM)','Spine ATP (mM)',xlim=(-125,325),ylim=(0,2.1))
    for k in [0,200]:
        key='19_'+str(k)
        for i,(v,c) in enumerate([(p['slow'][key]['ATP_mM'],BLUE),(p['standard']['cases'][key]['late']['ATP_mM'],TEAL)]):
            x=X(k)-34+i*68
            f.rect(x-27,Y(v),54,Y(0)-Y(v),c)
            f.text(x,Y(v)-9,f'{v:.3f}',15,c,600,'middle')
    f.panel(650,193,'B','Where the ATP difference comes from')
    f.legend(666,227,[('No Aβ',BLUE,113),('200 nM',TEAL,112)])
    v=b['flux']['95'];origin=1012;scale=490
    f.line(origin,244,origin,438,GRID,1.2)
    for i,(k,title) in enumerate([('production','Production'),('avoided_usage','Lower use'),('storage','Storage'),('change','Total')]):
        y=270+i*49
        f.text(652,y+3,title,15,INK,600)
        for j,(key,c) in enumerate([('0',BLUE),('200',TEAL)]):
            z=v[key][k]
            f.rect(origin+min(0,z*scale),y-13+j*16,max(1.,abs(z*scale)),11,c)
            f.text(1169,y-3+j*16,f'{z:+.3f}',14,c,600)
    f.text(946,470,'Resolved minus steady ATP (mM)',16,DIM,500,'middle')
    f.line(50,508,1230,508,GRID)
    f.panel(50,551,'C','The narrow-neck pump test')
    f.legend(58,586,[('Steady',BLUE,124),('Pulses',TEAL,122),('Maximum allowed',RED,175)])
    X,Y=plot(f,120,615,445,158,[55,65,75,85,95],[.5,.6,.7,.8,.9],
             'Effective ATP mobility (µm²/s)','Exposed / control',xlim=(50,98),ylim=(.46,.92))
    f.line(X(50),Y(.75),X(98),Y(.75),RED,1.6,'4 4')
    rows=read('energy_bridge')['grid']
    for k,c in [('reduced_pump',BLUE),('pump',TEAL)]:
        for r in rows:f.dot(X(r['diff']),Y(r[k]),3.4,c)
    f.panel(650,551,'D','Nine firing and release combinations')
    f.text(650,588,'All four energy criteria must pass in the same replay.',15,DIM)
    keys=sorted(map(int,b['by_diff']))
    for i,key in enumerate(keys):
        x=666+i*56
        score=b['by_diff'][str(key)]['passed']
        f.rect(x,622,44,124,PALE,r=2)
        f.rect(x,746-124*score/9,44,124*score/9,TEAL if score==9 else BLUE,r=2)
        f.text(x+22,738-124*score/9,score,15,INK,600,'middle')
        f.text(x+22,768,key,15,DIM,400,'middle')
    f.text(932,794,'Effective ATP mobility (µm²/s)',16,DIM,500,'middle')
    f.text(652,824,f'{a["chosen"]} µm²/s also passed {b["verified"]} longer repeats with a shifted release time.',15,TEAL,600)
    return f.end('Exploratory search over one parameter. Passing a threshold does not make the two ATP predictions equal or establish a measured mobility.')

def pulse_spacing():
    d=read('pulse_order');x=d['variants']['reference'];v=x['main'];p=d['protocol']
    f=Plate(15,'Mechanism test','Packing the same exposure into one block',
        'One contact receives two challenges. With less time for unbinding, can the same input produce a larger response?')
    f.panel(50,192,'A','Equal time exposed, different gaps')
    pat=v['protocol'];n=pat['pulses']
    f.text(54,228,f'{n} pulses, each {pat["on_s"]:.0f} seconds    ·    gaps of {pat["gap_s"]:.0f} seconds',16,DIM)
    x0=56;right=590;scale=(right-x0)/(p['first_min']*60)
    for i,c in enumerate([RED,TEAL]):
        y=252+116*i
        f.rect(x0,y,right-x0,27,PALE)
        if i:f.rect(right-p['on_min']*60*scale,y,p['on_min']*60*scale,27,c)
        else:
            for j in range(n):
                xx=x0+j*(pat['gap_s']+pat['on_s'])*scale
                f.rect(xx,y,pat['on_s']*scale,27,c)
        f.text(x0,y+53,('First    ·    spaced' if not i else 'Later    ·    continuous'),17,c,600)
        f.text(right,y+53,f'{p["on_min"]:.0f} min on',16,DIM,500,'end')
    f.text(56,457,f'{p["delay_h"]:.0f} h from the end of the first train to the start of the second.',16,DIM)
    f.text(56,482,f'Read each after a {p["read_min"]:.0f} min wash. The two rows align at wash onset.',15,DIM)
    f.panel(656,192,'B','The second exposure leaves more sites occupied')
    f.legend(661,228,[('Spaced',RED,132),('Continuous',TEAL,180)])
    i=p['early_index']
    values=[[100*v[k][i][j] for k in ('first','second')] for j in (1,2,0)]
    values.append([100*r[0] for r in v['electrical']['Radau_carry']['relative'][1:]])
    for j,(label,row) in enumerate(zip(['Bound sites','AMPA at site','Gain','AMPA charge'],values)):
        y=269+j*55
        f.text(660,y+4,label,16,INK,600)
        f.line(800,y,1160,y,GRID,1)
        for z,col,k in zip(row,[RED,TEAL],[-1,1]):
            f.rect(800,y+k*7-4,z*4.4,8,col,r=2)
            f.text(808+z*4.4,y+k*8+5,f'{z:.1f}%',14,col,600)
    f.text(660,482,'Sites use total capacity. Other measures use the healthy baseline.',15,DIM)
    f.panel(50,543,'C','Gain depends on the timing of the reading')
    t=plot(f,119,603,458,161,[0,5,10,15,20,25,30],[-2,0,2,4,6,8,10],
           'Time since each exposure ended (min)','Gain change (points)')
    f.legend(78,575,[('Original',TEAL,129),('Slower release',BLUE,183),('Very slow',RED,122)])
    for key,c in [('reference',TEAL),('optical',BLUE),('slow',RED)]:
        a=d['variants'][key]['read_window']
        y=[z['points'] for z in a if z['minutes']<=30]
        curve(f,t,[z['minutes'] for z in a if z['minutes']<=30],y,c,2.4,marker=True)
    f.panel(656,543,'D','What survives the controls?')
    f.text(660,575,'Later minus first, in percentage points of healthy gain',16,DIM)
    z=[('Spaced, then continuous',v['points']),('Repeat the spaced train',x['repeat']['points']),
       ('Reverse the order',x['reverse']['points']),('Put earlier receptors back',v['exchange']['points'])]
    zero=1056
    f.line(zero,593,zero,783,DIM)
    for j,(label,val) in enumerate(z):
        y=612+j*48
        c=TEAL if val>0 else RED
        f.text(660,y+5,label,16,INK,500)
        f.rect(zero+min(0,val*12),y-7,abs(val*12),14,c,r=3)
        f.text(1224,y+5,f'{val:+.2f}',16,c,600,'end')
    f.text(660,823,'The last comparison exchanges the full AMPA distribution in the later state.',15,DIM)
    return f.end('Tier 2. A positive result requires ordered binding burdens, the same contact and stable measurements. A negative result leaves the explanation open.')

def optical():
    v=read('optical_bridge');r=read('binding_evidence')
    f=Plate(16,'External constraint','One washout reading leaves opposite predictions possible',
        'Three binding models share an idealized association curve and one published fluorescence ratio. Their later signals diverge.')
    spec=v['identical_rise']
    panels=['single','within','outside']
    colors=[TEAL,BLUE,RED]
    labels=['One pool','Two in range','Very tight sites']
    f.panel(50,193,'A','The same normalized rise')
    f.panel(658,193,'B','The same signal after a short wash')
    f.legend(664,226,[(s,c,172) for s,c in zip(labels,colors)])
    f.text(54,225,'The three curves overlap exactly in this idealization.',16,DIM)
    left=plot(f,118,255,454,178,[0,3,6,9,12,15],[0,25,50,75,100],
        'Time in the bath (min)','Fraction of plateau (%)')
    right=plot(f,734,255,467,178,[0,60,120,180,240,300,360],[0,25,50,75,100],
        'Time since wash began (min)','Fluorescence left (%)')
    times=np.linspace(0,15,101);wash=np.arange(361)
    loc=v['design']['winner_min']
    f.line(right[0](loc),right[1](0),right[0](loc),right[1](100),DIM,1.3,'4 4')
    for j,key in enumerate(panels):
        model=spec[key]
        off=np.array(model['off_h']);kd=np.array(model['kd_nM']);q=np.array(model['site'])
        c=v['source']['concentration_nM']
        optical=q*c/(c+kd);optical/=optical.sum()
        rise=(1+c/kd)*off
        curve(f,left,times,100*(1-optical@np.exp(-rise[:,None]*times/60)),colors[j],7-j*2)
        curve(f,right,wash,100*(optical@np.exp(-off[:,None]*wash/60)),colors[j],3.)
        f.dot(right[0](loc),right[1](v['design']['values'][j]*100),5,colors[j],PAPER)
    f.dot(left[0](v['source']['tau_min']),left[1](100*v['protocol']['target']),5,INK,PAPER)
    f.dot(right[0](r['published']['time_min']),right[1](r['raw']['retained']*100),6,INK,PAPER)
    f.text(left[0](v['source']['tau_min'])+18,left[1](100*v['protocol']['target'])+10,
           f'Fitted time scale   {v["source"]["tau_min"]:.2f} min',15,INK,600)
    f.text(right[0](loc)+12,276,f'{loc} min',15,DIM,600)
    f.panel(50,549,'C','An additional reading would separate these fits')
    f.text(54,584,f'Predicted signal at {loc} min, relative to the start of the wash',16,DIM)
    for j,key in enumerate(panels):
        value=v['design']['values'][j]
        y=626+j*57
        f.text(54,y+5,labels[j],16,colors[j],600)
        f.rect(200,y-11,330,22,PALE,r=4)
        f.rect(200,y-11,330*value,22,colors[j],r=4)
        f.text(598,y+6,f'{value:.1%}',17,INK,600,'end')
    f.text(54,808,f'Smallest gap among these fits   {100*v["design"]["min_gap"]:.2f} percentage points',16,DIM)
    f.panel(658,549,'D','Predicted change after removing pulse gaps')
    f.text(663,584,'Gain after continuous exposure minus gain after spacing',16,DIM)
    zero=912
    f.line(zero,600,zero,765,DIM,1.5)
    for j,key in enumerate(panels):
        val=v['variants'][key]['main']['points']
        y=626+j*57
        f.rect(zero+min(0,val*12),y-11,abs(val*12),22,colors[j],r=4)
        tx=zero+val*12+(12 if val>=0 else -12)
        f.text(tx,y+6,f'{val:+.2f} pp',17,colors[j],600,'start' if val>0 else 'end')
    f.text(663,808,'The last model allows stronger binding outside the initial search range.',15,DIM)
    return f.end('Actor-Engel et al., eNeuro, Fig. 1C and G. Association and washout groups may differ. The later readings and gain differences are predictions.')

def plates():
    for gen in [architecture,boundaries,circuit,restart,rescue,neptune,observations,memory,discrimination,spiking,activity,same_binding,history_limits,rate_limits,pulse_spacing,optical]:
        yield gen()

if __name__=='__main__':
    for name,payload in plates():
        publish(ROOT/'figures'/name,payload)
        print(name,len(payload.encode()))
    budget()
