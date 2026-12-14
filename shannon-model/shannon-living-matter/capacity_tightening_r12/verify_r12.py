"""Pomirleanu Vlad-Andrei. Threshold-zero transfer estimates."""
import hashlib, subprocess, sys, tempfile, shutil
from fractions import Fraction as Q
from pathlib import Path
root=Path(__file__).resolve().parent
def check(test):
    if not test: raise ValueError('certificate failed')
def ceiling(x): return -(-x.numerator//x.denominator)
st=((100,144,128,88),(145,184,217,128),(130,224,184,144),(58,130,145,100))
hp={3:350,4:350,5:330,6:400,7:420,8:430,9:450,10:460,12:500,14:510,16:530,18:550,20:570,25:610,30:630}
def cost(n):
    k=max(i for i in hp if i<=n)
    return hp[k]+((n**2606//k**2606).bit_length()-1)//25
def violations(w,limit):
    for i in range(len(w)):
        for s in range(9,min(limit,len(w)-i)+1):
            h=-5*(w[i] in (0,3))
            for j in range((s-3)//2):
                if w[i+j]+w[i+s-1-j]!=3:break
                if j:h+=st[w[i+j-1]][w[i+j]]
                if j>=2 and h>cost(s-2*j-2): yield (s,j+1,h,cost(s-2*j-2))
def witness():
    for tail,span in zip(['3120','1202','0221','2213'],[18,19,21,22]):
        v=tuple(map(int,'1031231021131200133112011'+tail))
        check(len(v)==29 and all(len(set(v[i:i+4]))>1 and v[i:i+3]!=(2,2,2) for i in range(len(v)-2)))
        check(not list(violations(v[:-1],28)))
        check([(s,k) for s,k,h,l in violations(v,29)]==[(span,4)])
    check(Q('3.230125')**5>Q('3.814')**5*Q('.66')**2)
    check(4/Q('3.876078')**3>Q('3.876078')-Q('3.814'))
    w=tuple(map(int,'2321333213032131321312302031013230210'))
    check(len(w)==37 and sum(i in (1,2) for i in w)==18 and not list(violations(w,37)))
    for c,bridge in enumerate(['22122011301320232','22013223031230203','13123230320111203','23211100213313212']):
        v=w+(c,)
        bad=list(violations(v,38))
        check(min(x[0] for x in bad)>22 and min(x[1] for x in bad)==5)
        print(c,bad)
        p=v+tuple(map(int,bridge))
        check(2*len(p)<=5*sum(i in (1,2) for i in p)<=3*len(p))
        u=p+p
        check(not list(violations(u,22)))
        check(all(len(set(u[i:i+4]))>1 and u[i:i+3]!=(2,2,2) for i in range(len(p))))
        blocks={u[i:i+7] for i in range(len(p))}
        check(all(tuple(3-i for i in b[::-1]) not in blocks for b in blocks))
    check([cost(i) for i in range(3,15)]==[350,350,330,400,420,430,450,460,474,500,512,510])
def main():
    source=root/'base.cpp'
    model=root.parent/'formal/DNA/SantaLucia.lean'
    check(hashlib.sha256(model.read_bytes()).hexdigest()=='1bcb5bdc687735a771ada5ab963d1f5092e819174644ca557f7ae4eed633f789')
    check(hashlib.sha256(source.read_bytes()).hexdigest()=='9586a4bb106a96111fc1a1e4347a8d68c4b8f8a9e3979de3cc51de925c202848')
    witness()
    t=Q(100668,100000)
    check(t**2606>2**25)
    weights=' '.join(str(ceiling(10**6*t**(2*s))) for row in st for s in row)
    with tempfile.TemporaryDirectory() as td:
        r=Path(td)/'test'
        r.mkdir()
        script=r/'verify_r12.py'
        shutil.copyfile(__file__,script)
        for f in (model,source):
            dest=r/f.relative_to(root) if f==source else r.parent/'formal/DNA/SantaLucia.lean'
            dest.parent.mkdir(parents=True,exist_ok=True)
            shutil.copyfile(f,dest)
        for dest in (r/'base.cpp',r.parent/'formal/DNA/SantaLucia.lean'):
            buf=dest.read_bytes()
            dest.write_bytes(bytes([buf[0]^1])+buf[1:])
            check(subprocess.run([sys.executable,'-I','-B',str(script)],stderr=subprocess.DEVNULL).returncode==1)
            dest.write_bytes(buf)
        exe=r/'transfer'
        subprocess.run(['c++','-std=c++17','-O3',str(source),'-o',str(exe)],check=True)
        for args in (['15','40','1000','660','2000'],['17','42','300','4000']):
            result=subprocess.check_output([exe]+args,text=True,input=weights)
            print(result,flush=True)
            rows=result.splitlines()
            if args[0]=='15':
                check(rows[-4]=='M 55 30186793 1016858 141349355')
                check(rows[-3:]==['5488095 35756289 35756289 15 8346919 1000 3876056 3876078',
                                  '5883492 39812628 39812628 15 8346919 660 3230122 3230125',
                                  '1099639 12598053 12598053 15 8346919 2000 5631489 5632158'])
            else:
                check(len(rows)==2)
                for line,a,b in zip(rows,[300,4000],[2494585,8723385]):
                    mn,mx,initial,s,n,tilt,lo,hi=map(int,line.split())
                    check(initial>0 and (s,n,tilt,hi)==(17,98975273,a,b))
    rho=Q('3.114')
    L=Q('30.186793')
    check(L<rho**3 and 2700*t**-1260*Q(141349355,1016858)/L<Q('1.415')**3)
    check(Q(35756289,5488095)<Q('6.52'))
    for k,b in [(40,Q('3.82')),(44,Q('3.86'))]:
        loss=Q('6.52')*b*(28*b**-k/(1-1/b)+Q('1.415')*(rho/b)**k/(1-rho/b))
        check(b+loss<Q('3.876056'))
        check(Q('3.230125')**5<b**5*Q('.66')**2)
        check(Q('5.632158')**5<b**5*2**3)
    old=Q('3.39349964')
    check((Q('2.494585')/old)**10000<Q('.3')**2556)
    check((Q('8.723385')/old)**10000<4**6811)
    check(Q('3.86')>Q('3.857436'))
    print('PASS')
if __name__=='__main__':main()
