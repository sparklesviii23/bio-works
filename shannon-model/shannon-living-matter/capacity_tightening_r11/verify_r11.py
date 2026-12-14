"""Pomirleanu Vlad-Andrei. Exact deletion estimates."""
from pathlib import Path
from fractions import Fraction as F
import tempfile,subprocess,hashlib,sys,shutil
root=Path(__file__).resolve().parent
def check(ok):
    if not ok:raise ValueError("certificate failure")
def ceil(x):return -(-x.numerator//x.denominator)
st=((100,144,128,88),(145,184,217,128),(130,224,184,144),(58,130,145,100))
hp={3:350,4:350,5:330,6:400,7:420,8:430,9:450,10:460,12:500,14:510,16:530,18:550,20:570,25:610,30:630}
def cost(n):
    k=max(i for i in hp if i<=n)
    return hp[k]+((n**2606//k**2606).bit_length()-1)//25

def baseline():
    start=(0,1,0,0)
    states=[start]
    edges=[]
    for i,r,j,d in states:
        row=[]
        for letter in range(4):
            k=r+1 if i==letter else 1
            if k>3:continue
            if letter==2 and k==3:
                if j==3:continue
                h,u=j+1,0
            elif j and d<9:
                h,u=j,d+1
            else:
                h,u=0,0
            state=(letter,k,h,u)
            if state not in states:states.append(state)
            row.append(states.index(state))
        edges.append(row)
    x=[1]*len(states)
    for _ in range(100):
        x=[sum(x[j] for j in row) for row in edges]
    y=[sum(x[j] for j in row) for row in edges]
    check(len(x)==275 and max(x)<=2*min(x))
    check(all(3951362080211206*s<=10**15*t<=3951362080211207*s for s,t in zip(x,y)))
    print('baseline',len(x),min(10**15*t//s for s,t in zip(x,y)),max(ceil(F(10**15*t,s)) for s,t in zip(x,y)),ceil(F(max(x),min(x))*10000))

def logs(x):
    check(1<=x<=4)
    r=(x-1)/(x+1)
    v=sum(2*r**i/i for i in range(1,140,2))
    return v,v+2*r**141/(141*(1-r*r))

def rate(x):
    a=x*10**20//1
    y=F(a,10**20)
    h=F(a+1,10**20)
    return logs(y)[0]/logs(F(2))[1],logs(h)[1]/logs(F(2))[0]

T=F(100668,100000)
U=F(10081,10000)
lam=F(3951362080211206,10**15)

def run_bound():
    # Weight a GC letter by .63. Aggregate by type and run length.
    x=[1]*6
    def step(v):
        return [100*(v[0]+(v[i+1] if i<2 else 0))+126*v[3] for i in range(3)]+[200*v[0]+63*(v[3]+(v[i+1] if i<5 else 0)) for i in range(3,6)]
    for _ in range(40):x=step(x)
    mu=max(F(u,100*v) for u,v in zip(step(x),x))
    check(max(x)<2*min(x))
    check(mu**5<F(38621,10000)**5*F(63,100)**2)
    check(mu>3)
    check(8*F(38621,38680)**2000<F(1,2))
    check(F(38680,38621)**1000>F(100,63)**3)

def params(tau):
    for start,A,B in [(600,9200,9820),(550,9100,9820),(500,9100,9810),
                      (450,8900,9790),(400,8700,9770),(375,8500,9750),
                      (350,8300,9720),(325,7900,9670),(300,7140,9579),
                      (299,7080,9572),(298,6990,9562),(297,6890,9551)]:
        if tau>=start:return F(A,10000),F(B,10000)
    raise ValueError

def audit(tab):
    # Independent literal enumeration of small arms and exact loop radii.
    from itertools import product
    from collections import Counter
    def score(w):
        return sum(st[i][j] for i,j in zip(w,w[1:]))-5*(w[0] in (0,3))
    penalties=[cost(i) for i in range(3,1002)]
    check(penalties[997]>=224*5-295)
    for k in range(3,7):
        triples=Counter()
        for w in product(range(4),repeat=k):
            if any(len(set(w[i:i+4]))==1 for i in range(k-3)):continue
            triples[score(w),score(w[1:]),score(w[:-1])]+=1
        for tau in (295,297,300,325,400,501,600):
            n=0
            for (s,o,h),v in triples.items():
                if s<=tau+330:continue
                n+=v*sum(s>tau+penalties[l] and o<=tau+penalties[l] and h<=tau+penalties[l+2] for l in range(997))
            check(n<=tab[k,tau])
            if 224*(k-1)-tau<=630:check(n==tab[k,tau])
    print("Direct small-arm checks passed.")

def proof(data):
    tab={}
    for line in data.splitlines():
        k,t,hi,lo=map(int,line.split())
        check((k,t) not in tab and 3<=k<=27 and 295<=t<=600)
        tab[k,t]=F((hi<<64)+lo,10000)
    check(len(tab)==7650)
    audit(tab)
    worst=0
    for tau in range(297,602):
        a,b=params(tau)
        if tau==601:a,b=F(8,10),F(965,1000)
        z=1/(16*b*b)
        R=F(1107,100)*z
        if tau<=600:
            tail=z*F(5063,1000)*30*T**(-630-tau)*R**27/(1-R)
            H=[tab[k,tau]*z**k for k in range(3,28)]
            d=sum(H)+tail
            m=sum(2*k*w for k,w in enumerate(H,3))+2*tail*(28+R/(1-R))
        # For all larger thresholds even four pairs are impossible.
        if tau==601:
            check(4*224<601+330)
            d=z*F(5063,2000)*T**-601*R**4/(1-R)
            m=2*d*(5+R/(1-R))
        g=343*F(1,4)**12*b**-8*a**-3
        check(a<b<F(995,1000))
        check(F(995,1000)+4*g<=1)
        check(a+F(4,64)*b**-3+12*g+m*b*b/a<=1)
        check(b+F(1,64)*max(F(3,4)*b**-3,F(995,1000)**-3)+4*g+2*d*b*b/a<=1)
        loss=d*(b/a)**2
        worst=max(worst,loss)
        check(loss<F(208,10000))
        check(lam*(1-loss)>F(3868,1000))
        if tau in (297,298,299,300,325,350,375,400,450,500,550,600):
            print(tau,ceil(loss*10**10),rate(lam*(1-loss))[0]*10**10//1,flush=True)

    print("Worst loss rate upper in units 1e-10",ceil(rate(1/(1-worst))[1]*10**10))
    for k in (10,20,40,80):
        w=min(worst,F(138,100)*T**-297*F(759,1000)**k)
        print("K",k,"rate error in units 1e-12",ceil(rate(1/(1-w))[1]*10**12))

def main():
    source=root/'count.cpp'
    model=root.parent/'formal/DNA/SantaLucia.lean'
    check(hashlib.sha256(model.read_bytes()).hexdigest()=='1bcb5bdc687735a771ada5ab963d1f5092e819174644ca557f7ae4eed633f789')
    check(hashlib.sha256(source.read_bytes()).hexdigest()=='068003b87a47c52edc25f8e32015c9e767479fdc5ec1b9e6df00a6bc2ac7f0b6')
    with tempfile.TemporaryDirectory() as td:
        r=Path(td)/'r11'
        r.mkdir()
        script=r/'verify_r11.py'
        shutil.copyfile(__file__,script)
        inp=r/'count.cpp'
        ref=r.parent/'formal/DNA/SantaLucia.lean'
        ref.parent.mkdir(parents=True)
        shutil.copyfile(model,ref)
        shutil.copyfile(source,inp)
        for f in (ref,inp):
            buf=f.read_bytes()
            f.write_bytes(bytes([buf[0]^1])+buf[1:])
            check(subprocess.run([sys.executable,'-I','-B',str(script)],stderr=subprocess.DEVNULL).returncode==1)
            f.write_bytes(buf)
        inp.write_bytes(source.read_bytes().replace(b'100668',b'100669'))
        check(subprocess.run([sys.executable,'-I','-B',str(script)],stderr=subprocess.DEVNULL).returncode==1)
    baseline()
    run_bound()
    check(F(100667,100000)**2606<2**25<=T**2606)
    check(U**2606>=2**30)
    for base,col,L in [(T,[1023,1507,1533,1000],F(1107,100)),(U,[1023,1650,1685,1000],F(141,10))]:
        for x,row in zip(col,st):
            check(sum(base**s*y for s,y in zip(row,col))<=L*x)
        check(32*30**6<=U**3150 and 60<=base**630)
        for d in range(331,631):
            check(2*sum(cost(i)<d for i in range(3,30))<=base**d)
        a,b=params(297)
        r=L/(16*b*b)
        h=F(sum(col),2000)/(16*a*a)/(1-r)
        check(r<(F(759,1000) if base==T else F(967,1000)))
        check(h<(F(138,100) if base==T else F(10391,1000)))
        print('tail constants in millionths',ceil(r*10**6),ceil(h*10**6))
    with tempfile.TemporaryDirectory() as td:
        tmp=Path(td)
        exe=tmp/'count'
        subprocess.run(['c++','-O3','-std=c++17',str(source),'-o',str(exe)],check=True)
        args=[x for row in st for x in row]+[cost(i) for i in range(3,32)]
        proof(subprocess.check_output([exe],input=' '.join(map(str,args)),text=True))
    print('PASS')
if __name__=='__main__':main()
