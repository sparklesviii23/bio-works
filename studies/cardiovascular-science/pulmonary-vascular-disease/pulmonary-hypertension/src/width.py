"""Symmetric unimodal distributions with the same MCV, variance and central fractions."""
from fractions import Fraction as F
import math
from common import save

def family(u):
    p=F(3413,5000) # 68.26 percent
    a=9*(1-p)/(5*p)-F(77,100)
    x=[0,12,17,22,27,32]
    h=[F(1),F(1,2),F(8,25)+F(49,88)*u,F(1,5)-u,a+F(39,88)*u,F(0)]
    assert all(v>=w>=0 for v,w in zip(h,h[1:]))
    def moment(j,left,right,g,h):
        m=(h-g)/(right-left);c=g-m*left
        return m*F(right**(j+2)-left**(j+2),j+2)+c*F(right**(j+1)-left**(j+1),j+1)
    def integral(j):
        return sum(moment(j,a,b,g,y) for a,b,g,y in zip(x,x[1:],h,h[1:]))
    i=integral(0)
    var=integral(2)/i
    assert 9/i==p
    # The red cell histogram is centered at 90 fL. No instrument-specific calibration is assumed.
    widths=[2*(a+(b-a)*(g-F(1,5))/(g-y)) for a,b,g,y in zip(x,x[1:],h,h[1:]) if g>=F(1,5)>=y and g!=y]
    assert len(set(widths))==1
    return dict(parameter=str(u),q68=str(p),central_68_26_fL=24,mean=90,variance=str(var),cv=100*math.sqrt(var)/90,
             height_17=float(h[2]),height_22=float(h[3]),height_27=float(h[4]),width_fraction=str(widths[0]),
             RDW_SD=float(widths[0]),G=72,RGR=float(widths[0]/72),exceeds=widths[0]/72>F(3,5))

def run():
    p=F(3413,5000)
    a=9*(1-p)/(5*p)-F(77,100)
    u=F(-3,25)*F(88,137)
    v=(F(1,5)-a)*F(88,127)
    pts=[u,F(-1,20),F(0),F(1,20),v]
    assert pts==sorted(pts)
    ans=[family(z)for z in pts]
    assert len(set(t["variance"]for t in ans))==1 and ans[1]["exceeds"] and not ans[3]["exceeds"]
    assert all(x["RDW_SD"]>y["RDW_SD"] for x,y in zip(ans,ans[1:]))
    save(ans,"width_conversion")

if __name__=="__main__":
    run()
