"""[IN-SILICO SIMULATION] Extra checks on geometry, selection and design precision."""
import numpy as np
import pandas as pd
from scipy.stats import nct, t
from model import (H,DATA,OUT,save,fit,C,A,EA,EC,P,FORMS,endpoint)

def geometry():
    delta=pd.read_csv(DATA/'structure.csv').set_index('insert').loc['E3','length']
    main=fit(H[0]);rows=[]
    # Counterfactual intrachain contact, not a reconstruction of a kinase structure.
    for site,anchors in [(18,[179,216,247]),(29,[243,320,400])]:
        for anchor in anchors:
            for nu in [.5,.6]:
                L=anchor-site
                s=(1-delta/L)**(3*nu)
                res=fit(H[0],fixed=s)
                residual=fit('gate_sorting',fixed=s)
                rows.append(dict(site=site,anchor=anchor,exponent=nu,spacing_1N=L-delta,spacing_2N=L,
                    contact_ratio=s,rss=res['rss'],delta=res['rss']-main['rss'],
                    predicted_gap=res['loss'][4]-res['loss'][5],
                    delta_with_sort=residual['rss']-fit('gate_sorting')['rss']))
    save('geometry',rows)
    # Molecular counterexample with finite enzyme saturation.
    # A reduced access ratio s maps to y-response ratio s(1+z)/(1+sz).
    rows=[]
    for z in [.01,.1,1,10,100]:
        s=main['s']
        sa=s/(1+z*(1-s))
        rows.append(dict(saturation=z,needed_access=sa,achieved=sa*(1+z)/(1+sa*z)))
    save('saturation',rows)

def baseline():
    # Allow KO a separate mean. The KO-only parameter has zero residual and costs one parameter.
    rows=[]
    holdout_rows=[]
    for scope,n in [('all',8),('separate_KO',7)]:
        for h in [H[0],'H4_noise','H4_baseline','H4_unbounded']:
            idx=np.arange(n)
            r=fit(h,idx=idx)
            cost=r['params']+int(n==7)
            held=[]
            for j in range(7):
                rr=fit(h,idx=idx[idx!=j])
                held.append(rr['loss'][j]-C[j]+A[j])
                holdout_rows.append(dict(scope=scope,model=h,form=FORMS[j],predicted=rr['loss'][j],error=held[-1]))
            rows.append(dict(scope=scope,model=h,rss=r['rss'],k=r['k'],params=cost,
                             cv7=np.sqrt(np.mean(np.square(held))),cv6=np.sqrt(np.mean(np.square(held[:6]))),gap=r['loss'][4]-r['loss'][5]))
    save('background',rows)
    save('background_holdouts',holdout_rows)
    # Check slope sensitivity via grid, including negative slopes of exposed vs baseline.
    def score(b,ix):
        var=(1-b)**2*EC[ix]**2+EA[ix]**2
        y=C[ix]-A[ix]-b*(C[ix]-58)
        g=np.average(y,weights=1/var)
        return np.sum((y-g)**2/var)
    save('baseline_grid',[dict(slope=b,all=score(b,slice(8)),separate_KO=score(b,slice(7)))
                          for b in np.linspace(-4,5,901)])
    checks=[]
    # Another error model, treating estimated group errors as t-distributed,
    # simulates a common-loss null with new SEM estimates from four replicates.
    rng=np.random.default_rng(591)
    n=100000
    z=rng.normal(size=(n,6))*np.hypot(EA[:6],EC[:6])
    ve=(rng.chisquare(3,size=z.shape)*EA[:6]**2+rng.chisquare(3,size=z.shape)*EC[:6]**2)/3
    i,j=np.triu_indices(6,1)
    ref=((C[4]-A[4])-(C[5]-A[5]))/np.sqrt((EA[4:6]**2+EC[4:6]**2).sum())
    scores=np.abs(z[:,i]-z[:,j])/np.sqrt(ve[:,i]+ve[:,j])
    checks.append(dict(trials=n,fixed_pair=np.mean(scores[:,-1]>=ref),any_pair=np.mean(scores.max(1)>=ref)))
    save('selection_small_n',checks)

def precision():
    rows=[]
    for sd in [6,10,15]:
        for effect in [5,8,12]:
            for n in range(3,500):
                critical=t.ppf(.975,n-1)
                shift=effect*np.sqrt(n)/sd
                power=nct.sf(critical,n-1,shift)+nct.cdf(-critical,n-1,shift)
                if power>=.90:
                    rows.append(dict(block_sd_pp=sd,target_pp=effect,independent_blocks=n,power=power))
                    break
    save('precision',rows)

def rescue_test():
    r=fit(H[0])
    rows=[]
    # Fix activity at 60%, retain measured basal gate, and distinguish trigger restoration
    # from complete gap closure.
    for h in H+['H4_baseline']:
        for mediator in ['none','access','coupling','residence']:
            for gate_equal in [False,True]:
                ratio=1 if h.endswith(mediator) else r['s']
                x1=endpoint(r['k'])
                x2=endpoint(r['k']*ratio*(1 if gate_equal else P[5]/P[4]))
                gap=(60-r['g'])*(x1-x2) if h in H else 0
                rows.append(dict(model=h,restored=mediator,match_basal_gate=gate_equal,gap_pp=gap))
    save('rescue_test',rows)

def double_holdout():
    rows=[]
    for scope,idx in [('all',[0,1,2,3,6,7]),('separate_KO',[0,1,2,3,6])]:
        for h in H+['shared','gate_sorting','H4_noise','H4_baseline']:
            r=fit(h,idx=idx)
            rows.append(dict(scope=scope,model=h,ratio=r['s'],predicted_1N4R=r['loss'][4],
                             predicted_2N4R=r['loss'][5],gap=r['loss'][4]-r['loss'][5]))
    save('double_holdout',rows)

def common_link():
    # Deliberately stringent cross-disease extrapolation, no disease-specific calibration.
    f=pd.read_csv(OUT/'brain_effects.csv')
    f=f.query("area=='BA46' and anchor=='Frontal_Cortex_BA9' and case=='exchange' and q==0.2")
    risk=pd.read_csv(OUT/'risk_bridge.csv')
    y=risk.log_OR.to_numpy()
    se=risk.log_SE.to_numpy()
    rows=[]
    for _,v in f.iterrows():
        d=v.one_copy_pp
        ad=max(y[0]/d,0.) if d<0 else 0.
        b=max(0.,np.average(y,weights=1/se**2)/d) if d<0 else 0.
        rows.append(dict(model=v.model,shift=d,through_AD_slope=(ad if d<0 else np.nan),
                         extrapolated_OR=np.exp(ad*d),shared_slope=(b if d<0 else np.nan),
                         common_OR=np.exp(b*d),score=np.sum(((y-b*d)/se)**2)))
    save('shared_link',rows)

def run():
    double_holdout()
    common_link()
    geometry()
    baseline()
    precision()
    rescue_test()

if __name__=='__main__':
    run()
