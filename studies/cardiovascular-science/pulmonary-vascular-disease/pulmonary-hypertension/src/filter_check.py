"""Verify the finite filtration bounds from the release. No optimizers or data downloads."""
from fractions import Fraction as R
import csv
from pathlib import Path

def read(name):return list(csv.DictReader(open(Path("results",name+".csv"))))

def sample(case,group):
    # Recover the exact moments of pairs c +/- sqrt(e) without extracting a root.
    M=len(group)
    assert M==6
    D=D2=A=A2=R(0)
    G=[]
    for row in group:
        h=R(row["central_D"]);g=R(row["G"])
        m=int(row["multiplicity"]);e=R(row["paired_squared_change"])
        assert m>0 and (m>=2 or e==0)and 0<=e<h*h and g>0 and h>0
        G.extend([g]*m)
        D+=m*h
        D2+=m*h*h+2*e
        A+=m*h/g
        A2+=(m*h*h+2*e)/(g*g)
    G.sort()
    tol=R(int(case["rounded"]=="True"),200)
    assert len(G)==148 and G[0]==R(case["threshold_low"])
    assert int(case["cap"])==0 or G[-1]<=int(case["cap"])
    for i,c,k in [(37,'63.62',1),(74,'85.1',10),(111,'110.32',1)]:
        assert abs(G[i-1]+G[i]-2*R(c))<=2*k*tol
    for q,r,mu,s in [(D,D2,'51.31','9.75'),(A,A2,'.85','2.36')]:
        assert abs(q/148-R(mu))<=tol
        assert (R(s)-tol)**2<=(r-q*q/148)/147<=(R(s)+tol)**2
    return True

def exclusion(case,group):
    n=148
    radius=R(int(case["rounded"]=="True"),200)
    q1=R('63.62')+radius
    q2=R('85.1')+10*radius
    q3=R('110.32')+radius
    gmax=int(case["cap"])
    assert 2*(q1-2*radius)-q2>=42
    k=int(case['high_ratio_count'])
    edge=R(case["threshold_high"])
    assert edge-R(case["threshold_low"])==R(1,100000)
    assert len(group)==int(case["boxes"])
    cursor=edge
    modes=[]
    witness=[]
    for t in group:
        mode=int(t["mode"])
        modes.append(mode)
        s=R(t['left']);u=R(t['right'])
        if mode==0:
            assert s==cursor and s<u<=q1
            cursor=u
        else:assert s==edge and u==q1
        assert R(t['test'])==edge
        a,b,c=[R(t[w]) for w in ['alpha','beta','gamma']]
        assert a*edge*edge>1 and c>2*(R('.85')+radius)
        def h(g):
            if g is None:return b*b/(4*a)
            return (b*g+c)**2/(4*(a*g*g-1))
        # Verify the tangent majorant by factoring its numerator independently.
        for q in (q1,q2,q3):
            slope=(2*b*(b*q+c)-8*a*q*h(q))/(4*(a*q*q-1))
            ordinate=h(q)-slope*q
            c3=4*a*slope;c0=-4*ordinate-c*c
            c1=-4*slope-2*b*c;c2=4*a*ordinate-b*b
            B=c0/(q*q)
            assert c1==c3*q*q-2*q*B and c2==B-2*c3*q
            assert c3>0 and c3*42+B>=0
        assert b<0 and b*q3+c<0 and b+a*c*q3>0
        # Maximize over all endpoint counts represented by this box.
        heads=[]
        for j in range(37):
            if (j>k)-(j<k)!=mode:continue
            if j<36:
                heads.append(j*h(edge)+(37-j)*h(q1)+max(h(s),h(u)))
            else:heads.append(36*h(edge)+2*h(q1))
        tail=37*h(q2)+37*h(q3)+36*h(gmax or None)
        left=n*max(a*z*z+b*z for z in [R('51.31')-radius,R('51.31')+radius])
        mean=R('.85')+radius
        upper=max(heads)+tail+left+n*mean*(c-mean)+147*(a*(R('9.75')+radius)**2-(R('2.36')-radius)**2)
        assert upper<0
        witness.append(float(-upper))
    assert set(modes)=={-1,0,1}and cursor==q1
    return min(witness)

def run():
    results=[]
    for case in read("ratio_filter"):
        def get(name):
            return [r for r in read(name) if (r['cap'],r['rounded'])==(case['cap'],case['rounded'])]
        assert sample(case,get("ratio_filter_witness"))
        results.append(exclusion(case,get("ratio_filter_checks")))
    assert len(results)==4
    return results

if __name__=="__main__":
    print(run())
