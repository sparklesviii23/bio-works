"""Clock gaps and a test over the full range of nonnegative offsets."""
from common_flow import np,pd,save,records,frac,F,solve,decide,gaps,tryfit
from flow_finite import finite
from scgdata import times,clockseconds
import hashlib
from pathlib import Path

def plan():
    assert hashlib.sha256(Path('paper/plans/offset.tex').read_bytes()).hexdigest()=="04832d12c9ae351ffd7cb89d4514c709e76874b978734bef7dcca612738e5f31"

def clocks():
    out=[]
    for phase in ["BL","VI"]:
        keys=["PA_"+phase,"PCW_"+phase]
        marks=[[v[k]["datetime"]for k in keys]for v in times().values()]
        stamped=[(a,b)for a,b in marks if a and b]
        assert all(x.count(":")==y.count(":")==2 for x,y in stamped)
        seconds=np.array([clockseconds(y)-clockseconds(x)for x,y in stamped])
        assert max(abs(seconds))<3600
        for t in (20,30,60,120,300):
            out.append(dict(phase=phase,records=len(marks),both=len(stamped),wedge_later=(seconds>0).sum(),
                            median_abs_seconds=np.median(abs(seconds)),max_abs_seconds=max(abs(seconds)),
                            min_abs_seconds=min(abs(seconds)),threshold=t,within=(abs(seconds)<=t).sum(),
                            overlap_of_20s_windows=(abs(seconds)<20).sum()))
    save(out,"site_clocks")

def baseline(Y,w):
    y=[frac(t)-frac(w) for t in Y]
    H=4*sum(y)/len(y)
    state=decide(Y,w,2,4,.5)[0]
    if state=="feasible":return True
    assert H>0
    mode=solve(y,H)[0]
    assert mode in ('excluded','cap','fit')
    return mode=='fit'

def free(Y):
    y=list(map(frac,Y))
    H=4*sum(y)/len(y)
    st=decide(Y,0.,2,4,.5)[0]
    if st=='feasible':return 'one',0,None
    state,k,_,count,err=solve(y,H)
    if state in ("excluded","cap"):return 'excluded',k,None
    if state=='unresolved':return 'unresolved',k,None
    assert state=='fit' and err<=2
    G=gaps(y,H)
    if not G:return "independent",k,None
    for mean in (True,False):
        info,_,_=tryfit(y,H,G,mean,budget=180)
        if info and info["error"]<=2:return ('two with mean' if mean else 'two'),k,info['error']
    info=finite(y,H,G)
    if info and info["error"]<=2:return 'finite with mean',k,info['error']
    return 'independent',k,None

def run():
    plan()
    clocks()
    out=[]
    for j,(pop,Y,w) in enumerate(records()):
        assert w>=0
        good=baseline(Y,w)
        if good:state,k,err='original',0,None
        else:state,k,err=free(Y)
        print(j,pop,state,k,flush=True)
        out.append(dict(group=pop,answer=state,gaps=k,error=err))
    z=pd.DataFrame(out)
    assert len(out)==47 and z.answer.eq("original").sum()==30
    save(z.groupby(["group","answer"],as_index=False).agg(n=("group","size"),checked=("gaps","sum"),largest_error=("error","max")),"site_offset")

if __name__=="__main__":
    run()
