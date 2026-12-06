// test_solver.mjs — checks the exact solver, the constructions and the agreement
// between the browser core (rna-core.js) and the CLI (cli/rna_cert.py).
// Run from companion-app/:  node test_solver.mjs
import { execFileSync } from 'node:child_process';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import * as R from './rna-core.js';

const here = (p) => fileURLToPath(new URL(p, import.meta.url));
const witnesses = JSON.parse(readFileSync(here('./data/witnesses.json'), 'utf8'));
let failed = 0, passed = 0;
const check = (name, ok, detail = '') => {
  if (ok) passed++;
  else { failed++; console.log(`FAIL  ${name}  ${detail}`); }
};
const cli = (args) => JSON.parse(execFileSync('python3', ['-I', here('./cli/rna_cert.py'), ...args, '--json'], { encoding: 'utf8' }).trim());
const cliStatus = (args) => {
  try { return cli(args); } catch (e) { return JSON.parse(String(e.stdout).trim()); } // exit 1 = not designed
};

// 1 · the C counter of the paper supplement, on hand-checked words
{
  const m = R.modelOf('iso');
  const cases = [['GGGAAACCC', 3, 1], ['GAUC', 2, 1], ['AAAA', 0, 1], ['AUAU', 2, 2], ['GCGC', 2, 2], ['AUAUAU', 3, 5]];
  for (const [w, best, count] of cases) {
    const t = R.foldTables(R.encodeWord(w), m);
    check(`count ${w}`, t.B[w.length] === best && t.Cn[w.length] === count, `${t.B[w.length]} ${t.Cn[w.length]}`);
  }
}

// 2 · Queue 1 — exhaustive decisions that match the Lean theorems
const decisions = [
  ['(..)(..)(..)', 'iso', 'undesignable', 'smallest motif-free negative (census)'],
  ['(..)(((.)))(..)(.)', 'iso', 'designable', 'PumpBoundary.boundary, positive side'],
  ['(..)((.))(..)(.)', 'iso', 'undesignable', 'PumpBoundary.boundary, negative side'],
  ['(.)(((.)(.((.)(.)))).)(..)', 'iso', 'undesignable', 'TripleWitness.obstruction'],
];
for (const [db, model, want, why] of decisions) {
  const r = R.exhaustive(R.parseStructure(db), R.modelOf(model), { budget: 5e6 });
  check(`${why}`, r.status === want, JSON.stringify(r));
  const c = cliStatus([db, '--model', model, '--budget', '5e6', '--exhaustive-limit', '30']);
  check(`cli ${why}`, (c.status === 'designed') === (want === 'designable') && (want !== 'undesignable' || c.status === 'undesignable'), JSON.stringify(c));
}

// 3 · Queue 2 — recorded witnesses (exact scores from the proof records)
{
  const s12 = witnesses.seam12;
  const S = R.parseStructure(s12.source);
  const u = R.analyze(S, R.encodeWord(s12.word), R.modelOf('wob'));
  const wt = R.analyze(S, R.encodeWord(s12.word), R.modelOf('wobw'));
  check('seam-12 source unit 378/1', u.best === 378 && u.count === 1 && u.verdict === 'unique');
  check('seam-12 source weighted 756/1', wt.best === 756 && wt.count === 1 && wt.verdict === 'unique');
  const ins = s12.source.slice(0, s12.inserted[0]) + '(' + s12.source.slice(s12.inserted[0], s12.inserted[1] - 1) + ')' + s12.source.slice(s12.inserted[1] - 1);
  check('seam-12 insertion gives the 1,420-site Y16', ins === witnesses.y16.target);
  const y15 = witnesses.y15;
  const S15 = R.parseStructure(y15.target);
  const a = R.analyze(S15, R.encodeWord(y15.word), R.modelOf('wob'));
  const b = R.analyze(S15, R.encodeWord(y15.word), R.modelOf('wobw'));
  check('Y15 unit 357/1', a.best === 357 && a.count === 1);
  check('Y15 weighted 714/1', b.best === 714 && b.count === 1);
  const c10 = R.classify(R.parseStructure(witnesses.y10.target));
  check('10-branch witness: 1,684 sites, 445 pairs, 10 branching faces', c10.n === 1684 && c10.pairs === 445 && c10.branchCount === 10, JSON.stringify(c10));
  for (let k = 0; k <= 10; k++) {
    const c = R.classify(R.parseStructure(R.g1Caterpillar(k)));
    check(`G1 caterpillar k=${k}`, c.g1 && c.branchCount === k, JSON.stringify(c));
  }
}

// 4 · Queue 3 — the native host strings equal the Lean evaluation (host-eval.txt)
{
  const leanHosts = witnesses.nativeHosts;
  for (let k = 0; k < leanHosts.length; k++) check(`native host k=${k}`, R.nativeHost(k) === leanHosts[k]);
}

// 5 · Queue 4 — Lean words are unique, balanced, run ≤ 3; gap49 witnesses unique
{
  const bal = R.modelOf('bal');
  for (const p of [2, 4, 5, 6, 7, 9, 12]) {
    const a = R.analyze(R.parseStructure('('.repeat(p) + ')'.repeat(p)), R.encodeWord(R.stackWord(p)), bal);
    check(`stackWord ${p}`, a.designs, JSON.stringify(a));
  }
  for (const [p, m] of [[2, 1], [4, 2], [6, 3], [7, 3], [10, 2]]) {
    const a = R.analyze(R.parseStructure('('.repeat(p) + '.'.repeat(m) + ')'.repeat(p)), R.encodeWord(R.hairpinWord(p, m)), bal);
    check(`hairpinWord ${p},${m}`, a.designs, JSON.stringify(a));
  }
  for (const [p, m, q, k] of [[2, 1, 2, 1], [4, 2, 6, 3], [6, 3, 4, 1], [5, 2, 8, 3]]) {
    const db = '('.repeat(p) + '.'.repeat(m) + ')'.repeat(p) + '('.repeat(q) + '.'.repeat(k) + ')'.repeat(q);
    const a = R.analyze(R.parseStructure(db), R.encodeWord(R.sibWord(p, m, q, k)), bal);
    check(`sibWord ${p},${m},${q},${k}`, a.designs, JSON.stringify(a));
  }
  const T = R.parseStructure(witnesses.gap49.target);
  for (const [gc, w] of Object.entries(witnesses.gap49.words)) {
    const a = R.analyze(T, R.encodeWord(w), R.modelOf('iso'));
    check(`gap49 GC${gc} witness`, a.verdict === 'unique' && a.gc === Number(gc));
  }
}

// 6 · the general-k R1/R2 construction designs admissible targets
for (const db of ['((((...))((...))))', '((..))((..))', '((((..))((..))((..))))', R.g1Caterpillar(4)]) {
  const S = R.parseStructure(db);
  const a = R.analyze(S, R.encodeWord(R.paperWord(S)), R.modelOf('iso'));
  check(`R1/R2 ${db}`, R.classify(S).admissible && a.verdict === 'unique');
}

// 7 · browser core and CLI print the same design for every model
const agree = [
  ['((((...))))', 'wc1'], ['((((...))))', 'wc2'], ['((..))((..))', 'iso'], ['((((...))((...))))', 'wob'],
  ['((((...))((...))))', 'wobw'], ['(((...)))(((...)))', 'bal'], ['((((((..))))))((((...))))', 'bal'],
  ['((((....))))..((((....))))', 'wc2'], [R.g1Caterpillar(3), 'wob'], [R.g1Caterpillar(3), 'wobw'],
  ['(((.((...)).((...)).)))', 'wc1'], ['((((((...)))..(((...))))))', 'bal'],
];
for (const [db, model] of agree) {
  const js = R.designFor(db, model, { seed: 7 });
  const py = cliStatus([db, '--model', model, '--seed', '7']);
  const same = js.status === py.status && (js.word ?? null) === (py.word ?? null);
  check(`JS = CLI  ${model} ${db}`, same, `js=${js.status}/${js.word} py=${py.status}/${py.word}`);
  if (js.analysis) check(`JS = CLI scores ${model} ${db}`, js.analysis.best === py.best && js.analysis.count === py.count);
}
for (const seed of [1, 2, 3]) {
  const R1 = R.rng(seed);
  const py = execFileSync('python3', ['-I', '-c', `import sys; sys.path.insert(0, ${JSON.stringify(here('./cli'))}); import rna_cert as r; g=r.Rng(${seed}); print(' '.join(str(g.int(1000003)) for _ in range(50)))`], { encoding: 'utf8' }).trim();
  const js = Array.from({ length: 50 }, () => R1.int(1000003)).join(' ');
  check(`mulberry32 stream seed ${seed}`, js === py);
}

// 8 · the classic bundle that index.html loads is up to date with the modules
{
  const { bundle, witnessModule } = await import('./build.mjs');
  check('companion.bundle.js is current (run: node build.mjs)', readFileSync(here('./companion.bundle.js'), 'utf8') === bundle());
  check('data/witnesses.js matches witnesses.json', readFileSync(here('./data/witnesses.js'), 'utf8') === witnessModule());
}

console.log(`\n${passed} passed, ${failed} failed`);
process.exit(failed ? 1 : 0);
