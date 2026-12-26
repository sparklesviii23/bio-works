import sys; sys.path.insert(0,__import__('os').path.dirname(__import__('os').path.abspath(__file__)))
from network import *
from multiprocessing import Pool
def j(p):
    al,H0=p; S=[s for s in steady(H0,al,1 if al<1 else -1)]
    out=[]
    for s in S:
        f=lambda v:round(nroots(*charfun(s,H0,al,v),n=1500)[0])
        if f(1.)<2: out.append((al,H0,None)); continue
        lo,hi=0.,1.
        for _ in range(9):
            m=(lo+hi)/2
            if f(m)>=2: hi=m
            else: lo=m
        out.append((al,H0,round(hi,3)))
    return out
if __name__=='__main__':
    with Pool(8) as p:
        for o in p.imap(j,[(a,h) for a in (.4,.5,.6,.8,1.4,1.8) for h in (.42,.5,.6,.7)]): print(o)
