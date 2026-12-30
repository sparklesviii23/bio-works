from itertools import permutations
import numpy as np
from src.public_activity import permutation_counts,match_extremes,eligible,close,index
from audit.activity import independent_bounds,verify

def test_permutation_histogram():
    rng=np.random.default_rng(974)
    for n in range(7):
        for m in range(n+1):
            good=rng.uniform(size=(m,n))<.55
            brute=[0]*(m+1)
            for cols in permutations(range(n)):
                brute[sum(int(good[i,cols[i]]) for i in range(m))]+=1
            assert permutation_counts(good)==brute

def test_partial_assignment_bounds_and_graph():
    # Rectangles with missing rows, surplus observations, zeros and ties.
    rng=np.random.default_rng(552)
    for n in range(6):
        for m in range(6):
            for e in range(n+1):
                bounds=np.sort(rng.integers(0,m+1,size=(e,2)),axis=1)
                good=np.zeros((n,m),bool)
                for i,(l,r) in enumerate(bounds):good[i,l:r]=True
                elig=np.arange(n)<e
                actual=match_extremes(good,elig)
                brute=[]
                for order in permutations(range(max(n,m))):
                    score=sum(int(good[i,j]) for i,j in enumerate(order) if i<e and j<m)
                    free=sum(1 for i,j in enumerate(order) if i<e and j>=m)
                    brute.append((score,score+free))
                answer=(min(s for s,_ in brute),max(s for s,_ in brute),max(b for _,b in brute))
                assert answer==independent_bounds(n,m,bounds)
                assert answer==tuple(actual[k] for k in ('lower','observed_max','upper'))

def test_threshold_and_zero_baseline():
    row=lambda b,a:dict(PRE_Hz=str(b),POST_Hz=str(a))
    assert not eligible(row(0.,1.),'either')
    assert eligible(row(.10,.1999999999),'rise') and eligible(row(.10,.05),'fall')
    assert close(.10,.12) and not close(.10,.12001)

def test_repeated_id_fails():
    import pytest
    with pytest.raises(ValueError):index([1,1],lambda n:n)

def test_check_aggregate():
    assert verify()['certificate_blocks']>0

