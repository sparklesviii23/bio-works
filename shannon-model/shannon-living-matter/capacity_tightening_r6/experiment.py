from fractions import Fraction as Q
from local import st
import subprocess

def rows(exe):
    t=Q(100668,100000)
    for mode,a in [(1,100),(1,75),(1,150),(2,100)]+[(0,i) for i in (60,70,75,80,85,90,95,98)]+[(3,70),(2,75),(2,150)]:
        def weight(i,j):
            w=1 if mode in (1,2) else t**(2*st[i][j])
            if j in (1,2):w*=Q(a,100)**(3 if mode in (0,3) else 1)
            if mode==3 and i in (1,2) and j in (1,2):w*=Q(9,10)**3
            return w
        mat=[-(-weight(i,j)*10**6//1) for i in range(4) for j in range(4)]
        out=subprocess.check_output([exe],input=' '.join(map(str,[mode==1 and 1 or 0]+mat)),text=True)
        yield (mode,a,*map(int,out.split()))
if __name__=='__main__':
    for row in rows('/tmp/a6'):print(*row,flush=True)
