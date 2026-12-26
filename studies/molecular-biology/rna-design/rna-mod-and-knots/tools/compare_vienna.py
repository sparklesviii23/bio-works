#!/usr/bin/env python3
"""Compare ViennaRNA 2.8.0 structure energies on the fixed Gate 2A population.
Author: Pomirleanu Vlad-Andrei
"""
import collections
import multiprocessing
import os
import random
from pathlib import Path

import RNA

from gate2a_py import ALPHABETS, ModLoopsVienna, structures, word
from mod_params import MODS, load
from models import FALLBACK, IX, KX, T, TABS, ModLoops, energy, kix, pairs_of, ptype

PARAMS = Path(__file__).resolve().parent.parent / 'data/vienna'
JSON = {x: (PARAMS / f).read_text() for x, (f, _) in MODS.items()}
DECIMAL = [(TABS[x][section.removesuffix('_energies')],
            kix([KX.index(c) for c in key.replace(code, 'X')]), exact, cast)
           for x, (f, code) in MODS.items()
           for section, key, _, exact, cast in load(f, code, x)[1]]


class ReferenceVariant(ModLoops):
    """Use the reference pair type of ViennaRNA's mismatch and dangle setup."""
    def mm_c(self, x, a, b):
        correction = super().mm_c(x, a, b)
        g = lambda i: self.g(x, i)
        if 4 not in (g(a), g(b)):
            return correction
        t, r = ptype(self.fb(a), self.fb(b)), ptype(self.fb(b), self.fb(a))
        if a > 0 and b + 1 < self.n:
            key = kix([g(b), g(b + 1), g(a), g(a - 1)])
            if key in TABS[x]['mismatch']:
                left, right = self.fb(a - 1), self.fb(b + 1)
                correction += self.base.mm('mismatchM', t, left, right) - self.base.mm('mismatchM', r, left, right)
        elif a > 0 or b + 1 < self.n:
            section, i = ('dangle5', a - 1) if a > 0 else ('dangle3', b + 1)
            if kix([g(b), g(a), g(i)]) in TABS[x][section]:
                base = IX[self.fb(i)]
                correction += T[section][t][base] - T[section][r][base]
        return correction


class AllVariants(ReferenceVariant):
    stack_c = ModLoopsVienna.stack_c


def compare(job):
    alphabet, w = job
    m = ModLoops(w)
    fc = RNA.fold_compound(''.join(FALLBACK[c] for c in w))
    for x in m.present:
        sites = [i for i, c in enumerate(w, 1) if c == x]
        n = fc.sc_mod_json(JSON[x], sites)
        if n != len(sites):
            raise ValueError((w, x, sites, n))
    ss = [s for s in structures(len(w)) if all(m.pair(i, j) for i, j in pairs_of(s).items())]
    e = [energy(m, s) for s in ss]
    ref, literal, all_variants = ReferenceVariant(w), ModLoopsVienna(w), AllVariants(w)
    er = [energy(ref, s) for s in ss]
    el = [energy(literal, s) for s in ss]
    for table, key, _, cast in DECIMAL:
        table[key] = cast
    try:
        ed = [energy(m, s) for s in ss]
        ep = [energy(all_variants, s) for s in ss]
    finally:
        for table, key, exact, _ in DECIMAL:
            table[key] = exact
    fold, mfe = fc.mfe()
    evaluated = [round(fc.eval_structure(s) * 100) for s in ss]
    ev = []
    flags = RNA.CONSTRAINT_DB_DEFAULT | RNA.CONSTRAINT_DB_ENFORCE_BP
    for s in ss:
        fc.hc_init()
        fc.hc_add_from_db(s.replace('.', 'x'), flags)
        forced, value = fc.mfe()
        if forced != s:
            raise ValueError((w, s, forced, value))
        ev.append(round(value * 100))
    counts = collections.Counter()
    counts['evaluator_vs_forced_fold'] = sum(a != b for a, b in zip(evaluated, ev))
    example = None
    for s, main, d, r, l, predicted, vienna in zip(ss, e, ed, er, el, ep, ev):
        counts['structures'] += 1
        if main != vienna:
            counts['raw_different'] += 1
        if predicted != vienna:
            counts['residual'] += 1
            if example is None:
                example = (alphabet, w, s, main, d, r, l, predicted, vienna)
        elif main != vienna:
            labels = [name for value, name in zip((d, r, l), ('decimal', 'reference', 'stack')) if value != main]
            counts['+'.join(labels) or 'interaction_only'] += 1
    counts['words'] = 1
    counts['words_different'] = int(e != ev)
    counts['words_with_residual'] = int(ep != ev)
    counts['enumerated_mfe_or_multiplicity_different'] = int((min(e), e.count(min(e))) != (min(ev), ev.count(min(ev))))
    counts['vienna_dp_vs_enumeration'] = int(round(mfe * 100) != min(ev) or fold not in ss)
    return alphabet, counts, example


def main():
    RNA.params_load_RNA_Turner2004()
    rnd = random.Random(2026)
    jobs = [(k, word(rnd, k, rnd.randint(8, 16))) for _ in range(360) for k in ALPHABETS]
    counts = {x: collections.Counter() for x in ALPHABETS}
    examples = {}
    with multiprocessing.Pool(int(os.environ.get('JOBS', len(os.sched_getaffinity(0))))) as pool:
        for key, result, example in pool.imap(compare, jobs, chunksize=8):
            counts[key].update(result)
            if example and key not in examples:
                examples[key] = example
    print(f'ViennaRNA {RNA.__version__}; Gate 2A seed 2026; energies in dcal/mol')
    for name, c in counts.items():
        print(name, dict(sorted(c.items())))
    total = sum(counts.values(), collections.Counter())
    print('total', dict(sorted(total.items())))
    for row in examples.values():
        print('residual example (alphabet word structure model decimal reference stack predicted Vienna):', *row)


if __name__ == '__main__':
    main()
