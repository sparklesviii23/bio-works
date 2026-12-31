"""Rebuild the optional vector figure. Requires ReportLab. Proofs do not depend on it."""
from pathlib import Path
from math import comb,prod
from fractions import Fraction as Q
from reportlab.pdfgen.canvas import Canvas
from reportlab.lib.colors import HexColor
from fullset import U,Y,Z,bc

out=Path(__file__).resolve().parents[1]/'bounds-figure.pdf'
c=Canvas(str(out),pagesize=(516,560),invariant=True)
c.setTitle('Three consequences of changing model assumptions')
ink='#142D43'; teal='#006962'; muted='#445C72'; blue='#8199B6'; grid='#D6E0E2'; amber='#A04D10'
def txt(x,y,s,size=9,col=ink,bold=0,align=0):
    c.setFont('Helvetica-Bold' if bold else 'Helvetica',size);c.setFillColor(HexColor(col))
    [c.drawString,c.drawCentredString,c.drawRightString][align](x,y,s)
def path(points,col=teal,fill=None,width=1.6):
    c.setStrokeColor(HexColor(col));c.setLineWidth(width)
    p=c.beginPath();p.moveTo(*points[0])
    for xy in points[1:]:p.lineTo(*xy)
    if fill:
        p.close();c.setFillColor(HexColor(fill))
    c.drawPath(p,stroke=not fill,fill=bool(fill))
def line(x,y,u,v,col=grid,width=.6):path([(x,y),(u,v)],col,width=width)
def dot(x,y,col):
    c.setFillColor(HexColor(col));c.circle(x,y,2.4,fill=True,stroke=False)
def bar(x,y,w,h,col):
    c.setFillColor(HexColor(col));c.rect(x,y,w,h,fill=True,stroke=False)
def title(y,a,b):
    txt(1,y,a,12,teal,1);txt(20,y,b,12,ink,1)
def ygrid(y,vals,labels):
    for v,l in zip(vals,labels):
        txt(42,y+v-3,l,9,muted,align=2);line(49,y+v,507,y+v)

title(545,'A','The same mean can give very different pass probabilities')
txt(20,528,'Probability of each count',9,muted)
for x,col,label in [(161,blue,'Fixed probability    6.11% pass'),(337,teal,'Batch mixture    16.55% pass')]:
    bar(x,528,8,7,col);txt(x+12,528,label,9,ink,1)
intervals=[tuple(map(Q,s.split())) for s in ('.84405 1.14195 1','.705 1.081 .99','.736 1.0304 .99','.752 1.0528 .99')]
def moment(j):
    return prod(((z**(j+1)-a**(j+1))/(j+1)+(b-z)*z**j)/(b-a) for a,b,z in intervals)
m=[moment(j) for j in range(21)]
mix=[comb(20,k)*sum((-1)**j*comb(20-k,j)*m[k+j] for j in range(21-k)) for k in range(21)]
fixed=[comb(20,k)*m[1]**k*(1-m[1])**(20-k) for k in range(21)]
dx=458/21
bar(49+17*dx,407,4*dx,104,'#E6F3EF')
ygrid(407,[0,26,52,78,104],['0','5%','10%','15%','20%'])
for k in range(21):
    x=49+(k+.5)*dx
    bar(x-7,407,6.6,float(fixed[k])*520,blue)
    bar(x+.4,407,6.6,float(mix[k])*520,teal)
    txt(x,394,str(k),8.5,teal if k>=17 else muted,k>=17,1)
txt(464,492,'17 or more',8.5,teal,1,1)
txt(277,380,'Successes in a batch of twenty',9,muted,align=1)
line(0,369,516,369)
title(349,'B','Eight-wise independence restricts the common marginal')
txt(20,332,'Feasible chance of 17 or more, given the simultaneous sampling intervals and no median constraint',9,muted)
x=lambda p:49+(p-.678)/.006*458
y=lambda z:210+(z-.139)/.011*104
ygrid(210,[y(a)-210 for a in [.139,.142,.145,.148,.150]],['13.9%','14.2%','14.5%','14.8%','15.0%'])
l=.678563946952312057; u=.683406742080474039
gridp=sorted([l+(u-l)*i/300 for i in range(301)]+[.682908681137166703,.683115853201605624])
def top(p):
    a=Q(str(p))
    return float(min(bc(v,a,a)[0] for v in U[:3]))
pts=[(x(p),y(top(p))) for p in gridp]
path(pts,fill='#D2EBE6');path(pts)
line(x(l),y(float(Z)),x(u),y(float(Z)),teal,1)
for p in (l,u):dot(x(p),y(float(Z)),teal)
p=.682908681137166703
dot(x(p),y(top(p)),amber);txt(x(p)-6,y(top(p))-2,'14.9318% maximum',9,amber,1,2)
txt(x(.6814),y(.1415),'Feasible region',9,teal,1,1)
for i in range(7):
    p=.678+i*.001;txt(x(p),197,f'{p:.3f}',8.5,muted,align=1)
txt(277,182,'Common marginal probability',9,muted,align=1)
line(0,171,516,171)
title(151,'C','Preserving both margins strengthens the bound on two squares')
txt(20,134,'Minimum fraction of variance left after additive fitting',9,muted)
x=lambda k:49+(k-1)/9*458
y=lambda g:30+(g-.3)/.7*89
ygrid(30,[y(a)-30 for a in [.4,.6,.8,1]],['0.4','0.6','0.8','1.0'])
def value(k):
    h=(k-1)/(k+1);z=2*h/(3-h)
    return min(15*(1-h*h)/(15-7*h*h),9*(1-z*z)/(9-z*z))
ks=[1+i/100 for i in range(901)]
path([(x(k),y(4*k/(1+k)**2)) for k in ks],blue, width=1.9)
path([(x(k),y(value(k))) for k in ks],teal,width=1.9)
txt(x(6.7),y(value(6.7))+6,'Two squares',9,teal,1,1)
txt(x(6.7),y(4*6.7/7.7**2)-11,'Universal',9,muted,1,1)
k=4.5
dot(x(k),y(value(k)),amber)
txt(x(k)+6,y(value(k))+10,'Switch at 4.5',9,amber,1)
for i in range(1,11):txt(x(i),17,str(i),8.5,muted,align=1)
txt(277,3,'Maximum relative weight divided by minimum relative weight',9,muted,align=1)
c.showPage();c.save()
