"""Independent, offline regression checks on the distributed tables."""
from pathlib import Path
import csv
import unittest
import re
from math import comb

ROOT = Path(__file__).resolve().parent

def rows(path):
    with (ROOT / path).open() as stream:
        return list(csv.DictReader(stream))

class Results(unittest.TestCase):
    def test_denominators(self):
        trees = [r for r in rows('audit/mitchell.csv') if float(r['fraction']) == .5]
        self.assertEqual((len(trees), sum(int(r['n']) for r in trees)), (8, 2848))
        self.assertEqual(sum(int(r['n']) for r in rows('audit/msk_hist.csv')),4098)
        self.assertEqual(sum(int(r['n']) for r in rows('data/diagnosis_ages.csv')),47)
        self.assertEqual(len(rows('raw_manifest.csv')),72)

    def test_pairs(self):
        obs = {r['feature']:r for r in rows('data/ukctocs_paired.csv')}
        for label,totals in [('depth_2',(29,4)), ('any_by_20',(32,26))]:
            r = obs[label]
            self.assertEqual((int(r['case']),int(r['control'])),totals)
            a,b = int(r['case_only']),int(r['control_only'])
            p = min(1,2*sum(comb(a+b,i) for i in range(min(a,b)+1))/2**(a+b))
            self.assertAlmostEqual(p,float(r['p_exact']),places=10)

    def test_fit(self):
        for path,key,expected in [('scorecard','train_bic',1.77),('yule','bic',-4.89)]:
            bic = {r['model']:float(r[key]) for r in rows('audit/'+path+'.csv')}
            self.assertEqual(set(bic),{'M'+str(i) for i in range(5)})
            self.assertAlmostEqual(bic['M0']-bic['M2'],expected,delta=.01)
        joint = rows('audit/joint_refit.csv')
        self.assertEqual(len([r for r in joint if float(r['tau'])==.2]),5)
        for r in joint:
            self.assertAlmostEqual(float(r['aic']),2*(int(r['p'])-float(r['ll'])),delta=.001)

    def test_registry(self):
        rates = {int(r['lo']):float(r['both']) for r in rows('data/incidence.csv')
                 if r['population']=='SEER17'}
        self.assertAlmostEqual(rates[60]/rates[20],7.18,delta=.01)
        self.assertGreater((rates[60]-.05)/(rates[20]+.05),65/20)

    def test_lean_record(self):
        log = (ROOT/'audit/lean.log').read_text().splitlines()
        self.assertEqual(len(log),9)
        for line in log:
            self.assertIn('depends on axioms:',line)
            self.assertLessEqual(set(re.findall(r'[\w.]+',line.split(':')[-1])),
                                 {'propext','Classical.choice','Quot.sound'})

if __name__ == '__main__':
    unittest.main()
