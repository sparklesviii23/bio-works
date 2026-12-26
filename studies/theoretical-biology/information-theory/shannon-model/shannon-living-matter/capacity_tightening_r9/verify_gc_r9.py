"""Exact pressure and GC comparisons. Pomirleanu Vlad-Andrei."""
from pathlib import Path
from fractions import Fraction as Q
import hashlib, subprocess, tempfile
from verify_all_certificates_r9 import ROOT, LEAN, DIGESTS

def check(ok):
    if not ok: raise ValueError('GC certificate check failed')

def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def main():
    source=ROOT/'certificates/core.cpp'
    check(digest(source)==DIGESTS['core.cpp'])
    check(digest(ROOT.parent/'formal/DNA/SantaLucia.lean')==LEAN)
    with tempfile.TemporaryDirectory() as d:
        exe=Path(d)/'gc'
        subprocess.run(['c++','-std=c++17','-O3',str(source),'-o',str(exe)],check=True)
        def row(mode,a):
            data=[mode]+[1000000,10000*a,10000*a,1000000]*4
            ans=subprocess.check_output([exe],text=True,input=' '.join(map(str,data)))
            lo,hi,m,M=map(int,ans.split())
            check(0<m<=M and 0<lo<=hi)
            return lo,hi
        for a,h,k in ((37,2653945,247),(400,8882216,695)):
            check(row(0,a)[1]==h)
            check(Q(h,3393449)**1000<Q(a,100)**k)
        for a,b,c,l,v,u,i,j in [(60,59,61,3105035,3085672,3124397,372,377),
                                  (235,210,250,6135971,5734240,6376828,601,630)]:
            check(row(1,a)[0]==l and row(1,b)[1]==v and row(1,c)[1]==u)
            check(Q(l,v)**1000>Q(a,b)**i and Q(l,u)**1000>Q(a,c)**j)
            check(Q(l,3500000)**1000>Q(a,100)**(i if a<100 else j))
    print('[EXACT BOUND] Every maximizing GC frequency lies strictly between 0.247 and 0.695.')
    print('[EXACT BOUND] Both span-13 exceptional growth factors exceed 3.5.')

if __name__=='__main__':main()
