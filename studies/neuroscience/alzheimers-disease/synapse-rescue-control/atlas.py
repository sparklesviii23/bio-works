"""[SYNTHETIC SINGLE-SYNAPSE ENVIRONMENT — OPTIMAL DESIGN]
Vector atlas. Every PNG is rendered from the corresponding individual PDF.
"""
from io import BytesIO
from pathlib import Path
import csv
import json
import os
import subprocess
import sys
import numpy as np

ROOT = Path(__file__).resolve().parent
OUT = ROOT / 'figures'
OUT.mkdir(exist_ok=True)
os.environ.setdefault('MPLCONFIGDIR', str(ROOT / '.mpl'))
import matplotlib
# Some local installations provide ReportLab in the desktop runtime.
if os.environ.get('ATLAS_PDF_PACKAGES'):
    sys.path.append(os.environ['ATLAS_PDF_PACKAGES'])
else:
    for folder in (Path.home()/'.cache').glob('*-runtimes/*-primary-runtime/dependencies/python/lib/python3.12/site-packages'):
        if (folder/'reportlab').is_dir() and (folder/'pypdf').is_dir():
            sys.path.append(str(folder))
from reportlab.pdfgen.canvas import Canvas
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib.colors import HexColor
from pypdf import PdfReader, PdfWriter

for key, name in [('regular','DejaVuSans'), ('bold','DejaVuSans-Bold'), ('serif','DejaVuSerif')]:
    fontfile = Path(matplotlib.get_data_path()) / 'fonts' / 'ttf' / f'{name}.ttf'
    pdfmetrics.registerFont(TTFont(key, str(fontfile)))

W, H = 900, 636
LABEL = '[SYNTHETIC SINGLE-SYNAPSE ENVIRONMENT — OPTIMAL DESIGN]'
INK, MUTED, GRID, LIGHT = '#102D40', '#486476', '#D6E1E5', '#EFF5F6'
GREEN, RED, LILAC, WHITE = '#006F60', '#BC3D32', '#694D9B', '#FFFFFF'
SEA, PINK, MINT = '#ACDECE', '#FDE6DC', '#EAF7F2'
SERIES = [GREEN, RED, LILAC]
STYLES = [(), (5, 2.4), (1.3, 2)]
STEMS = ['01_spines', '02_control', '03_power', '04_limits', '05_timing', '06_refinement']


def txt(c, x, y, s, size=10, color=INK, face='regular', align='left', limit=None, angle=0):
    width = pdfmetrics.stringWidth(s, face, size)
    if limit is not None:
        assert width <= limit, (width, limit, s)
    c.saveState()
    c.translate(x, y)
    c.rotate(angle)
    c.setFont(face, size)
    c.setFillColor(HexColor(color))
    method = {'left': c.drawString, 'center': c.drawCentredString, 'right': c.drawRightString}[align]
    method(0, 0, s)
    c.restoreState()


def path(c, points, stroke=GRID, width=.7, dash=(), fill=None):
    it = iter(points)
    p = c.beginPath()
    p.moveTo(*next(it))
    for point in it:
        p.lineTo(*point)
    c.saveState()
    if fill:
        p.close()
        c.setFillColor(HexColor(fill))
    if stroke:
        c.setStrokeColor(HexColor(stroke))
        c.setLineWidth(width)
        c.setDash(list(dash))
    c.drawPath(p, fill=bool(fill), stroke=bool(stroke))
    c.restoreState()


def rule(c, x, y, x1, y1, color=GRID, width=.7, dash=()):
    path(c, [(x, y), (x1, y1)], color, width, dash)


def rect(c, x, y, w, h, color):
    c.setFillColor(HexColor(color))
    c.rect(x, y, w, h, fill=1, stroke=0)


def dot(c, x, y, r=3, color=INK, stroke=WHITE, lw=1.1):
    c.saveState()
    c.setFillColor(HexColor(color))
    c.setStrokeColor(HexColor(stroke))
    c.setLineWidth(lw)
    c.circle(x, y, r, fill=1, stroke=1)
    c.restoreState()


def title(c, x, y, letter, s):
    txt(c, x, y, letter, 12, GREEN, 'bold')
    txt(c, x+21, y, s, 12, INK, 'bold')


def page(index, section, heading, summary):
    raw = BytesIO()
    c = Canvas(raw, pagesize=(W, H), invariant=1, pageCompression=1)
    c.setTitle(heading)
    c.setSubject(LABEL)
    c.setAuthor('Single-spine research atlas')
    c.setLineCap(1)
    c.setLineJoin(1)
    txt(c, 40, 603, LABEL, 9.3, GREEN, 'bold')
    txt(c, W-40, 603, f'{section.upper()}     /     {index:02}   OF   06', 9.3, MUTED, 'bold', 'right')
    rule(c, 40, 589, W-40, 589)
    txt(c, 39, 550, heading, 26, INK, 'serif', limit=W-74)
    txt(c, 40, 525, summary, 11.6, MUTED, limit=W-80)
    return c, raw


def footer(c, first, second):
    rect(c, 40, 28, W-80, 57, LIGHT)
    rect(c, 40, 28, 3, 57, GREEN)
    txt(c, 56, 61, first, 11, INK, 'bold', limit=W-114)
    txt(c, 56, 42, second, 10.1, MUTED, limit=W-114)


def finish(c, raw):
    c.showPage()
    c.save()
    return raw.getvalue()


def interval(a, calm):
    """Lower and upper boundaries before clipping to the cube."""
    gain = (.55-.65*a-.45*calm+.35*calm*calm)/.30
    ps = (1-((.10+.06*a+.025*calm)/8-.002)/(.032*(1-.65*a)))/.8
    return np.maximum(gain, ps), (.54*a+.21*calm-.24)/.57


def control():
    from model import window
    c, raw = page(2, 'Control limits', 'How far can sparing go before activity runs high?',
                  'Three conditions must hold together. Surface PS must clear, some spines must repair, and activity must stay below 0.60.')
    title(c, 40, 484, 'A', 'Feasible region in three dimensions')
    title(c, 476, 484, 'B', 'Cross section at 0.65 calming')
    txt(c, 40, 463, 'Each teal slice holds electrical calming fixed.', 10.2, MUTED)
    txt(c, 476, 463, 'The coral line marks the steady activity limit H* = 0.60.', 10.2, MUTED)
    rule(c, 452, 107, 452, 495)
    # Parallel projection. Back-to-front layers keep cross sections legible.
    def project(a, calm, s):
        return 175+248*a-103*calm, 149+50*a+76*calm+156*s

    for u in np.linspace(0, 1, 5):
        path(c, [project(0,u,0),project(1,u,0),project(1,u,1)])
        path(c, [project(u,0,0),project(u,1,0),project(u,1,1)])
        path(c, [project(0,1,u),project(1,1,u),project(1,0,u)])
    for i, calm in enumerate([1., .85, .65, .45, .25, 0.]):
        a0 = np.linspace(0, 1, 601)
        low, high = interval(a0, calm)
        ix = (low < high) & (high > 0) & (low < 1)
        a = a0[ix]
        cap = high[ix].clip(0, 1)
        base = low[ix].clip(0, 1)
        top = list(zip(*project(a, calm, cap)))
        bottom = list(zip(*project(a, calm, base)))
        color = ['#E1F4EE', '#C7E9DE', '#81D2B9', '#77BEAB', '#54A793', '#338676'][i]
        path(c, top + bottom[::-1], GREEN, 1.75 if i == 2 else .75, fill=color)
        path(c, top, RED, 2 if i == 2 else 1.2)
        x, y = top[-1]
        txt(c, x+6, y-3, f'{calm:g}', 8.6, INK if i==2 else MUTED, 'bold' if i==2 else 'regular')
    for corner in [(1,0,0), (0,1,0), (0,0,1)]:
        path(c, [project(0,0,0), project(*corner)], MUTED, .9)
    for u in [0, .5, 1]:
        x,y = project(u,0,0)
        txt(c, x, y-14, f'{u:g}', 9, MUTED, align='center')
        if u:
            x,y = project(0,0,u)
            txt(c, x-8, y-3, f'{u:g}', 9, MUTED, align='right')
            x,y = project(0,u,0)
            txt(c, x-7, y-5, f'{u:g}', 9, MUTED, align='right')
    txt(c, 309, 140, 'Amyloid clearance', 10, INK, 'bold', 'center', angle=11.4)
    txt(c, 108, 157, 'Calming', 10, INK, 'bold', 'center', angle=-36.4)
    txt(c, 149, 263, 'ANO3 sparing', 10, INK, 'bold', 'center', angle=90)
    txt(c, 40, 109, 'Each control ranges from 0 to 1. The labels at right give calming.', 9.3, MUTED)
    # Continuous cross section.
    x0, y0, w, h = 525, 191, 320, 237
    def xy(a, s):
        return x0+w*a, y0+h*s

    aa = np.linspace(0, 1, 1201)
    lo, hi = interval(aa, .65)
    a, s = np.meshgrid(np.linspace(.001,.999,67), np.linspace(.001,.999,67))
    test_lo, test_hi = interval(a, .65)
    assert np.array_equal((s>test_lo) & (s<test_hi), window(a,.65,s)['fraction']>0)
    rect(c, x0, y0, w, h, LIGHT)
    clipped = np.clip(hi, 0, 1)
    path(c, list(zip(*xy(aa, clipped))) + [xy(1,1),xy(0,1)], None, fill=PINK)
    ix = (lo < hi) & (hi > 0) & (lo < 1)
    path(c, list(zip(*xy(aa[ix],clipped[ix])))+list(zip(*xy(aa[ix],lo[ix].clip(0,1))))[::-1], None, fill=SEA)
    for u in np.arange(6)/5:
        line = '#C6D9DB' if u in [0,1] else WHITE
        path(c,[xy(u,0),xy(u,1)],line,.8)
        path(c,[xy(0,u),xy(1,u)],line,.8)
        txt(c,x0+u*w,y0-14,f'{u:g}',9.3,MUTED,align='center')
        txt(c,x0-9,y0+u*h-3,f'{u:g}',9.3,MUTED,align='right')
    valid = (hi>=0)&(hi<=1)
    path(c, zip(*xy(aa[valid],hi[valid])), RED, 1.9)
    valid = ix & (lo > 0)
    path(c, zip(*xy(aa[valid],lo[valid])), GREEN, 1.6)
    txt(c, x0+w/2, y0-34, 'Amyloid clearance', 10.1, INK, 'bold', 'center')
    txt(c, x0-35, y0+h/2, 'ANO3 sparing', 10.1, INK, 'bold', 'center', angle=90)
    txt(c, *xy(.09,.81), 'Excess activity', 11, RED, 'bold')
    txt(c, *xy(.83,.25), 'Rescue', 11, GREEN, 'bold')
    txt(c, *xy(.32,.058), 'No rescue', 9, MUTED, 'bold')
    pt = (.80, .65, .55)
    data = window(*pt)
    assert np.isclose(interval(*pt[:2])[1], 219/380)
    p = xy(pt[0], pt[2])
    path(c, [xy(.8,0), p], INK, .9, (3,3))
    path(c, [p, xy(.70,.63),xy(.56,.63)], INK, 1)
    txt(c, *xy(.56,.659), '0.80 / 0.55', 9.1, INK, 'bold')
    dot(c, *p, 4.7)
    txt(c, 476, 130, 'At this point', 10.4, INK, 'bold')
    txt(c, 555, 130, f"Activity is {data['H']:.3f}. The repair fraction is {data['fraction']:.1%}.", 10.4, MUTED)
    txt(c, 476, 109, 'On each colored line, a strict condition fails.', 9.6, MUTED)
    footer(c, 'At clearance 0.80 and calming 0.65, the exact range is 0 ≤ sparing < 219/380 (about 0.5763).',
           'This is a steady-state calculation under assumed rates. The cutoffs do not predict safe interventions in tissue.')
    return finish(c, raw)


def spines():
    trio = json.loads((ROOT/'results/trio.json').read_text())
    assert len(trio)==3 and all(ex['tag']==LABEL for ex in trio)
    def data(key):
        return np.array([[r[key] for r in ex['rows']] for ex in trio])

    t = data('t')[0]
    ca, e, h = data('calcium'), data('E'), data('H')
    ps, probe, ref = data('PS'), data('probe'), data('ref')
    j, j48 = np.where(t==24)[0][0], np.where(t==48)[0][0]
    assert np.all(ca[:,:j+1] == ca[0,:j+1])
    c, raw = page(1, 'Matched spines', 'Three identical snapshots hide three different fates',
                  'These examples share the same calcium trace through hour 24. All trajectories assume the original contact remains visible.')
    title(c, 40, 487, 'A', 'Uncalibrated calcium signal')
    txt(c, 860, 487, 'Amyloid starts at 0 h. Controls run from 8 to 32 h. Shading marks the control period.', 10, MUTED, align='right')
    for i, label in enumerate(['Healthy rescue', 'Hyperactive survivor', 'Silent structure']):
        x0, y0, w, height = 63+i*279, 375, 228, 64
        color = SERIES[i]
        rule(c, x0, 459, x0+18, 459, color, 2.4, STYLES[i])
        txt(c, x0+24, 455, label, 10.3, color, 'bold')
        def xy(time, value):
            return x0+(time+4)/76*w, y0+value*height/.8

        rect(c, xy(8,0)[0], y0, 24/76*w, height, LIGHT)
        for val in [0,.4,.8]:
            path(c,[xy(-4,val),xy(72,val)])
            txt(c, x0-6, xy(0,val)[1]-3, f'{val:g}', 8.6, MUTED,align='right')
        for val in [-4,0,8,24,32,48,72]:
            if val != 0:
                txt(c, xy(val,0)[0], y0-13, f'{val:g}', 8.7, MUTED, align='center')
        path(c,[xy(24,0),xy(24,.8)], MUTED,.9,(2,2))
        path(c,zip(*xy(t,ca[i])), color, 1.55)
        dot(c, *xy(24,ca[i,j]), 3.8, INK)
        txt(c, x0+w, 455, f'24 h   {ca[i,j]:.3f}', 9.5, INK, 'bold', 'right')
    rule(c, 40, 348, 860, 348)
    title(c, 40, 323, 'B', 'Evoked response vs spontaneous activity')
    title(c, 477, 323, 'C', 'Surface PS after washout')
    rule(c, 452, 107, 452, 328)
    txt(c, 40, 302, 'From hour 24 (open circle) to hour 72 (filled circles).', 10, MUTED)
    txt(c, 477, 302, 'The gray line shows the slow probe on the rescued spine.', 10, MUTED)
    x0, y0, w, height = 84, 146, 337, 134
    def phase(ev, sp):
        return x0+w*ev, y0+height*sp

    for u in np.arange(6)/5:
        path(c, [phase(0,u), phase(1,u)])
        path(c, [phase(u,0), phase(u,1)])
        txt(c, x0-8, y0+height*u-3, f'{u:g}', 9.2, MUTED, align='right')
        txt(c, x0+w*u, y0-14, f'{u:g}', 9.2, MUTED, align='center')
    txt(c, x0+w/2, 110, 'Evoked fidelity E', 10, INK, 'bold', 'center')
    txt(c, 51, y0+height/2, 'Spontaneous H', 10, INK, 'bold', 'center', angle=90)
    for i, label in enumerate(['Strong and quiet', 'Noisy', 'Silent']):
        path(c, zip(*phase(e[i,j:],h[i,j:])), SERIES[i], 2.3, STYLES[i])
        px, py = phase(e[i,-1], h[i,-1])
        dot(c, px, py, 4.5, SERIES[i])
        txt(c, px+[-6,46,6][i], py+[21,-9,21][i], label, 9.6, SERIES[i], 'bold', 'right' if i==0 else 'left')
    dot(c, *phase(e[0,j], h[0,j]), 3.5, WHITE, INK, 1.6)
    x0, w = 526, 313
    def flux(time, value):
        return x0+w*(time-32)/40, y0+height*value/.30

    for u in [0,.10,.20,.30]:
        path(c,[flux(32,u), flux(72,u)], MUTED if u==.10 else GRID, .8, (3,3) if u==.10 else ())
        txt(c, x0-7, flux(32,u)[1]-3, f'{u:.1f}', 9.2, MUTED, align='right')
    for u in [32,40,48,56,64,72]:
        txt(c, flux(u,0)[0], y0-14, str(u), 9.2, MUTED, align='center')
    txt(c, x0+w/2, 110, 'Hours after exposure began', 10, INK, 'bold', 'center')
    txt(c, 490, y0+height/2, 'PS fraction', 10, INK, 'bold', 'center', angle=90)
    ix = t>=32
    path(c, zip(*flux(t[ix],probe[0,ix])), MUTED,1.3)
    for i in [2,1,0]:
        path(c, zip(*flux(t[ix],ps[i,ix])), SERIES[i],2.2, STYLES[i])
        dot(c, *flux(72,ps[i,-1]), 3.8, SERIES[i])
    path(c, [flux(48,ps[0,j48]),flux(48,probe[0,j48])], MUTED, .9, (2,2))
    dot(c, *flux(48,probe[0,j48]), 3.7, MUTED)
    dot(c, *flux(48,ps[0,j48]), 3.7, GREEN)
    txt(c, *flux(49.2,.065), 'Probe lag', 8.7, INK, 'bold')
    footer(c, f'At hour 48, the slow probe reads {probe[0,j48]:.3f} on the rescued spine. The actual modeled PS fraction is {ps[0,j48]:.3f}.',
           f'Subtracting a matched membrane reference gives {probe[0,j48]-ref[0,j48]:.3f}, below the 0.10 tag threshold. Matching the lag is an assumption.')
    return finish(c, raw)


def read_csv(stem):
    with (ROOT/'results'/f'{stem}.csv').open() as f:
        return list(csv.DictReader(f))


def percent(val):
    return f'{100*float(val):.1f}%'


def power():
    grid = read_csv('power')
    ablation = read_csv('ablation')
    confirmation = read_csv('confirmation')
    selected, = (r for r in grid if int(r['selected']))
    n, m = int(selected['donors']), int(selected['per_donor'])
    assert n*m == int(selected['total'])
    conditions = ['Clean', 'Slow', 'Bursts', 'Combined']
    panels = ['Static','Electrical','Fast PS','Flux','Reference','No sham','Full']
    c, raw = page(3, 'Original search', 'Can the experiment identify both fate and mechanism?',
                  'Each trial must identify all three fates and the common transport mechanism, with a significant paired rescue effect.')
    title(c, 40, 484, 'A', 'Full protocol with enrollment at 8 hours')
    title(c, 472, 484, 'B', 'What each protocol can identify')
    rule(c, 448, 106, 448, 495)
    txt(c, 40, 463, 'Worst simultaneous 95% lower bound across eight scenarios.', 10.1, MUTED)
    txt(c, 472, 463, 'Worst power over two routes. Combined adds bursts to slow unbinding.', 10.1, MUTED)
    sizes = sorted({int(r['per_donor']) for r in grid})
    if len(sizes) > 4:
        sizes = sorted({sizes[0],sizes[-1],m,min((x for x in sizes if x!=m and x not in [sizes[0],sizes[-1]]), key=lambda x: abs(x-m))})
    donors = sorted({int(r['donors']) for r in grid})
    x0, y0, w, h = 79, 282, 344, 126
    colors = [LILAC, '#2172A5', '#A66D00']
    styles = [(2,2),(4,2),(6,2,1,2)]
    low = min(float(r['lower']) for r in grid if int(r['per_donor']) in sizes)
    ticks = [0,.25,.5,.75,.95] if low <.5 else [.5,.65,.8,.95] if low<.75 else [.75,.8,.85,.9,.95] if low<.9 else [.9,.925,.95,.975,1.]
    def xx(d):
        return x0+w*(d-donors[0])/(donors[-1]-donors[0])
    def yy(p):
        return y0+h*(p-ticks[0])/(1-ticks[0])

    for v in ticks:
        threshold = v==.95
        rule(c,x0,yy(v),x0+w,yy(v),RED if threshold else GRID,1 if threshold else .7,(4,2) if threshold else ())
        txt(c,x0-7,yy(v)-3, f'{v*100:g}%', 9, RED if threshold else MUTED, 'bold' if threshold else 'regular', 'right')
    dx = 0
    for d in donors:
        if xx(d)-dx >= 19 and (abs(xx(d)-xx(n))>=19 or d==n):
            txt(c,xx(d),y0-15,str(d),9.2,INK if d==n else MUTED,'bold' if d==n else 'regular','center')
            dx = xx(d)
    txt(c,x0+w/2,249,'Independent donor cultures',10,INK,'bold','center')
    txt(c,40,432,'Spines per donor',9.8,INK,'bold')
    groups = {}
    for i, count in enumerate(sizes):
        groups[count] = (GREEN, ()) if count==m else (colors.pop(),styles.pop())
        col, dash = groups[count]
        x = 170+i*68
        rule(c,x,435,x+20,435,col,2.1,dash)
        txt(c,x+26,432,str(count),10,col,'bold')
    for count in sorted(sizes,key=lambda x:x==m):
        col, dash = groups[count]
        points = sorted((xx(int(r['donors'])),yy(float(r['lower']))) for r in grid if int(r['per_donor'])==count)
        path(c, points, col, 1.8 if count==m else 1.4, dash)
        for x, y in points:
            dot(c,x,y,2.4,col,WHITE,.6)
    dot(c, xx(n), yy(float(selected['lower'])), 4.7, GREEN, INK, 1.35)
    title(c, 40, 214, 'C', 'Frozen confirmation')
    txt(c, 428, 214, f'{n} donors × {m} spines', 10.1, GREEN, 'bold', 'right')
    headings = ['Stress', 'Min. joint','Min. bound','Max. abstain']
    for i, x in enumerate([40, 218, 321, 428]):
        txt(c, x, 193, headings[i], 9.5, MUTED, 'bold', 'left' if i==0 else 'right')
    for j, cond in enumerate(conditions):
        y = 172-20*j
        subset = [r for r in confirmation if r['stress']==cond]
        rule(c,40,y+13,428,y+13)
        txt(c, 40, y, cond, 9.8)
        for metric, x, fn in [('power',218,min),('lower',321,min),('abstain',428,max)]:
            v = fn(float(r[metric]) for r in subset)
            col = (GREEN if v>=.95 else RED) if metric=='lower' else INK
            txt(c,x,y,percent(v),9.9,col,'bold' if metric=='lower' else 'regular','right')
    # Two lines per cell avoid mistaking identification of fate for identification of both targets.
    txt(c,472,440,'Bold gives joint power. The second line gives fate alone.',9.8,INK)
    x0, width = 568, 73
    for i, cond in enumerate(conditions):
        txt(c,x0+width*(i+.5),419,cond,9.3,MUTED,'bold','center')
    for j, proto in enumerate(panels):
        y0 = 374-37*j
        txt(c,472,y0+15,proto,10,INK,'bold' if proto=='Full' else 'regular')
        for i,cond in enumerate(conditions):
            r, = (r for r in ablation if r['protocol']==proto and r['stress']==cond)
            x = x0+width*i
            p, q = float(r['power']),float(r['fate_power'])
            assert 0<=p<=q<=1
            background = SEA if float(r['lower'])>=.95 else LIGHT if p>=.5 else PINK
            rect(c,x+1,y0+1,width-2,35,background)
            txt(c,x+width/2,y0+21,percent(p),10.8,INK,'bold','center')
            txt(c,x+width/2,y0+6,percent(q),9.1,MUTED,align='center')
    txt(c,472,129,'Teal passes the lower bound. Pink marks joint power below 50%.',9.6,MUTED)
    txt(c,472,110,'Without flux data, the rule withholds the mechanism call.',9.6,MUTED)
    lower = min(float(r['lower']) for r in confirmation)
    verdict = 'clears' if lower>=.95 else 'misses'
    footer(c, f'With {n*m} tracked spines, the worst lower bound in confirmation is {lower:.2%}. This {verdict} the 95% target.',
           'The original grid tested enrollment at 8 or 12 hours. Each donor contributes four control and four treated spines. Inconclusive trials fail.')
    return finish(c, raw)



def limits():
    confirm, repeat = read_csv('confirmation'), read_csv('replication')
    stress = read_csv('misspecification')
    c, raw = page(4, 'Robustness', 'The margin narrows when the assumptions change',
                  'The 8-hour design passes a fresh simulation in eight prespecified scenarios. Three additional challenges push power below target.')
    title(c, 40, 484, 'A', 'Two independent runs of the full protocol')
    title(c, 479, 484, 'B', 'Where identification fails')
    txt(c,40,463,'Joint 95% lower bounds, 3,000 experiments per scenario and run.',9.8,MUTED)
    txt(c,479,463,'Worst power across the eight scenarios, 800 trials per scenario.',9.8,MUTED)
    rule(c,454,244,454,494)
    dot(c,44,441,3.8,WHITE,LILAC,1.5)
    txt(c,55,438,'Confirmation',9.5,INK)
    dot(c,164,441,4,GREEN)
    txt(c,175,438,'Replication',9.5,INK)
    txt(c,434,438,'Transport route at left',9.5,MUTED,align='right')
    x0,w = 193,229
    def xx(p):
        return x0+w*(p-.945)/.055

    for u in [.95,.96,.97,.98,.99,1]:
        rule(c,xx(u),257,xx(u),423,RED if u==.95 else GRID,.9,(3,3) if u==.95 else ())
        txt(c,xx(u),243,f'{u:.0%}',8.7,RED if u==.95 else MUTED,align='center')
    for i, cond in enumerate(['Clean','Slow','Bursts','Combined']):
        for j, mech in enumerate(['Outward','Inward']):
            y=413-43*i-17*j
            if not j:
                txt(c,40,y-11,cond,9.3,INK,'bold')
            txt(c,118,y-3,mech,9.4,MUTED)
            vals=[]
            for rows in [confirm,repeat]:
                r, = (r for r in rows if r['stress']==cond and r['mechanism']==mech)
                assert int(r['reps'])==3000
                vals.append(float(r['lower']))
            assert min(vals) >= .945
            dot(c,xx(vals[0]),y+3.1,2.9,WHITE,LILAC,1.3)
            dot(c,xx(vals[1]),y-3.1,3.6,GREEN,WHITE,.6)
    edits=[('Rare ghosts', 'Few silent structures', 'Silent contacts average about 6% of the sample.'),
           ('Reference gain 0.4','Imperfect reference','The reference captures only 40% of the lag.'),
           ('Flux offset +0.010','Biased flux estimate','Estimated outward rate shifts up by 0.010 per hour.')]
    for j,(key,label,description) in enumerate(edits):
        y=426-65*j
        row, = (r for r in stress if r['challenge']==key)
        val = float(row['power'])
        txt(c,479,y,label,10.8,INK,'bold')
        txt(c,858,y,percent(val),10.8,RED,'bold','right')
        rect(c,479,y-16,378,8,LIGHT)
        if val:
            rect(c,479,y-16,378*val,8,RED)
        rule(c,479+.95*378,y-19,479+.95*378,y-5,INK,1.1)
        txt(c,479,y-33,description,9.7,MUTED)
    txt(c,479,243,'The vertical tick marks 95% power.',9.3,MUTED)
    rule(c,40,223,860,223)
    title(c,40,200,'C','Schedule selected in the original search')
    txt(c,860,200,'Times in hours from the start of amyloid exposure',9.9,MUTED,align='right')
    def sched(t):
        return 81+714*(t+4)/60
    rule(c,sched(-4),147,sched(56),147,GRID,2.2)
    rule(c,sched(8),147,sched(32),147,GREEN,3.3)
    for t,label,direction in [(-4,'Baseline',1),(0,'Exposure',-1),(8,'Enroll and intervene',1),
                              (24,'Static check',-1),(32,'Washout',1),(48,'First read',-1),(56,'Repeat read',1)]:
        x = sched(t)
        color = GREEN if t in [8,32] else INK
        dot(c,x,147,4.7,color)
        txt(c,x,147+14*direction-3,f'{t} h',9.9,color,'bold','center')
        txt(c,x,147+29*direction-3,label,9.8,MUTED,align='center')
    cov = [float(r['coverage']) for r in confirm]
    bound = min(float(r['lower']) for r in repeat)
    footer(c, f'The lowest replication bound is {bound:.2%}. In confirmation, {min(cov):.1%} to {max(cov):.1%} of treated contacts receive a fate call.',
           'A successful trial needs each fate in at least two donors and no incorrect treated calls. Individual contacts can remain unresolved.')
    return finish(c, raw)


def timing():
    from model import micro
    c,raw=page(5,'Follow-up search','Starting earlier avoids a brief rise above the limit',
               'The original search tested starts at 8 and 12 hours. A second search tested hour 5 after checking the transient activity peak.')
    title(c,40,486,'A','Circuit activity during the first 24 hours')
    title(c,482,486,'B','Initial result using one-hour steps')
    rule(c,450,235,450,495)
    txt(c,40,464,'Reference spine with controls set to 0.80, 0.65 and 0.55.',10,MUTED)
    def xy(t,x): return 76+t*14.25,283+170*x
    for v in [0,.2,.4,.6,.8]:
        col=RED if v==.6 else GRID
        rule(c,*xy(0,v),*xy(24,v),col,.9,(3,3) if v==.6 else ())
        txt(c,67,xy(0,v)[1]-3,f'{v:g}',9.3,MUTED,align='right')
    for t in (0,5,8,12,16,20,24):
        txt(c,xy(t,0)[0],266,str(t),9.2,INK,align='center')
    for t0,col,dash in [(8,LILAC,(4,2)),(5,GREEN,())]:
        vals=[r for r in micro(start=t0) if 0<=r['t']<=24]
        path(c,[xy(r['t'],r['X']) for r in vals],col,2.4,dash)
        dot(c,*xy(t0,vals[t0]['X']),4,col)
    txt(c,315,391,'Limit 0.60',9.4,RED,'bold')
    txt(c,231,411,'Start at 8 h',9.6,LILAC,'bold')
    txt(c,140,339,'Start at 5 h',9.6,GREEN,'bold')
    txt(c,247,245,'Hours after exposure began',10,INK,'bold','center')
    txt(c,482,455,'14 donors × 12 tagged spines',18,INK,'serif')
    txt(c,482,434,'Six per donor in each of two paired wells. Total 168.',10.2,MUTED)
    txt(c,482,408,'Worst result across eight challenges in each run',10.2,INK,'bold')
    for x,label in [(482,'Run'),(691,'Correct'),(766,'Power'),(858,'Lower 95%')]:
        txt(c,x,385,label,9.5,MUTED,'bold','left' if x==482 else 'right')
    for j,key in enumerate(['early_confirmation','early_replication']):
        r=min(read_csv(key),key=lambda q:float(q['lower']))
        y=360-29*j
        rule(c,482,y+15,858,y+15)
        txt(c,482,y,['Confirmation','Replication'][j],10.4,INK)
        txt(c,691,y,f"{int(r['correct']):,} / 6,000",10,INK,align='right')
        txt(c,766,y,f"{float(r['power']):.2%}",10,INK,align='right')
        txt(c,858,y,f"{float(r['lower']):.2%}",10,GREEN,'bold','right')
    txt(c,482,302,'Only 31.5–45.6% of treated sites received a label.',10.4,INK,'bold')
    txt(c,482,280,'The complete experiment can succeed despite losses.',10,MUTED)
    txt(c,482,259,'An inconclusive experiment counts as a failure.',10,MUTED)
    rule(c,40,226,860,226)
    title(c,40,201,'C','Follow the same original connection')
    txt(c,860,201,'Hours from exposure onset',10,MUTED,align='right')
    def sched(t): return 83+713*(t+4)/52
    rule(c,sched(-4),147,sched(48),147,GRID,2.2)
    rule(c,sched(5),147,sched(32),147,GREEN,3.3)
    for t,label,direction in [(-4,'Baseline',1),(0,'Exposure',-1),(5,'Tag and loss confirmed',1),
                              (24,'Static check',-1),(32,'Washout',1),(40,'First read',-1),(48,'Repeat read',1)]:
        x=sched(t)
        color=GREEN if t in [5,32] else INK
        dot(c,x,147,4.7,color)
        txt(c,x,147+14*direction-3,f'{t} h',9.9,color,'bold','center')
        txt(c,x,147+29*direction-3,label,9.8,MUTED,align='center')
    footer(c,'The early start kept hourly circuit activity below 0.60 across the tested grid. Individual contacts can still fire excessively.',
           'The design assumes a detectable tag, lost transmission and accurate tracking at hour 5. Real cultures must establish when those conditions hold.')
    return finish(c,raw)


def refinement():
    c,raw=page(6,'Final design','More independent cultures protect against timing error',
               'The 168-spine result weakened with finer time steps. A new search kept the 5, 32, 40 and 48 h schedule and varied the budget.')
    title(c,40,486,'A','How the simulated time step changes power')
    title(c,478,486,'B','The smallest passing budget on this grid')
    rule(c,451,241,451,495)
    txt(c,40,464,'Each point is the lowest success rate across eight scenarios.',10,MUTED)
    values=[read_csv('refinement'),read_csv('robust_confirmation'),read_csv('robust_replication')]
    steps=[1,.5,.25,.125]
    axis=lambda j,p: (89+j*101,282+138*(p-.92)/.08)
    for p in [.92,.95,.98,1]:
        rule(c,*axis(0,p),*axis(3,p),RED if p==.95 else GRID,.9,(4,2) if p==.95 else ())
        txt(c,80,axis(0,p)[1]-3,f'{p:.0%}',9.3,RED if p==.95 else MUTED,align='right')
    for j,d in enumerate(steps):
        txt(c,axis(j,1)[0],265,f'{d*60:g}',9.3,MUTED,align='center')
    txt(c,240,244,'Minutes per simulation step',10,INK,'bold','center')
    for j,(color,label) in enumerate([(LILAC,'168 check'),(GREEN,'176 confirm'),(INK,'176 repeat')]):
        x=45+j*128
        rule(c,x,444,x+18,444,color,2,STYLES[j])
        txt(c,x+22,441,label,9.3,color,'bold')
        pts=[axis(i,min(float(r['power']) for r in values[j] if float(r['dt'])==step)) for i,step in enumerate(steps)]
        path(c,pts,color,2,STYLES[j])
        for x,y in pts:
            dot(c,x,y,3.8,color)
    txt(c,478,451,'22 donors × 8 spines = 176',19,INK,'serif')
    txt(c,478,429,'Four treated and four comparison sites per donor.',10.4,MUTED)
    txt(c,478,404,'Fresh trials at each of four time steps',10,INK,'bold')
    for x,label in [(478,'Run'),(696,'Lowest power'),(855,'Lower bound')]:
        txt(c,x,381,label,9.8,MUTED,'bold','left' if x==478 else 'right')
    for j,key in enumerate(['Confirmation','Replication']):
        data=values[j+1]
        y=356-j*29
        rule(c,478,y+16,855,y+16)
        txt(c,478,y,key,10.5,INK)
        txt(c,696,y,f"{min(float(r['power']) for r in data):.2%}",10.5,INK,align='right')
        txt(c,855,y,f"{min(float(r['lower64']) for r in data):.2%}",10.5,GREEN,'bold','right')
    txt(c,478,299,'95% confidence with adjustment across all 64 comparisons.',10,MUTED)
    txt(c,478,277,'The first check used 1,200 trials per scenario and time step.',10,MUTED)
    txt(c,478,255,'Each fresh run used 6,000 per scenario and time step.',10,MUTED)
    rule(c,40,223,860,223)
    title(c,40,199,'C','How often does one treated spine get an answer?')
    txt(c,40,175,'Across both fresh runs, the share with a definite label ranged from 30.9% to 45.6%. Lost contacts remain in the denominator.',10.5,MUTED)
    rect(c,42,137,813,13,LIGHT)
    rect(c,42+.309*813,137,(.456-.309)*813,13,GREEN)
    for v,l in [(0,'0%'),(.309,'30.9%'),(.456,'45.6%'),(1,'100%')]:
        x=42+v*813
        rule(c,x,133,x,154,INK,1)
        txt(c,x,116,l,10,INK,'bold','left' if v==0 else 'right' if v==1 else 'center')
    footer(c,'The 176-spine design passed for whole experiments under the scheduled challenges. Rare silent spines cut power below 40%.',
           'A mismatched reference or a biased lipid flux assay can also prevent identification. The time windows and rates require experimental calibration.')
    return finish(c,raw)


def write_if_changed(dest, content):
    """Avoid rewriting unchanged renders and keep the last valid file on write failure."""
    if dest.exists() and dest.read_bytes() == content:
        return
    pending = dest.with_name('.'+dest.name+'.pending')
    try:
        pending.write_bytes(content)
        pending.replace(dest)
    finally:
        pending.unlink(missing_ok=True)


def build():
    writer = PdfWriter()
    writer.add_metadata({'/Title':'Single-spine research atlas','/Subject':LABEL})
    for i, fn in enumerate([spines,control,power,limits,timing,refinement]):
        pdf = fn()
        single = PdfReader(BytesIO(pdf))
        assert len(single.pages)==1 and LABEL in single.pages[0].extract_text()
        writer.add_page(single.pages[0])
        writer.add_outline_item(single.metadata.title, i)
        write_if_changed(OUT/f'{STEMS[i]}.pdf',pdf)
        png = subprocess.check_output(['pdftoppm','-singlefile','-r','216','-png','-'],input=pdf)
        assert png[:4]==b'\x89PNG'
        write_if_changed(OUT/f'{STEMS[i]}.png',png)
    output = OUT/'atlas.pdf'
    buf=BytesIO()
    writer.write(buf)
    write_if_changed(output,buf.getvalue())
    pages = PdfReader(output).pages
    assert len(pages)==6 and all(LABEL in p.extract_text() for p in pages)
    print(LABEL, 'Verified six vector pages and matching 216 dpi PNGs.')


if __name__=='__main__':
    build()
