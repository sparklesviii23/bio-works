"""Independent time-period evaluation of the older trial allocation model."""
from trial_screen import screened
from trial_tipping import F,numerator,support
from trial_contrast import trials
from common import np,pd,save
from scipy.special import logsumexp,roots_legendre
import math,itertools

def normal(grid):
    # Integrate the normal density over [-12,12] standard deviations.
    v,w=roots_legendre(grid)
    z=12*v
    p=np.log(w)-z*z/2
    return z,p-logsumexp(p)

def old_slope(b,p):
    ids,x,K,W=support()
    t,L=numerator(x,K)
    t=t/(100*L)
    w=np.log(np.asarray(W,dtype=float))
    rows=p.copy()
    for i,bi in enumerate(b):
        rows[i]-=logsumexp(w+t*bi)
    return rows-logsumexp(rows)

def probs(z,h):
    return np.exp(z+h-logsumexp(z+h))

def conditional(frame,b,post):
    # New trial data have no role in the old posterior.
    d=frame[frame.y0+frame.y1>0]
    counts=[int(q.y0+q.y1) for q in d.itertuples()]
    kmax=int(d.y1.sum())
    allk=[];w=[];pt=[]
    for alloc in itertools.product(*[range(max(0,m-q.n0),1+min(m,q.n1)) for m,q in zip(counts,d.itertuples())]):
        if sum(alloc)!=kmax: continue
        a=math.prod(math.comb(q.n1,k)*math.comb(q.n0,m-k) for q,m,k in zip(d.itertuples(),counts,alloc))
        delta=sum(F(row.dx)*(u-row.y1) for row,u in zip(d.itertuples(),alloc))
        pt.append(delta/100)
        allk.append(alloc);w.append(a)
    assert len(w)>0
    mass=sum(w)
    z=np.log(np.array([v/mass for v in w]))
    t=np.array(list(map(float,pt)))
    scores=t[:,None]*b
    scaled=post-logsumexp(scores+z[:,None],axis=0)
    ratio=logsumexp(scaled+scores,axis=1)
    assert abs(np.sum(np.exp(z+ratio))-1)<1e-10
    ix=pt.index(0)
    gain=float(ratio[ix])
    tail=sum(v for s,v in zip(ratio,w) if s>=gain-1e-11)/mass
    tail_t=sum(v for s,v in zip(pt,w) if s>=0)/mass
    gap=min((abs(r-gain) for r,e in zip(ratio,pt) if e!=0),default=100.)
    assert gap>1e-9
    return dict(informative=len(counts),combinations=len(w),slope_information=len(set(pt))>1,
                n=frame.n0.sum()+frame.n1.sum(),events=sum(counts),active=kmax,
                gain=gain,null_p=tail,score_tail=tail_t,null_probability=w[ix]/mass,model_probability=w[ix]/mass*np.exp(gain))

def lnprob(q,logodds):
    m=q.y1+q.y0
    k=np.arange(max(0,m-q.n0),1+min(m,q.n1))
    w=np.asarray([math.log(math.comb(q.n1,i)*math.comb(q.n0,m-i)) for i in k])
    obs=np.where(k==q.y1)[0].item()
    den=logsumexp(w[None,:]+logodds[:,None]*k,axis=1)
    return w[obs]+logodds*q.y1-den

def train(z,w,slope):
    if slope:
        a=np.repeat(1.5*z,len(w));b=np.tile(.5*z,len(w));p=np.repeat(w,len(w))+np.tile(w,len(w))
    else:a=1.5*z;b=z*0;p=w.copy()
    old=trials()
    old=old[(old.column=='deaths')&(old.y0+old.y1>0)]
    for q in old.itertuples():
        p+=lnprob(q,a+b*(float(F(q.dx))/100+2))
    return a,b,p-logsumexp(p)

def evaluate(fitted,df):
    result=[]
    for q in df.itertuples():
        xp=float(F(q.dx))
        h={}
        for tag,(a,b,lp) in fitted.items():
            val=logsumexp(lp+lnprob(q,a+b*(xp/100+2)))
            h[tag]=np.exp(val)
        result.append(dict(study=q.study,events=q.y0+q.y1,active=q.y1,x=xp,**h,
                            model_gain=np.log(h['slope']/h['common']),vs_equal=np.log(h['slope']/h['equal'])))
    return pd.DataFrame(result)

def frames():
    _,v,df=screened()
    def choose(idx):
        return df.iloc[idx].copy()
    yield 'primary',choose([0,1])
    yield 'add PULSAR',choose([0,1,2])
    yield 'add PULSAR and STELLAR median',choose([0,1,2,3])
    yield 'longer zero counts',choose([0,1,4,5])
    yield 'CADENCE median other PH',choose([10])
    yield 'early disease longer zero counts',choose([11])
    yield 'ZENITH median later deaths',choose([9])
    # Post hoc sensitivity. These standardized ratios are not differences in means.
    for scale in [400,800,1200]:
        for tag,ix in [('without sotatercept',[0,1,6,7,8]),('with sotatercept',[0,1,2,3,6,7,8])]:
            sub=choose(ix)
            for i in (6,7,8):
                sub.at[i,'dx']=str(F(sub.at[i,'dx'])*scale)
            yield f'normalized {scale} {tag}',sub

def analysis(n):
    z,w=normal(n)
    b=.5*z
    post=old_slope(b,w)
    fitted={'common':train(z,w,False),'slope':train(z,w,True),'equal':(np.zeros(1),np.zeros(1),np.zeros(1))}
    rows=[];details=[]
    for tag,frame in frames():
        row=conditional(frame,b,post)
        logscore=evaluate(fitted,frame)
        logscore.insert(0,'comparison',tag)
        details.append(logscore)
        rows.append(dict(comparison=tag,studies=len(frame),**row,
                    individual_gain=logscore.model_gain.sum(),vs_equal=logscore.vs_equal.sum()))
    return pd.DataFrame(rows),pd.concat(details,ignore_index=True)

def main():
    df,detail=analysis(96)
    for n in (192,384,768):
        d,e=analysis(n)
        dx=['model_probability','gain','individual_gain','vs_equal']
        dy=['common','slope','model_gain','vs_equal']
        dif=max(np.max(abs(d[dx].to_numpy()-df[dx].to_numpy())),np.max(abs(e[dy].to_numpy()-detail[dy].to_numpy())))
        print(n,dif,flush=True)
        same=(df.null_p==d.null_p).all()
        df,detail=d,e
        if dif<1e-7 and same:break
    assert same and dif<1e-6
    df['grid']=n;df['max_difference']=dif
    save(df,'trial_external_test');save(detail,'trial_external_score')
    print(df[['comparison','combinations','gain','null_p','individual_gain','vs_equal']].round(5).to_string(index=False))
if __name__=="__main__":
    main()

