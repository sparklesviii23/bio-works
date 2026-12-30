"""Recalculate the scale comparisons in README.md from offline transcriptions."""
import csv
from math import hypot, sqrt, isfinite
from pathlib import Path


def check():
    with Path(__file__).with_name('evidence.csv').open(encoding='utf-8') as f:
        rows = list(csv.DictReader(f))
    evidence = {r['id']: r for r in rows}
    assert len(rows) == len(evidence) == 23
    for row in rows:
        assert None not in row and None not in row.values()
        assert row['url'].startswith('https://')
        assert row['value'] or row['id'] == 'csf_ratio'

    def values(k):
        vals = [float(v) for v in evidence[k]['value'].split(' / ')]
        assert all(isfinite(x) for x in vals)
        return vals

    paired, = values('cdr_repeat')
    effect, = values('cdr_18m')
    print(f'CDR-SB paired SD / 18-month gap {paired / abs(effect):.2f}')
    print(f'CDR-SB independent-visit equivalent {paired / sqrt(2):.3f} points')
    print(f'Uniform half-point quantization error SD {0.5 / sqrt(12):.3f} points')
    for key in ['memory', 'speed']:
        levels = values(key)
        assert levels == sorted(levels) and 0 < min(levels) <= max(levels) <= 1
        print(key, 'error fractions of respective aggregate SD',
              ', '.join(f'{sqrt(1-r):.2f}' for r in levels))
    for k in ['pt', 'gf']:
        combined = hypot(*values(k + '_cv'))
        paired, = values(k + '_repeat')
        w12, = values(k + '_w12')
        w76, = values(k + '_w76')
        gains = [100 * (1 - 10**x) for x in (w12, w76)]
        assert 0 < gains[0] < gains[1]
        print(k, f'quadrature CV {combined:.2f}%, independent-visit approximation {paired / sqrt(2):.2f}%')
        print(k, 'week 12 / 76 proportional contrasts',
              ' / '.join(f'{g:.2f}%' for g in gains))
        print(k, 'cross-study paired SD / proportional contrast',
              ' / '.join(f'{paired / g:.2f}' for g in gains))
    active, placebo = values('vamp')
    print(f'VAMP2 unadjusted difference of mean percentage changes {active - placebo:.2f} pp')
    # Table 2 adjusted gaps recorded in the uncertainty field, in reported scale units.
    for key in ['theta', 'alpha']:
        sd_placebo, sd_active = values(key)
        gap = abs(float(evidence[key]['uncertainty'].split(' SE ')[0].split()[-1]))
        print(key, f'placebo / active change SD over fitted gap {sd_placebo/gap:.2f} / {sd_active/gap:.2f}')


if __name__ == '__main__':
    check()
