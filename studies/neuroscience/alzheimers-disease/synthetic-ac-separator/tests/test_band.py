"""Interior speed probes, floating-point cross-check and a count replay."""
import numpy as np
from lab import band as b
from lab.biology import response
from lab.config import read_csv

def test_independent_filter_and_curvature_envelope():
    for sc in [b.Scenario(),b.ALL['joint'][0]]:
        e,v=b.setup('D4',sc,128,169730)
        for h in b.HS:
            assert np.max(abs(b.cascade(e,h)-response(e,h).read_sensor()[0]))<5e-7
        r=np.ptp(e.a.astype(float),axis=0)
        for i in [0,5,14,19,26]:
            a,c=b.GRID[i:i+2]
            left,right=b.cascade(e,a),b.cascade(e,c)
            middle=b.cascade(e,np.sqrt(a*c))
            assert np.all(abs(middle-.5*(left+right))<=1.25*r*np.log(c/a)**2/8+1e-12)

def test_coupled_all_window_check():
    with np.load(b.OUT/'band_packets.npz',allow_pickle=False) as data:
        assert data['label']==b.LABEL and np.allclose(data['nodes'],b.GRID)
        assert np.all(np.isin(b.HS,b.GRID)) and len(b.GRID)==28
        assert data['settings'].tolist()==list(b.SETTINGS)
        z=data['totals']
    assert z.shape==(4,4096,33,3)
    results=[b.margins(v,512,b.BOXES['baseline'],b.get_centers()) for v in z]
    for j,k in [(0,997),(1,999)]:
        check=np.stack([r[j][:,:4] for r in results])
        assert (check.min((0,2))>b.BUFFER).sum()==k
    rows=read_csv('band_confirmation')
    assert len(rows)==192
    for r in rows:
        assert int(r['passes'])<=int(r['node_passes'])<=int(r['eligible'])<=int(r['groups'])
        assert int(r['groups'])*int(r['N'])==524288
    q=next(r for r in rows if r['contest']=='ABC' and r['scenario']=='all_windows' and r['N']=='512' and r['box']=='baseline')
    assert int(q['passes'])==997 and .951<float(q['simultaneous_lower'])<.952

def test_interior_values_agree_with_fixed_classification():
    x=b.GRID
    mid=np.sqrt(x[1:]*x[:-1])
    centers=b.get_centers()
    r=b.block(169763,512,np.sort(np.r_[x,mid]))
    for block in r:
        m,_,ok=b.margins(np.concatenate([block[:,:5],block[:,5::2]],1),128,b.BOXES['baseline'],centers)
        _,d=b.group_values(block,128)
        for k in np.flatnonzero(ok&(m[:,:4].min(-1)>b.BUFFER)):
            for noise,residual in [(.6,.11),(.77,.002),(.26,.13)]:
                base=d[k,0]+noise*d[k,1]
                obs=base+(1-residual)*d[k,6::2]
                dist=((obs[:,None,None]-centers[None])**2).sum(-1).min(1)
                assert np.all(dist.argmin(-1)==0)

