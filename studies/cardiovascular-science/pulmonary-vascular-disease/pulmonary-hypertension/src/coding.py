"""Finite population audit of nested administrative phenotypes from PMCID PMC8129727."""
from common import *
from math import comb
from fractions import Fraction as F

# Tables 4 and 5. Eligible positives, sensitivity, specificity, PPV, NPV in percent.
raw={
 "VA":[(12012,None,None,16,None),(3116,84,80,30,96),(1837,68.4,91.1,48,96),
        (690,44.2,97,52,96),(2151,86.4,91.5,58,98),(1081,77.6,97.1,70,98)],
 "BMC":[(503,None,None,36,None),(188,86,80.7,62,96),(186,68.7,78.2,60,84),
         (61,56.3,96.2,74,92),(235,92,82.9,78,94),(130,78.9,95,86,92)]}
labels=['base','R','A','RA','T','RT']

def first(n,predicate):
    l,r=-1,n+1
    while r-l>1:
        m=(l+r)//2
        if predicate(m):r=m
        else:l=m
    assert 0<=r<=n and predicate(r) and (r==0 or not predicate(r-1))
    return r

def exact(N,k,d=50):
    # Simultaneous 95% or greater coverage across the 22 margins of both sites.
    alpha=F(1,20*22*2)
    den=comb(N,d)
    def lower(x):
        return first(N,lambda t:sum(comb(t,i)*comb(N-t,d-i) for i in range(x,d+1))*alpha.denominator>=den)
    return lower(k),N-lower(d-k)

def audit(site,alternative=False):
    N=raw[site][0][0]
    out=[]
    margins=[]
    limits={}
    for label,(n,spec_s,spec_c,p,q) in zip(labels,raw[site]):
        if label=="R" and alternative:q=98 if site=='VA' else 94
        assert p%2==0
        pos=exact(n,p//2)
        margins.append(dict(site=site,rule=label,side='positive',N=n,sample=50,events=p//2,lo=pos[0],hi=pos[1]))
        neg=(0,0)
        if q is not None:
            assert q%2==0
            neg=exact(N-n,(100-q)//2)
            margins.append(dict(site=site,rule=label,side='negative',N=N-n,sample=50,events=(100-q)//2,lo=neg[0],hi=neg[1]))
            t=n*p/100
            f=(N-n)*(100-q)/100
            s=t/(t+f)
            c=(N-n-f)/(N-t-f)
            tn=N-n-round(f)
            out.append(dict(site=site,rule=label,baseline=N,selected=n,ppv=p,npv=q,reported_sensitivity=spec_s,
                         reported_specificity=spec_c,weighted_sensitivity=100*s,weighted_specificity=100*c,
                         rounded_sensitivity=100*round(t)/(round(t)+round(f)),rounded_specificity=100*tn/(N-round(t)-round(f)),
                         implied_total=t+f,implied_prevalence=(t+f)/N,
                         unweighted_sensitivity=p/(p+100-q),unweighted_specificity=q/(q+100-p)))
        limits[label]=(n,pos,neg)
    return out,margins,limits

def bounds(q,n,k):
    total,(l,h),(a,b)=q
    return max(0,l,k-b),min(total,h,k-a)

def check_witness(site,g,k,u,v,which):
    # Construct one joint binary table. R denotes a procedure code.
    N=g['base'][0]
    R=g['R'][0]
    cells=[]
    for r in [1,0]:
        n=R if r else N-R
        cases=u if r else k-u
        count={}
        for tag in "AT":
            sz=g["R"+tag][0]
            other=g[tag][0]-sz
            low,high=bounds(g[tag],N,k)
            joint_min,joint_max=bounds(g["R"+tag],N,k)
            outside_lo=max(0,k-u-(N-R-other))
            outside_hi=min(k-u,other)
            x=max(joint_min,u-(R-sz),low-outside_hi) if tag=="A" else v
            y=max(outside_lo,low-x)
            assert joint_min<=x<=joint_max and outside_lo<=y<=outside_hi and low<=x+y<=high
            count[tag]=(x if r else y,sz if r else other)
        for case in [1,0]:
            total=cases if case else n-cases
            a,b=[j[0] if case else j[1]-j[0] for j in count.values()]
            both=max(0,a+b-total)
            z={(1,1):both,(1,0):a-both,(0,1):b-both,(0,0):total-a-b+both}
            assert min(z.values())>=0
            for (A,T),m in z.items():
                cells.append(dict(site=site,endpoint=which,R=r,A=A,T=T,case=case,count=int(m)))
    assert sum(c['count'] for c in cells)==N
    for tag in labels:
        def take(d):return tag=='base' or all(d[letter] for letter in tag)
        n,(lo,hi),(a,b)=g[tag]
        assert sum(d["count"] for d in cells if take(d))==n
        x=sum(d["count"] for d in cells if d['case'] and take(d))
        assert lo<=x<=hi and a<=k-x<=b
    return cells

def limits(site,g):
    N=g['base'][0];r=g['R'][0];v=g['RT'][0]
    # For each K and each true count H in R, the A and T branches decouple.
    records={}
    support=[]
    for k in range(g['base'][1][0],g['base'][1][1]+1):
        a,b=bounds(g['R'],N,k)
        if a>b:continue
        h=np.arange(a,b+1)
        good=np.ones(len(h),bool)
        for t in 'AT':
            l,u=bounds(g[t],N,k)
            i,j=bounds(g['R'+t],N,k)
            z=g['R'+t][0]
            tail=g[t][0]-z
            outside_possible=np.minimum(k-h,tail)
            outside_required=np.maximum(k-h-(N-r-tail),0)
            lo=np.maximum(np.maximum(h-(r-z),i),l-outside_possible)
            hi=np.minimum(np.minimum(h,j),u-outside_required)
            good&=(lo<=hi)&(l<=u)&(outside_possible>=outside_required)
        if not good.any():continue
        support.append((k,int(good.sum()),int((hi[good]-lo[good]+1).sum())))
        for take in [0,1]:
            H=h[good]
            V=(lo if not take else hi)[good]
            assert min(H)>0
            formulas={'prevalence':0*H+k/N,'R_sensitivity':H/k,'RT_sensitivity':V/k,
                      'RT_specificity':1-(v-V)/(N-k),'RT_ppv':V/v,'RT_npv':1-(k-V)/(N-v),
                      'sensitivity_loss':(H-V)/k,'fraction_R_cases_removed':(H-V)/H,'precision_gain':V/v-H/r}
            for what,y in formulas.items():
                for direction,i in [('lower',y.argmin()),('upper',y.argmax())]:
                    val=y[i]
                    key=(what,direction)
                    old=records.get(key)
                    if old is None or (val<old[0] if direction=='lower' else val>old[0]):
                        records[key]=(val,k,int(H[i]),int(V[i]))
    rows=[];examples=[]
    assert len(records)==18
    for (name,side),(val,k,h,z) in records.items():
        rows.append(dict(site=site,quantity=name,direction=side,bound=val,all_cases=k,R_cases=h,RT_cases=z))
        examples.extend(check_witness(site,g,k,h,z,name+'_'+side))
    return rows,examples,dict(site=site,n_case_counts=len(support),feasible_K_H=sum(t[1] for t in support),feasible_K_H_Z=sum(t[2] for t in support))

def main():
    report=[];margins=[];bound=[];examples=[];support=[]
    for s in raw:
        for alt in (False,True):
            out,r,g=audit(s,alt)
            a,b,t=limits(s,g)
            for dst,items in [(report,out),(margins,r),(bound,a),(examples,b),(support,[t])]:
                dst.extend(dict(scenario="one chart" if alt else "printed",**item) for item in items)
    save(report,"coding_recalculation")
    save(margins,"coding_margins")
    save(bound,"coding_limits")
    save(examples,"coding_examples")
    save(support,"coding_feasible")
if __name__=="__main__":main()
