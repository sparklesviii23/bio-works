"""Shared-shock and independent visit-error experiments."""
from lab.shared_errors import *
from lab.config import read_csv

def test_independent_jitter_and_paired_weights():
    e,v=setup('D4',Scenario(),1024,124004)
    b=v[-1];u=wide(e,b)
    delta=u.date-b.days
    assert np.abs(delta).max()==8
    assert np.any(np.diff(u.date,axis=1)<0)
    assert np.max(np.abs(np.corrcoef(delta.T)-np.eye(len(b.days))))<.14
    for p,m,d in [(b,'narrow',3),(u,'independent',3),(u,'time',2)]:
        w=weights(e,p,m)
        assert w.shape==(1024,d,len(b.days))
        assert np.allclose(w.sum(-1),0)
        assert not np.any(w*(~p.seen[:,None,:]))
        assert np.allclose((w*np.arange(1024)[:,None,None]).sum(-1),0)
        assert np.mean((w[:,1]>0).any(1))>.60

def test_shared_errors_do_not_average_like_individual_noise():
    r=read_csv('shared_errors')
    assert len(r)==560
    def worst(mode,n,b,sd):
        a=[t for t in r if t['mode']==mode and int(t['N'])==n and int(t['batches'])==b and float(t['shared_SD'])==sd]
        assert len(a)==5
        assert all(int(z['groups'])*n==524288 and float(z['eligible_fraction'])==1 for z in a)
        return min(float(t['correct_all']) for t in a)
    assert worst('narrow',128,1,0)==worst('narrow',128,16,0)
    assert worst('narrow',128,16,.20)>.95>worst('narrow',1024,1,.20)
    assert worst('time',128,1,.08)>.95>worst('independent',128,1,.08)
