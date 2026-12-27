"""Consistency, numerical and regression tests on public aggregate results."""
import unittest
from scipy.integrate import quad
import numpy as np
import pandas as pd
from analysis import (D,R,T,inc,lo,msk,times,paired,observed,poisson_binomial,
                      timing_prob,mixture,rate,GRID,fit,conditional_rr)


class TestModel(unittest.TestCase):
    def test_denominators(self):
        self.assertEqual((len(T),min(T),max(T)),(47,53,83))
        self.assertTrue((paired[['both','case_only','control_only','neither']].sum(axis=1)==46).all())
        self.assertTrue((paired['case']-paired.both-paired.case_only).isin([0,1]).all())
        self.assertTrue((paired.control==paired.both+paired.control_only).all())
        self.assertEqual(tuple(paired.loc['any_by_20',['case','control']]),(32,26))
        self.assertAlmostEqual(paired.loc['depth_2','p_exact'],2**-24,12)
        self.assertEqual(tuple(paired.loc['two_named',['case_only','control_only']]),(24,1))
        self.assertTrue((times.lt0==0).all())

    def test_registry(self):
        self.assertEqual(inc.shape[0],52)
        self.assertEqual(inc.duplicated(['population','lo']).sum(),0)
        np.testing.assert_array_equal(observed('SEER17','both')[-6:],[4.9,7.9,12,18.4,23.3,28.4])
        self.assertEqual(inc.groupby('population').size().min(),13)
        self.assertTrue(((GRID>=lo[:,None])&(GRID<lo[:,None]+5)).all())
        r=pd.read_csv(R/'concavity.csv').query("start==20 and sex=='both'")
        self.assertTrue((r.rounding_lower>r.concave_upper).all())

    def test_conditional_incidence(self):
        p=fit(observed('SEER12','female'),'linear_gamma')[0]
        for q in [.15,.5,1.]:
            for t in (53.,70.,83.):
                ft=mixture(t,p)
                # Independent numerical integration of arrival times. A finite
                # difference approximates the delay density between t-20 and t.
                def density(u):
                    d=1e-4
                    return (mixture(t-u+d,p)**q-mixture(t-u-d,p)**q)/(2*d)
                val=quad(density,0,20)[0]
                self.assertAlmostEqual(val/ft**q,timing_prob(t,p,q,20),8)
                self.assertAlmostEqual((p[0]+p[1])*ft**q*ft**(1-q),rate(t,p,'linear_gamma'),10)
            any20=timing_prob(T,p,q,20)
            self.assertTrue(np.all((any20>=0)&(any20<=1)))
        np.testing.assert_allclose(timing_prob(T,p,1,20),1-rate(T-20,p,'linear_gamma')/rate(T,p,'linear_gamma'))
        self.assertAlmostEqual(timing_prob(T,p,1,20).sum(),34.36,places=2)
        r=pd.read_csv(R/'simulation_check.csv')
        self.assertLess(r.max_rate_diff.max(),1e-10)
        self.assertTrue((abs(r.analytic-r.mc)<5*r.mc_sd/np.sqrt(25000)).all())

    def test_counts(self):
        pmf=poisson_binomial([.2,.6,.7])
        self.assertAlmostEqual(pmf.sum(),1)
        self.assertAlmostEqual(pmf@np.arange(4),1.5)
        self.assertAlmostEqual(conditional_rr([(10,100,200)],5)['rr'],2.)
        self.assertEqual(tuple(msk[['n','aml','any_heme']].sum()),(39510,20,216))
        self.assertEqual(msk[msk.standard_capped>0].n.sum(),11735)
        self.assertEqual(msk[msk.standard_capped>0].aml.sum(),6)
        self.assertTrue((msk.strict_years<=msk.years+1e-5).all())
        self.assertEqual(msk[msk.lo>=20].aml.sum(),16)
        m=pd.read_csv(D/'msk_release_ids.csv').iloc[0]
        self.assertEqual(m.msk20+m.msk23-m.shared,m.union)
        self.assertEqual(m.shared,23198)

    def test_other_sources(self):
        d=pd.read_csv(D/'ch_prevalence.csv').set_index('lo')
        self.assertAlmostEqual(d.loc[50,'aou_approx'],.040)
        self.assertAlmostEqual(d.loc[70,'aou_approx'],.114)
        self.assertEqual(d.loc[60,'msk20_positive'],2575)
        f=pd.read_csv(D/'fabre_hinges.csv').query("knot==65 and sample=='all'").iloc[0]
        self.assertEqual((f.n_people,f.n_series),(87,214))
        self.assertTrue(f.low<f.delta<f.high)


if __name__=='__main__':
    unittest.main()
