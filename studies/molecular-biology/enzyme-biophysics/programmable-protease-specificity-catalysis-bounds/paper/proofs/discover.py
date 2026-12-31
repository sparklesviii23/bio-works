"""Optional high precision discovery. Writes a separate candidate file for comparison."""
import mpmath as mp
import json
mp.mp.dps=95
def val(k,x):
    if k==0:return mp.mpf(1)
    if k<0:return x**-k
    return mp.fsum(mp.binomial(20,t)*x**t*(1-x)**(20-t) for t in range(k,21))
def der(k,x):
    if k==0:return mp.mpf(0)
    if k<0:return -k*x**(-k-1)
    return k*mp.binomial(20,k)*x**(k-1)*(1-x)**(20-k)
target={0:1,12:mp.mpf('.712'),17:mp.mpf('.165'),14:mp.mpf('.5'),-1:mp.mpf('.65')}
cases=[
 ('mean_low_no_med',[0,17,12],-1,1,[0,.749],[.257,.743],[0,.081,.763]),
 ('mean_low',[0,17,12,14],-1,1,[0,.6854,.9164],[.1874,.6968,.1158],[0,.3674,1.1037,-.5257]),
 ('mean_high',[0,17,12],-1,-1,[.5994,.6835,1],[.618,.247,.135],[.447,.304,.249]),
 ('variance_low',[0,17,12,-1],-2,1,[.2761,.635,.8623],[.085,.715,.2],[-.073,.250,.176,.538]),
 ('variance_high',[0,17,12,-1],-2,-1,[0,.5489,.6613,1],[.054,.173,.644,.129],[0,.409,.181,.41]),
 ('variance_low_one_tail',[0,17,-1],-2,1,[.5897,.8598],[.777,.223],[-.303,.1206,1.15])
]
cases+=[
 ('variance_high_one_tail',[0,17,-1],-2,-1,[0,.7216,1],[.114,.848,.038],[0,.352,.648]),
 ('box_low',[0,17,12],-1,1,[0,.74],[.28,.72],[0,.04,.77]),
 ('box_high',[0,17,12],-1,-1,[.599,.6835,1],[.51,.333,.157],[.447,.304,.249])]
data={}
for name,ks,obj,sign,sites,wt,lam in cases:
    if name.startswith('box_'):
        target[17],target[12]=map(mp.mpf,('.13947','.67865') if name=='box_low' else ('.19305','.74376'))
    idx=[i for i,x in enumerate(sites) if 0<x<1]
    d=len(idx); m=len(wt)
    def unpack(z):
        xs=list(map(mp.mpf,sites))
        for i,v in zip(idx,z[:d]):xs[i]=v
        return xs,z[d:d+m],z[d+m:]
    def eqs(*z):
        xs,ws,c=unpack(z)
        def res(f,x):return f(obj,x)-sum(a*f(k,x) for a,k in zip(c,ks))
        return [sum(w*val(k,x) for w,x in zip(ws,xs))-target[k] for k in ks]+[res(val,x) for x in xs]+[res(der,xs[i]) for i in idx]
    sol=mp.findroot(eqs,[sites[i] for i in idx]+wt+lam)
    xs,ws,c=unpack(list(sol))
    print(name)
    for arr in (xs,ws,c):
        print(' '.join(mp.nstr(x,13) for x in arr))
    for k in (obj,13,14):
        print(k,mp.nstr(sum(w*val(k,x) for w,x in zip(ws,xs))-(target[-1]**2 if k==-2 else 0),20))
    data[name]=dict(locations=[mp.nstr(x,62) for x in xs],masses=[mp.nstr(x,62) for x in ws],dual=[mp.nstr(x,62) if abs(x)>mp.mpf('1e-70') else '0' for x in c])
json.dump(data,open('candidates.json','w'),indent=2)
