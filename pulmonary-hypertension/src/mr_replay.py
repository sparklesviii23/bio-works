"""Recompute the archived ratio statistics. Bound a direct pathway in outcome units."""
from common import PR, np, pd, stats, save, bh
from scipy.optimize import brentq

def union_interval(x, y, sx, sy, bias, maxcorr):
    """Union of 95% normal confidence sets for |direct|<=bias and |correlation|<=maxcorr."""
    z = stats.norm.ppf(.975)
    assert 0 <= maxcorr <= 1 and bias >= 0 and sx > 0 and sy > 0
    if abs(x) <= z*sx:
        return np.nan, np.nan
    # Change variable to t = sign(x) * theta so the exposure coefficient is positive.
    def width(t):
        return bias + z*np.hypot(sy + maxcorr*sx*abs(t), np.sqrt(1-maxcorr**2)*sx*t)
    radius = 1 + (abs(y) + bias + z*sy)/(abs(x) - z*sx)
    roots = [np.sign(x)*brentq(lambda t: t*abs(x) - y + sign*width(t), -radius, radius) for sign in (-1, 1)]
    for t in roots:
        lhs = abs(y-x*t)
        rhs = bias + z*np.sqrt(sy*sy + t*t*sx*sx + 2*abs(t)*maxcorr*sx*sy)
        assert np.isclose(lhs,rhs,rtol=1.e-7,atol=1.e-11)
    return sorted(roots)

def replay():
    base = PR/'p3/results'
    raw = pd.read_csv(base/'mr.csv')
    instruments = pd.read_csv(base/'instruments.csv')
    extra = instruments.tissue.isin(['Lung','Artery_Aorta'])
    n1 = 10*extra.sum()
    n2 = 2*extra.sum()+12*(~extra).sum()
    assert (n1,n2)==(340,596)
    x = raw[['gene','tissue','outcome','primary','variant','status']].copy()
    x['ratio'] = raw.by/raw.bx
    x['se_conditional'] = (raw.sy/raw.bx).abs()
    x['p_ratio'] = 2*stats.norm.sf(abs(raw.by/raw.sy))
    x['q_recomputed'] = np.nan
    for primary, size in [(True,n1),(False,n2)]:
        ix = x.primary==primary
        n = ix.sum()
        x.loc[ix,'q_recomputed'] = bh(np.r_[x.loc[ix,'p_ratio'].fillna(1),np.ones(size-n)])[:n]
        x.loc[ix,'tests'] = size
    assert x.ratio.notna().sum()==110 and len(x)==120
    for new, old in [('ratio','beta'),('se_conditional','se'),('p_ratio','p'),('q_recomputed','q')]:
        assert np.allclose(x[new],raw[old],equal_nan=True,rtol=1.e-6,atol=1.e-15),new
    save(x,'mr_replay')
    rows=[]
    for r in raw.loc[raw.primary & raw.p.notna()].itertuples():
        critical = max(abs(r.by)-stats.norm.ppf(.975)*r.sy,0)
        for rho in [0,.5,1.]:
            for frac in [0,.25,.5,.75,1.]:
                delta=frac*abs(r.by)
                lo,hi=union_interval(r.bx,r.by,r.sx,r.sy,delta,rho)
                if np.isfinite(lo):
                    assert (lo<=0<=hi) == (delta>=critical)
                rows.append(dict(gene=r.gene,tissue=r.tissue,outcome=r.outcome,max_abs_corr=rho,max_abs_direct=delta,direct_fraction=frac,min_abs_direct_for_zero=critical,min_fraction_for_zero=critical/abs(r.by) if r.by else 0,ratio=r.by/r.bx,low=lo,high=hi))
    d=pd.DataFrame(rows)
    for _,p in d.groupby(['gene','tissue','outcome','max_abs_corr']):
        if p.low.notna().any():
            assert p.low.is_monotonic_decreasing and p.high.is_monotonic_increasing
    save(d,'mr_sensitivity')
if __name__=='__main__':
    replay()
