#!/usr/bin/env python3
from pathlib import Path
import hashlib,sys,subprocess,tempfile,shutil
from fractions import Fraction as Q
root=Path(__file__).resolve().parent
def check(ok):
    if not ok:raise ValueError("certificate mismatch")
digests={'arm.cpp': '7cb8c8882bd50e73507f86c061c9796478f740cf57af054457c22d516cd2b341', 'upper.cpp': 'b77ceb490d5f4bf4de5bbe9e43aba6b5e131235d0b0f3c2c2d7dfb345b05ae29', 'local.py': 'af97163009c4c5e96c63712409e2b0443c4fef8bd14b13e8036963c470fbf593', 'experiment.py': '0b7bd86cb0d2212f84134450e845ec7ee3470ef2e08286ed91722f6e60d37d6f', 'rows.txt': 'f134cf7e8e0c6e0f347ebc1078c5da2823777342f652472e2dc0e0fcd61c52ee', '../formal/DNA/SantaLucia.lean': '1bcb5bdc687735a771ada5ab963d1f5092e819174644ca557f7ae4eed633f789'}
def logs(x):
    z=(x-1)/(x+1)
    y=sum(2*z**k/k for k in range(1,120,2))
    return y,y+2*z**121/(121*(1-z*z))
def supplemental():
    from local import safe,cost,st,fail
    from itertools import product
    from functools import lru_cache
    hp=lru_cache(None)(cost)
    def rc(u):return tuple(3-x for x in reversed(u))
    def strength(u):
        return sum(st[i][j] for i,j in zip(u,u[1:]))-5*(u[0] in (0,3))
    def keep(u,l):
        k=len(u)
        if strength(u)<=hp(l):return False
        return all(strength(u[i:j])<=hp(l+2*(k-j))
                   for j in range(3,k+1) for i in range(j-2) if i or j<k)
    @lru_cache(None)
    def sides(u):
        return (sum(safe(u+x) for x in product(range(4),repeat=4)),
                sum(safe(x+rc(u)) for x in product(range(4),repeat=4)))
    for k in (4,5,6):
        limit=next(l for l in range(30,2000) if hp(l)>=224*(k-1))
        count=total=0
        for u in product(range(4),repeat=k):
            if not safe(u) or not safe(rc(u)) or (2,2,2) in (u[i:i+3] for i in range(k-2)):continue
            if (1,1,1) in (u[i:i+3] for i in range(k-2)):continue
            for l in range(max(8,14-2*k),limit):
                if not keep(u,l):continue
                a,b=sides(u)
                count+=1
                total+=a*b*4**(l-8)*4**(limit-l)
        check((limit,count,total//4**(limit-8))==[(40,636,38656980),(176,11996,716768930),(781,133053,7758442218)][k-4])
    u=(2,1,2,1,2)
    a,b=sides(u)
    check(keep(u,150) and a*b*4**142>4*Q(36,10)**159)
    check(a==b==245)
    for k in (5,6):
        count=0
        for l in range(20,41):
            for u in product(range(4),repeat=k):
                if safe(u) and keep(u,l):count+=1
        check(count==[5072,30676][k-5])

def main():
    for name,h in digests.items():
        check(hashlib.sha256((root/name).read_bytes()).hexdigest()==h)
    with tempfile.TemporaryDirectory() as td:
        tmp=Path(td)
        copy=tmp/'r6'
        copy.mkdir()
        for name in [*digests,Path(__file__).name]:
            dest=copy/name
            dest.parent.mkdir(parents=True,exist_ok=True)
            shutil.copyfile(root/name,dest)
        for name in [*digests,'rows.txt']:
            f=copy/name
            data=f.read_bytes()
            f.write_bytes(bytes([data[0]^1])+data[1:] if name!='rows.txt' else data.replace(b'3853244',b'3853245'))
            check(subprocess.run([sys.executable,str(copy/Path(__file__).name)],stderr=subprocess.DEVNULL).returncode==1)
            f.write_bytes(data)
        print('Integrity and tamper checks passed',flush=True)
        for name in ['upper','arm']:
            subprocess.run(['c++','-O3','-std=c++17',str(root/(name+'.cpp')),'-o',str(tmp/name)],check=True)
        from experiment import rows
        from local import safe,fail,cost,st
        check([cost(i) for i in range(3,15)]==[350,350,330,400,420,430,450,460,474,500,512,510])
        encode=lambda y:tuple(map('ACGT'.index,y))
        w=encode('ATGCCCTCCCACCCAAATAAGGG')
        check(safe(w) and sum(x in (1,2) for x in w)==13)
        check([fail(w+(c,)) for c in range(4)]==[(6,4,10,498),(2,4,14,592),'run',(10,4,6,512)])
        for k,y in enumerate(['GGTTGTAAGTAGCTGGCCGCCGAGACAACC','ACGATTGTTATGCGTATAAGCCCGGTAATCGT'],5):
            w=encode(y)
            check(safe(w[:-1]) and safe(w[1:]) and fail(w)[:3]==(0,k,20))
        table=[tuple(map(int,l.split())) for l in (root/'rows.txt').read_text().splitlines()]
        check(list(rows(str(tmp/'arm')))==table)
        check(Q(3853244,10**6)**24>Q(36,10)**24*Q(987930,213961))
        for i,p in [(1,2),(2,3),(-2,2),(-1,3)]:
            check(table[i][3]**5<table[0][2]**5*Q(table[i][1],100)**p)
        t=Q(100668,100000)
        check(t**2606>=2**25)
        for row,r in zip(table[4:],[2280,2476,2579,2686,2794,2905,3017,3085,2402]):
            m,a,b,h,x,y=row
            check((r-1)**3<h*1000<=r**3 and y<=20*x)
            v=[Q(1)]*4
            for _ in range(11):
                v=[sum(v[j]*t**(2*s) for j,s in enumerate(line)) for line in st]
            check(2700*20*sum(v)<100**3*t**1260*Q(r,1000)**36)
        check(sum((8-d)*4**d*(65535*512/Q(37,10)**d+3) for d in range(1,8))<2**32)
        print('Local and weighted checks passed',flush=True)
        for a in range(70,97):
            p=Q(a,100+a)
            check(Q(41,100)<=p<=Q(49,100))
            for q in (Q(2,5),Q(3,5)):
                check((p/q)**int(5*q)*((1-p)/(1-q))**int(5*(1-q))<1)
        check(Q(2476,1000)**3>Q(15167624,10**6))
        v=Q(2476,3300)
        check(Q(33,10)*(28*Q(10,33)**101/(1-Q(10,33))+100*v**101*(102-101*v)/(1-v)**2)<Q(1,10**6))
        supplemental()
        result=subprocess.check_output([str(tmp/'upper')],text=True)
        print(result)
        u=int(result.split()[-1])
        check(u<3857450)
        hi=logs(Q(u,10**6))[1]/logs(Q(2))[0]
        check(logs(Q(33932,10000))[0]>Q(176264646,10**8)*logs(Q(2))[1])
        print('Upper rounded up, units 1e-8:',-(-hi*10**8//1))
if __name__=='__main__':
    try:main()
    except Exception as e:sys.exit(str(e))
