"""Sharp maximum independence order when the common marginal is unknown."""
from independence import Q, dot, problem, tableau, comb, Path, json
from sys import argv

if not __debug__: raise RuntimeError('Assertions required')
# (largest feasible order, one realizing marginal)
cases={'exact': (3,Q(21,32)), 'box': (8,Q(87,128))}

def instance(mode,r,p):
    A,b,obj=problem(r,mode)
    b[:r+1]=[comb(20,j)*p**j for j in range(r+1)]
    for v,l in ([(Q('.165'),0)] if mode=='exact' else [(Q('.13947'),-1),(Q('.19305'),1)]):
        row=obj.copy()+[0]*(len(A[0])-len(obj))
        if l:
            for a in A: a.append(0)
            row.append(l)
        A.append(row);b.append(v)
    return A,b

def bernstein(r,b,y,l,u):
    # Polynomial b(p)^T y on the interval l <= p <= u.
    poly=[y[j]*comb(20,j) for j in range(r+1)]
    poly[0]+=dot(y[r+1:],b[r+1:])
    power=[sum(poly[j]*comb(j,i)*l**(j-i)*(u-l)**i for j in range(i,r+1)) for i in range(r+1)]
    return [sum(power[j]*Q(comb(k,j),comb(r,j)) for j in range(k+1)) for k in range(r+1)]

def generate(mode):
    r,p=cases[mode]
    A,b=instance(mode,r,p)
    solve,_=tableau(A,b)
    x,_=solve([0]*len(A[0]))
    r+=1
    cells=[]
    def cover(l,u):
        assert u-l>Q(1,2**40)
        mid=(l+u)/2
        A,b=instance(mode,r,mid)
        solve,y=tableau(A,b)
        assert solve is None
        if max(bernstein(r,b,y,l,u))<0:
            cells.append(list(map(str,[l,u]+y)))
        else:
            cover(l,mid);cover(mid,u)
    cover(Q(0),Q(1))
    return {'law':list(map(str,x)),'exclusions':cells}

def verify(mode,data):
    r,p=cases[mode]
    A,b=instance(mode,r,p)
    x=list(map(Q,data['law']))
    assert min(x)>=0 and [dot(row,x) for row in A]==b
    print(mode, 'r =', r, 'at marginal',p, 'tails',float(sum(x[12:21])),float(sum(x[17:21])))
    r+=1
    A,b=instance(mode,r,Q(0))
    endpoint=Q(0)
    for cell in data['exclusions']:
        l,u,*y=map(Q,cell)
        assert l==endpoint and l<u and len(y)==len(b)
        assert min(dot(y,col) for col in zip(*A))>=0
        assert max(bernstein(r,b,y,l,u))<0
        endpoint=u
    assert endpoint==1
    print('excluded order',r,'on all of [0,1] with',len(data['exclusions']),'intervals')

if __name__=='__main__':
    path=Path(__file__).with_name('marginal.json')
    if '--generate' in argv:
        path.write_text(json.dumps({mode:generate(mode) for mode in cases},indent=1)+'\n')
    data=json.loads(path.read_text())
    for mode in cases:verify(mode,data[mode])
