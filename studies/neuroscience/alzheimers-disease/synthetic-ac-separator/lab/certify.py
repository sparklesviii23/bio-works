"""Second, discrete optimality check from the discovery arrays, with independent counting."""
import os,subprocess,shutil,itertools
from io import StringIO
from .optimality import *
from math import comb

def compile_search():
    source=ROOT/'tools/day_search.cpp'
    target=ROOT/'.tmp/search'
    compiler=os.environ.get('CXX') or shutil.which('c++') or shutil.which('clang++')
    if not compiler:raise FileNotFoundError('A C++17 compiler is required for discrete certification.')
    env=dict(os.environ,CLANG_MODULE_CACHE_PATH=str(ROOT/'.tmp/clang'))
    subprocess.run([compiler,'-O3','-std=c++17',str(source),'-o',str(target)],env=env,check=True)
    return target

def count(t,k=8):
    # Independent integer count by the last selected point in a sequence.
    eligible=[int(v) for v in t]
    z=[1]*len(t)
    for _ in range(k-1):
        z=[sum(m for s,m in zip(eligible,z) if s<=v-3) for v in eligible]
    return sum(z)

def solve_dates(t,base,b,K,initial=0,steps=42):
    m=len(t)
    assert m<=192 and np.all(np.diff(t)>0)
    assert K.shape==(2*m,2*m) and np.allclose(K,K.T)
    mineig=float(eigvalsh(K,subset_by_index=[0,0])[0])
    split=mineig*.99
    assert split>1.e-6
    # Positive diagonal margin independently checked by Cholesky.
    np.linalg.cholesky(K-np.eye(len(K))*split)
    seed=StringIO()
    print(m,base,initial,split,0,file=seed)
    print(*[0]*8,file=seed)
    print(*t,file=seed);print(*b,file=seed)
    np.savetxt(seed,K,fmt='%.17g')
    p=subprocess.run([str(ROOT/'.tmp/search'),'30000000',str(steps)],input=seed.getvalue(),
                     text=True,capture_output=True,check=True,timeout=3000)
    top,solution,stops=p.stdout.strip().splitlines()
    best,upper,nodes,seen,complete,pruned,total=top.split()
    assert int(complete)==1 and int(total)==int(pruned)+int(seen)==count(t)
    v=float(best)
    dates=sorted(map(int,solution.split()))
    if v>initial:
        assert min(np.diff(dates))>=3 and len(dates)==8 and all(x in t for x in dates)
        cols=np.flatnonzero(np.isin(t,dates))
        direct=base+score(K,b,cols)
        assert abs(v-direct)<1.e-10
    else:dates=[]
    return dict(boundary_d=np.sqrt(initial),attained_d=np.sqrt(v) if dates else '',
                witness=' '.join(map(str,dates)),squared_bound=max(v,float(upper)),min_eig=mineig,split=split,
                node_count=int(nodes),evaluated=int(seen),pruned=int(pruned),total=int(total),terminal_counts=stops)

def controls():
    out=[]
    for seed in range(7):
        gen=rng(8810,seed)
        t=np.sort(gen.choice(55,15,replace=False))
        if count(t)==0:t=np.arange(len(t))*3
        U=gen.normal(size=(2*len(t),3+seed))
        K=U@U.T/(3+seed)+np.diag(gen.uniform(.2,1.2,size=len(U)))
        b=gen.normal(size=len(U))
        v=solve_dates(t,.03,b,K,steps=10+seed)
        brute=[.03+score(K,b,np.asarray(z)) for z in itertools.combinations(range(len(t)),8)
               if min(np.diff(t[list(z)]))>=3]
        assert len(brute)==v['total'] and abs(max(brute)-v['squared_bound'])<1.e-10
        out.append(dict(seed=seed,brute_candidates=len(brute),brute_max=max(brute),**v))
    write_csv('discrete_checks',out)

def run():
    compile_search();controls()
    items=[]
    best=read_json('designs')['D4']
    p=people(DISC,91,Scenario())
    for name in [best['waveform']]+[s for s in PROGRAMS if s!=best['waveform']]:
        e=exposure(p,plan(name),Scenario())
        m=Theory.from_sample(assemble(response(e,90.),panels(e,dates(name),'D4')))
        data=reduce_design(m)
        first=len(items)==0
        # The first search starts at zero. Every other family faces a slightly
        # LOWER benchmark to leave a numerical buffer for the comparison.
        target=0. if first else (best['worst_d']-1.e-4)**2
        row=solve_dates(*data,initial=target)
        if first:
            assert abs(float(row['attained_d'])-best['worst_d'])<1.e-9
            a=sorted([DAY0,-16,0,plan(name).end]+list(map(int,row['witness'].split())))
            assert a==best['days']
            idx=np.flatnonzero(np.isin(m.days,a)).tolist()
            distances=np.array([design_d(Theory.from_sample(assemble(response(e,h),
                     panels(e,dates(name),'D4'))).select(idx),SENSOR) for h in HS])
            assert abs(distances.min()-float(row['attained_d']))<1.e-10
            assert np.unravel_index(distances.argmin(),distances.shape)==(4,1)
        else:
            assert not row['witness'] and row['squared_bound']<=target+1.e-12
        print(name,'search covered',row['total'],'options',row['witness'],flush=True)
        items.append(dict(waveform=name,**row))
    write_csv('discrete_search',items)

if __name__=='__main__':run()
