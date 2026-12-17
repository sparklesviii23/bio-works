"""Read the published AUCs and bound rank uncertainty under stated class counts."""
from common import *
from geo import grab
from math import ceil,comb,sqrt
import itertools,subprocess,re,shutil,xml.etree.ElementTree as ET
from fractions import Fraction as F

binfile=Path("tmp/qa/auc/dp")
def compile_extrema():
    binfile.parent.mkdir(exist_ok=True,parents=True)
    subprocess.run([shutil.which("c++") or "g++","-std=c++17","-O3","src/auc_extrema.cpp","-o",str(binfile)],check=True)

def read_tables():
    def doc(id):
        return ET.parse(grab(f'https://pmc-oa-opendata.s3.amazonaws.com/PMC{id}.1/PMC{id}.1.xml'))
    t=doc(12428362)
    reply=doc(12785243)
    comment=doc(12785477)
    text=lambda x:" ".join("".join(x.itertext()).split())
    assert 'NTAR = log10' in text(reply.getroot()) and 'DeLong' in text(t.getroot())
    assert 'Clinical Utility' in text(comment.getroot())
    out=[]
    tabs=t.findall(".//table-wrap")
    rows=lambda j:[[text(t) for t in r] for r in tabs[j-1].findall('.//tr')]
    assert [[v.split()[0] for v in row[1:]] for row in rows(1)[-2:]]==[['8','4'],['7','3']]
    for j in (4,5,6):
        group=None
        for row in rows(j):
            if row[0] in ('PAH group','CTEPH group'):group=row[0].split()[0]
            if len(row)<4 or not row[1].startswith('0.'):continue
            u,low,high=[int(v) for v in re.findall(r'0\.(\d{3})',row[1])]
            k=row[0].replace('–','-')
            out.append(dict(study=group,table=j,measure=k,auc_int=u,ci_lo=low/1000,ci_hi=high/1000,p_reported=row[2]))
    assert len(out)==42
    return pd.DataFrame(out)

def numerators(m,n,k):
    # W doubles the Mann-Whitney numerator. Retain all rounding ties.
    q=2*m*n
    lo=((2*k-1)*q+1999)//2000
    hi=((2*k+1)*q)//2000
    return list(range(lo,hi+1))

def get(m,n,what):
    if not what:return {}
    t=subprocess.run([str(binfile),str(m),str(n)]+list(map(str,sorted(set(what)))),check=True,text=True,capture_output=True)
    answer={}
    for s in t.stdout.splitlines():
        w,k,score,code=s.split()
        w,k,score=map(int,(w,k,score))
        path=[tuple(map(int,v.split(','))) for v in code.split('/')][::-1]
        a=[];b=[]
        for i,(f,g) in enumerate(path):a.extend([i]*f);b.extend([i]*g)
        assert len(a)==m and len(b)==n
        h=1+np.sign(np.subtract.outer(a,b))
        assert h.sum()==w
        assert m*(n-1)*sum(h.sum(1)**2)+n*(m-1)*sum(h.sum(0)**2)==score
        var=F(score-(m+n-2)*w*w,4*m*m*n*n*(m-1)*(n-1))
        assert var>=0 and np.isclose(float(var),h.mean(1).var(ddof=1)/(4*m)+h.mean(0).var(ddof=1)/(4*n),atol=1e-14)
        answer[(w,k)]=(var,code,score)
    assert len(answer)==2*len(set(what))
    return answer

def brute(m,n):
    # Enumerate all total preorders by ordered blocks, including single-class ties.
    out={}
    def append(a,b,s,c):
        if a==m and b==n:
            r=out.setdefault(s,[c,c,0]);r[0]=min(r[0],c);r[1]=max(r[1],c);r[2]+=1
            return
        for f,g in itertools.product(range(m-a+1),range(n-b+1)):
            if f+g==0:continue
            x,y=2*b+g,2*(m-a)-f
            append(a+f,b+g,s+f*x,c+m*(n-1)*f*x*x+n*(m-1)*g*y*y)
    append(0,0,0,0)
    ex=get(m,n,range(2*m*n+1))
    assert len(out)==2*m*n+1 and all(ex[(w,k)][2]==r[k] for w,r in out.items() for k in (0,1))
    return dict(m=m,n=n,orders=sum(i[2] for i in out.values()),area_values=len(out),agreed_extremes=len(ex))

def permutation(m,n):
    # Exact null for continuous exchangeable ranks. Insertion of the final unit.
    a=[[None]*(n+1) for _ in range(m+1)]
    for i in range(m+1):
        for j in range(n+1):
            if i*j==0:a[i][j]=np.array([1],dtype=object)
            else:
                q=np.zeros(i*j+1,dtype=object)
                q[j:]+=a[i-1][j]
                q[:-i]+=a[i][j-1]
                a[i][j]=q
    v=a[m][n]
    assert sum(v)==comb(m+n,m) and np.array_equal(v,v[::-1])
    return np.array([float(min(F(2*k,comb(m+n,m)),1)) for k in np.cumsum(v[::-1])[::-1]])

def audit():
    data=read_tables()
    compile_extrema()
    save([brute(i,j) for i in range(2,5) for j in range(2,5)],'rank_dp_test')
    classes=[]
    for group,total,hospital,late,stay in [('PAH',148,8,7,61),('CTEPH',127,4,3,58)]:
        classes.extend([(4,group,'all',stay,total-stay),(5,group,'all',hospital,total-hospital),
                        (6,group,'all',late,total-late),(6,group,'survive admission',late,total-hospital-late)])
    classes.extend([(6,'CTEPH','one absent',3,123),(6,'CTEPH','all deaths',7,120)])
    rows=[];paths=[]
    for table,group,rule,m,n in classes:
        t=data[(data.study==group)&(data.table==table)]
        allowed={q:numerators(m,n,q) for q in t.auc_int}
        sol=get(m,n,sum(allowed.values(),[])) if m<=10 else {}
        dist=permutation(m,n) if m<=10 else None
        for z in t.itertuples(index=False):
            u=z.auc_int
            w=allowed[u]
            rec=dict(study=group,table=table,population=rule,m=m,n=n,measure=z.measure,reported=u/1000,
                     reported_lo=z.ci_lo,reported_hi=z.ci_hi,reported_p=z.p_reported,
                     compatible=len(w)>0,numerators=" ".join(map(str,w)),untied=sum(j%2==0 for j in w))
            if w and sol:
                lo=[];hi=[];null=[];pvals=[]
                for j in w:
                    for side in range(2):
                        v,path,score=sol[(j,side)]
                        se=sqrt(v)
                        (lo if not side else hi).append(se)
                        a=j/(2*m*n)
                        p=2*stats.norm.sf(abs(a-.5)/se)
                        pvals.append(p)
                        paths.append(dict(study=group,table=table,measure=z.measure,population=rule,cases=m,others=n,W=j,
                             direction=['minimum','maximum'][side],variance=str(v),auc=a,se=se,nominal_p=p,path_descending=path))
                    if j%2==0:null.append(dist[j//2])
                rec.update(min_se=min(lo),max_se=max(hi),min_normal_p=min(pvals),max_normal_p=max(pvals),
                           min_untied_permutation=min(null) if null else np.nan,max_untied_permutation=max(null) if null else np.nan)
            rows.append(rec)
    save(rows,"ratio_grid")
    save(paths,"ratio_variance")
    feasible=[]
    for m in (3,4,7):
        t=data[(data.study=="CTEPH")&(data.table==6)]
        for n in range(2,128-m):
            w=[numerators(m,n,int(q)) for q in t.auc_int]
            feasible.append(dict(m=m,n=n,total=n+m,compatible=sum(bool(x) for x in w),
                   all_without_ties=sum(any(i%2==0 for i in x) for x in w)))
    save(feasible,"ratio_denominators")

if __name__=="__main__":audit()
