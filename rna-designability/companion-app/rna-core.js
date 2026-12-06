// rna-core.js — exact maximum-pair scoring, optimum counting, rival extraction,
// constructive designers and exhaustive search for the RNA designability companion.
//
// Pure ES module: no DOM, no dependencies. It runs inside the Web Worker
// (solver-worker.js), in Node for the tests (test_solver.mjs), and its algorithms
// are mirrored line for line by cli/rna_cert.py so both give identical results.
//
// Model (shared by every section of the paper):
//   a structure is a noncrossing partial matching of the sites 0..n-1;
//   a pair (i, j) is allowed when j - i > theta and the letters pair in the model;
//   the score is the sum of pair weights; a word w DESIGNS a target T when T is
//   the unique structure of maximum score for w ("unique optimum").
//
// Author: Pomirleanu Vlad-Andrei — student research companion.

export const LETTERS = 'ACGU';
const A = 0, C = 1, G = 2, U = 3;

// Count of optimal structures saturates here. Products and sums of numbers
// below 2^52 stay exact in IEEE doubles, so JS and Python agree bit for bit.
export const CAP = 2 ** 52;

function weightTable(kind) {
  const W = [[0, 0, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0]];
  const wc = kind === 'wobw' ? 2 : 1;
  W[A][U] = W[U][A] = wc;
  W[C][G] = W[G][C] = wc;
  if (kind === 'six' || kind === 'wobw') W[G][U] = W[U][G] = 1;
  return W;
}

// The six scoring models of the companion. `pairs` names the weight table.
export const MODELS = {
  wc1: { key: 'wc1', label: 'Strict Watson–Crick (θ = 1)', short: 'WC · θ=1', theta: 1, table: 'wc', balanced: false },
  wc2: { key: 'wc2', label: 'Strict Watson–Crick (θ = 2)', short: 'WC · θ=2', theta: 2, table: 'wc', balanced: false },
  iso: { key: 'iso', label: 'Isolated Pairs (WC, adjacent pairs allowed)', short: 'WC · θ=0', theta: 0, table: 'wc', balanced: false },
  wob: { key: 'wob', label: 'Wobble GU — Unweighted (6-pair)', short: '6-pair', theta: 0, table: 'six', balanced: false },
  wobw: { key: 'wobw', label: 'Wobble GU — Weighted (WC = 2, GU = 1)', short: 'WC=2 · GU=1', theta: 0, table: 'wobw', balanced: false },
  bal: { key: 'bal', label: 'Balanced Design (40–60% GC, max run ≤ 3)', short: 'balanced', theta: 0, table: 'wc', balanced: true },
};

export function modelOf(key) {
  const m = MODELS[key];
  if (!m) throw new Error(`unknown model ${key}`);
  return { ...m, W: weightTable(m.table) };
}

// Letter pairs a designer may place on a target pair, in a fixed order.
const WC_PAIRS = [[A, U], [U, A], [G, C], [C, G]];
const SIX_PAIRS = [[A, U], [U, A], [G, C], [C, G], [G, U], [U, G]];

// ------------------------------------------------------------------ parsing

/** Parse a dot-bracket string. 'x' marks a blocked site (drawn, scored as a dot). */
export function parseStructure(raw) {
  const db = String(raw).replace(/\s+/g, '');
  const n = db.length;
  const partner = new Int32Array(n).fill(-1);
  const blocked = [];
  const stack = [];
  for (let i = 0; i < n; i++) {
    const c = db[i];
    if (c === '(') stack.push(i);
    else if (c === ')') {
      if (!stack.length) throw new Error(`unbalanced ')' at site ${i + 1}`);
      const j = stack.pop();
      partner[i] = j;
      partner[j] = i;
    } else if (c === 'x' || c === 'X') blocked.push(i);
    else if (c !== '.') throw new Error(`unexpected character '${c}' at site ${i + 1}`);
  }
  if (stack.length) throw new Error(`unbalanced '(' at site ${stack[stack.length - 1] + 1}`);
  const pairs = [];
  for (let i = 0; i < n; i++) if (partner[i] > i) pairs.push([i, partner[i]]);
  return { db, n, partner, pairs, blocked };
}

export function pairsToDb(n, pairs) {
  const s = new Array(n).fill('.');
  for (const [i, j] of pairs) { s[i] = '('; s[j] = ')'; }
  return s.join('');
}

export function encodeWord(word) {
  const w = String(word).toUpperCase().replace(/T/g, 'U').replace(/\s+/g, '');
  const out = new Int8Array(w.length);
  for (let i = 0; i < w.length; i++) {
    const k = LETTERS.indexOf(w[i]);
    if (k < 0) throw new Error(`unexpected letter '${w[i]}' at site ${i + 1}`);
    out[i] = k;
  }
  return out;
}

export function decodeWord(w) {
  let s = '';
  for (let i = 0; i < w.length; i++) s += LETTERS[w[i]];
  return s;
}

// ------------------------------------------------------- exact interval DP

/**
 * Exact maximum score and number of maximum structures on every interval [i, j).
 * Unambiguous decomposition: site i is unpaired, or i pairs with some k.
 * Returns { n, B, Cn, N1 } with B (scores) and Cn (counts) flat (n+1)x(n+1).
 */
export function foldTables(w, model) {
  const n = w.length, N1 = n + 1, W = model.W, theta = model.theta;
  const B = new Int32Array(N1 * N1);
  const Cn = new Float64Array(N1 * N1);
  for (let i = 0; i <= n; i++) Cn[i * N1 + i] = 1;
  // partners[i]: sites k > i + theta whose letters pair with w[i]
  for (let i = n - 1; i >= 0; i--) {
    const ks = [];
    const row = W[w[i]];
    for (let k = i + 1 + theta; k < n; k++) if (row[w[k]] > 0) ks.push(k);
    const base = i * N1, next = (i + 1) * N1;
    for (let j = i + 1; j <= n; j++) {
      let b = B[next + j], c = Cn[next + j];
      for (let t = 0; t < ks.length; t++) {
        const k = ks[t];
        if (k >= j) break;
        const v = row[w[k]] + B[next + k] + B[(k + 1) * N1 + j];
        if (v < b) continue;
        let x = Cn[next + k] * Cn[(k + 1) * N1 + j];
        if (x > CAP) x = CAP;
        if (v > b) { b = v; c = x; } else { c += x; if (c > CAP) c = CAP; }
      }
      B[base + j] = b;
      Cn[base + j] = c;
    }
  }
  return { n, B, Cn, N1 };
}

function pairValue(w, model, i, k) {
  if (k - i <= model.theta) return 0;
  return model.W[w[i]][w[k]];
}

/** Any one optimal structure on [i, j): prefer "unpaired", then the smallest partner. */
function tracebackInto(t, w, model, i0, j0, out) {
  const { B, N1 } = t;
  const stack = [[i0, j0]];
  while (stack.length) {
    const [i, j] = stack.pop();
    if (i >= j) continue;
    const b = B[i * N1 + j];
    if (b === B[(i + 1) * N1 + j]) { stack.push([i + 1, j]); continue; }
    for (let k = i + 1; k < j; k++) {
      const pv = pairValue(w, model, i, k);
      if (pv > 0 && pv + B[(i + 1) * N1 + k] + B[(k + 1) * N1 + j] === b) {
        out.push([i, k]);
        stack.push([k + 1, j]);
        stack.push([i + 1, k]);
        break;
      }
    }
  }
  return out;
}

/**
 * A maximum structure different from the target, when one exists.
 * If the target is not optimal, any optimum is a rival. Otherwise walk the target's
 * own decomposition (each step is a target-closed interval on which the target is
 * optimal) and leave it at the first step with another optimal choice.
 */
function findRival(t, w, model, S) {
  const { B, N1, n } = t;
  const best = B[N1 * 0 + n];
  const ts = targetScore(w, model, S);
  if (ts === null || ts < best) return tracebackInto(t, w, model, 0, n, []);
  const stack = [[0, n]];
  while (stack.length) {
    const [i, j] = stack.pop();
    if (i >= j) continue;
    const b = B[i * N1 + j];
    const tk = S.partner[i]; // target choice at i: unpaired (-1) or pair (i, tk)
    // alternative 1: leave i unpaired
    if (tk !== -1 && B[(i + 1) * N1 + j] === b) {
      return finishRival(t, w, model, S, i, j, -1);
    }
    for (let k = i + 1; k < j; k++) {
      if (k === tk) continue;
      const pv = pairValue(w, model, i, k);
      if (pv > 0 && pv + B[(i + 1) * N1 + k] + B[(k + 1) * N1 + j] === b) {
        return finishRival(t, w, model, S, i, j, k);
      }
    }
    if (tk === -1) stack.push([i + 1, j]);
    else { stack.push([tk + 1, j]); stack.push([i + 1, tk]); }
  }
  return null;
}

function finishRival(t, w, model, S, i, j, k) {
  const out = S.pairs.filter(([a, b]) => a < i || b >= j);
  if (k === -1) tracebackInto(t, w, model, i + 1, j, out);
  else {
    out.push([i, k]);
    tracebackInto(t, w, model, i + 1, k, out);
    tracebackInto(t, w, model, k + 1, j, out);
  }
  out.sort((x, y) => x[0] - y[0]);
  return out;
}

/** Score of the target under w, or null when some target pair is not allowed. */
export function targetScore(w, model, S) {
  let s = 0;
  for (const [i, j] of S.pairs) {
    const v = pairValue(w, model, i, j);
    if (v <= 0) return null;
    s += v;
  }
  return s;
}

export function gcCount(w) {
  let g = 0;
  for (let i = 0; i < w.length; i++) if (w[i] === C || w[i] === G) g++;
  return g;
}

export function maxRun(w) {
  let best = w.length ? 1 : 0, run = 1;
  for (let i = 1; i < w.length; i++) {
    run = w[i] === w[i - 1] ? run + 1 : 1;
    if (run > best) best = run;
  }
  return best;
}

/** The inclusive 40–60% window of RankedCover.balanced: 2n ≤ 5·gc ≤ 3n. */
export function gcWindow(n) {
  return { lo: Math.ceil((2 * n) / 5), hi: Math.floor((3 * n) / 5) };
}

/** How far a word is from the balanced constraints (0 = satisfied). */
export function balanceViolation(w) {
  const n = w.length, g = gcCount(w), { lo, hi } = gcWindow(n);
  let v = g < lo ? lo - g : g > hi ? g - hi : 0;
  let run = 1;
  for (let i = 1; i < n; i++) {
    run = w[i] === w[i - 1] ? run + 1 : 1;
    if (run > 3) v += 1;
  }
  return v;
}

/**
 * Full exact analysis of a word against a target.
 * verdict: 'unique' (certified unique optimum), 'tie' (target optimal but tied),
 * 'beaten' (a strictly better fold exists) or 'incompatible' (a target pair cannot form).
 */
export function analyze(S, w, model) {
  if (w.length !== S.n) throw new Error(`sequence has ${w.length} letters, structure has ${S.n} sites`);
  const t = foldTables(w, model);
  const best = t.B[t.n];
  const count = t.Cn[t.n];
  const ts = targetScore(w, model, S);
  const badPairs = S.pairs.filter(([i, j]) => pairValue(w, model, i, j) <= 0);
  let verdict;
  if (ts === null) verdict = 'incompatible';
  else if (ts < best) verdict = 'beaten';
  else if (count > 1) verdict = 'tie';
  else verdict = 'unique';
  const rival = verdict === 'unique' ? null : findRival(t, w, model, S);
  const g = gcCount(w);
  const { lo, hi } = gcWindow(S.n);
  const run = maxRun(w);
  const balancedOK = S.n > 0 && g >= lo && g <= hi && run <= 3;
  return {
    n: S.n, pairCount: S.pairs.length, best, count, saturated: count >= CAP,
    targetScore: ts, verdict, rival, badPairs,
    gc: g, gcPct: S.n ? (100 * g) / S.n : 0, maxRun: run, balancedOK,
    designs: verdict === 'unique' && (!model.balanced || balancedOK),
  };
}

// --------------------------------------------------------------- face tree

/**
 * Faces of the target. Node -1 is the exterior (root); every other node is the
 * left end of a pair and stands for the face just inside it.
 */
export function faceTree(S) {
  const { n, partner } = S;
  const children = new Map([[-1, []]]);
  const dots = new Map([[-1, 0]]);
  const parent = new Map();
  const cur = [-1];
  for (let i = 0; i < n; i++) {
    const j = partner[i];
    if (j > i) {
      const v = cur[cur.length - 1];
      parent.set(i, v);
      children.get(v).push(i);
      children.set(i, []);
      dots.set(i, 0);
      cur.push(i);
    } else if (j !== -1 && j < i) cur.pop();
    else { const v = cur[cur.length - 1]; dots.set(v, dots.get(v) + 1); }
  }
  const degree = (v) => children.get(v).length + (v === -1 ? 0 : 1);
  return { children, dots, parent, degree, nodes: [...children.keys()] };
}

/** Maximal helices; each is reported by its outermost pair and its length. */
export function helices(S) {
  const { partner } = S;
  const out = [];
  for (const [i, j] of S.pairs) {
    if (i > 0 && partner[i - 1] === j + 1) continue; // not the head
    let len = 1, a = i;
    while (partner[a + 1] === partner[a] - 1 && partner[a + 1] > a + 1) { len++; a++; }
    out.push({ i, j, length: len });
  }
  return out;
}

/** Structural classification used to pick designers and theorems. */
export function classify(S) {
  const F = faceTree(S);
  let maxDegree = 0, markedDegreeOK = true, branchCount = 0;
  for (const v of F.nodes) {
    const d = F.degree(v);
    if (d > maxDegree) maxDegree = d;
    if (F.dots.get(v) > 0 && d > 2) markedDegreeOK = false;
    if (d >= 3) branchCount++;
  }
  const hs = helices(S);
  const isolated = hs.filter((h) => h.length === 1).length;
  // G1 (G1Presentation.lean): every paired degree ≤ 4, and no face with an unpaired
  // site equals or is adjacent to a face of paired degree ≥ 3.
  let g1 = maxDegree <= 4;
  if (g1) {
    for (const v of F.nodes) {
      if (F.dots.get(v) === 0) continue;
      const near = [v, ...F.children.get(v)];
      if (v !== -1) near.push(F.parent.get(v));
      if (near.some((q) => F.degree(q) >= 3)) { g1 = false; break; }
    }
  }
  const motifFree = maxDegree <= 4 && markedDegreeOK; // the archived motif bounds
  return {
    n: S.n, pairs: S.pairs.length, dots: S.n - 2 * S.pairs.length,
    maxDegree, branchCount, isolatedPairs: isolated, helixCount: hs.length,
    motifFree, g1, admissible: motifFree && isolated === 0,
  };
}

// ----------------------------------------------- constructions from the proofs

const COMP = { A: 'U', U: 'A', G: 'C', C: 'G' };

/**
 * Rules R1 (root) and R2 (nonroot faces) of the general-k construction, ported from
 * the paper supplement check_construction.py. Lean: ContourProof.all_targets
 * (motif-free targets without isolated pairs, strict WC, adjacent pairs allowed).
 */
export function paperWord(S) {
  const F = faceTree(S);
  const w = new Array(S.n).fill('A');
  const direction = new Map();
  const order = [-1];
  for (let q = 0; q < order.length; q++) {
    const v = order[q];
    const kids = F.children.get(v);
    for (let k = 0; k < kids.length; k++) {
      const a = kids[k];
      let letter;
      if (v === -1) {
        letter = 'GCAU'[k];
        direction.set(a, letter === 'C' ? 'C' : 'G');
      } else {
        letter = (direction.get(v) + 'AU')[k];
        direction.set(a, direction.get(v));
      }
      if (letter === undefined) return null; // degree too high for the rules
      w[a] = letter;
      w[S.partner[a]] = COMP[letter];
      order.push(a);
    }
  }
  return w.join('');
}

// Balanced constructions (RNA.Balanced.Cover): opening(i) = A for even i, C for odd i.
const opening = (i) => (i % 2 === 0 ? 'A' : 'C');
const comp = (x) => COMP[x];

export function stackWord(p) {
  let s = '';
  for (let i = 0; i < 2 * p; i++) s += i < p ? opening(i) : comp(opening(2 * p - 1 - i));
  return s;
}

export function hairpinWord(p, m) {
  let s = '';
  const n = 2 * p + m;
  for (let i = 0; i < n; i++) {
    if (i < p) s += opening(i);
    else if (i < p + m) s += opening(p);
    else s += comp(opening(n - 1 - i));
  }
  return s;
}

export function sibWord(p, m, q, k) {
  let s = '';
  const L = 2 * p + m, n = L + 2 * q + k;
  for (let i = 0; i < n; i++) {
    if (i < p) s += opening(i);
    else if (i < p + m) s += opening(p);
    else if (i < L) s += comp(opening(L - 1 - i));
    else if (i < L + q) s += comp(opening(i - L));
    else if (i < L + q + k) s += opening(q);
    else s += opening(n - 1 - i);
  }
  return s;
}

/** Recognise ((( ... ))) shapes: stack p, hairpin (p, m), or two sibling hairpins. */
export function balancedShape(db) {
  const hp = /^(\(+)(\.*)(\)+)$/;
  let m = db.match(hp);
  if (m && m[1].length === m[3].length) {
    const p = m[1].length, loop = m[2].length;
    return loop === 0 ? { kind: 'stack', p } : { kind: 'hairpin', p, m: loop };
  }
  m = db.match(/^(\(+)(\.+)(\)+)(\(+)(\.+)(\)+)$/);
  if (m && m[1].length === m[3].length && m[4].length === m[6].length) {
    return { kind: 'sibling', p: m[1].length, m: m[2].length, q: m[4].length, k: m[5].length };
  }
  return null;
}

// --------------------------------------------------------- infinite families

const rep = (s, k) => s.repeat(Math.max(0, k));

/** Section 3 repeat family T(r) = L · G(F^r(H)) · L (RepeatWindows.undesignable, r ≥ 2). */
export function repeatFamily(r) {
  let x = '(..)';
  for (let t = 0; t < r; t++) x = `(((.)${x}).)`;
  return `(.)(.((.)${x}))(.)`;
}

/** Section 4 native host with k middle layers; 'x' = blocked site (Windows.Native.bad_host, k ≥ 2). */
export function nativeHost(k) {
  return `(.x(xx).${rep('(', k + 1)}xx(xx).x(xx).${rep(').x(xx).', k)})xx)`;
}

/** Section 5 illustration: a G1 caterpillar with exactly k branching faces (k ≥ 0). */
export function g1Caterpillar(k) {
  let s = '((...))';
  for (let t = 0; t < k; t++) s = `((((...))${s}))`;
  return s;
}

// ------------------------------------------------------ seeded randomness

/** mulberry32: tiny deterministic PRNG, mirrored exactly in the Python CLI. */
export function rng(seed) {
  let a = seed >>> 0;
  const next = () => {
    a = (a + 0x6d2b79f5) >>> 0;
    let t = a;
    t = Math.imul(t ^ (t >>> 15), t | 1) >>> 0;
    t = (t ^ (t + Math.imul(t ^ (t >>> 7), t | 61))) >>> 0;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
  return { next, int: (k) => Math.floor(next() * k) };
}

// ---------------------------------------------------------------- designer

function costOf(a, model, w) {
  const viol = model.balanced ? balanceViolation(w) : 0;
  const gap = a.targetScore === null ? 1e9 : a.best - a.targetScore;
  return [viol, gap, a.count];
}

function leq(x, y) {
  for (let i = 0; i < x.length; i++) {
    if (x[i] < y[i]) return true;
    if (x[i] > y[i]) return false;
  }
  return true;
}

/**
 * Adaptive local search verified by the exact DP. Deterministic for a given seed.
 * opts.allC: keep every unpaired site C and every target pair Watson–Crick
 * (the AllCDesign shape of G1Presentation.lean).
 */
export function localSearch(S, model, opts = {}) {
  const seed = opts.seed ?? 1;
  const maxIter = opts.maxIter ?? 2000;
  const R = rng(seed);
  const allC = !!opts.allC;
  const pairSet = model.table === 'wc' || allC ? WC_PAIRS : SIX_PAIRS;
  let w;
  if (opts.start) w = Int8Array.from(encodeWord(opts.start));
  else {
    w = new Int8Array(S.n).fill(allC || model.table !== 'wc' ? C : A);
    for (const [i, j] of S.pairs) {
      const [x, y] = WC_PAIRS[R.int(4)];
      w[i] = x; w[j] = y;
    }
  }
  if (allC) for (let i = 0; i < S.n; i++) if (S.partner[i] === -1) w[i] = C;
  let a = analyze(S, w, model);
  let cost = costOf(a, model, w);
  let iter = 0;
  for (; iter < maxIter && !a.designs; iter++) {
    if (opts.onProgress && iter % 25 === 0) opts.onProgress(iter, a);
    const hot = hotSites(S, a);
    let pos = hot.length ? hot[R.int(hot.length)] : R.int(S.n);
    if (allC && S.partner[pos] === -1) {
      if (!S.pairs.length) break;
      pos = S.pairs[R.int(S.pairs.length)][0];
    }
    const old = Int8Array.from(w);
    const q = S.partner[pos];
    if (q !== -1) {
      const i = Math.min(pos, q), j = Math.max(pos, q);
      let choice = pairSet[R.int(pairSet.length)];
      if (choice[0] === w[i] && choice[1] === w[j]) choice = pairSet[(pairSet.indexOf(choice) + 1) % pairSet.length];
      w[i] = choice[0]; w[j] = choice[1];
    } else {
      w[pos] = (w[pos] + 1 + R.int(3)) % 4;
    }
    const b = analyze(S, w, model);
    const c2 = costOf(b, model, w);
    if (leq(c2, cost)) { a = b; cost = c2; } else w = old;
  }
  return { word: decodeWord(w), analysis: a, iterations: iter, found: a.designs };
}

/** Sites touched by the disagreement between target and rival (sorted, unique). */
function hotSites(S, a) {
  const set = new Set();
  for (const [i, j] of a.badPairs) { set.add(i); set.add(j); }
  if (a.rival) {
    const inT = new Set(S.pairs.map(([i, j]) => i * 100003 + j));
    const inR = new Set(a.rival.map(([i, j]) => i * 100003 + j));
    for (const [i, j] of a.rival) if (!inT.has(i * 100003 + j)) { set.add(i); set.add(j); }
    for (const [i, j] of S.pairs) if (!inR.has(i * 100003 + j)) { set.add(i); set.add(j); }
  }
  return [...set].sort((x, y) => x - y);
}

// ----------------------------------------------------- exhaustive decision

/**
 * Exact decision for small targets: search every word, assigning sites from right
 * to left and filling one DP row per site. Prune as soon as a target-closed interval
 * [i, j) (no target pair leaves it) fails to have the target as its unique optimum:
 * a rival inside such an interval extends to a rival of the whole target.
 * Letter symmetries of the model fix the last site (WC: A; six-pair: A or U;
 * balanced: A or C). Returns the first designing word in DFS order, or proves none.
 */
export function exhaustive(S, model, opts = {}) {
  const n = S.n, N1 = n + 1, W = model.W, theta = model.theta;
  const budget = opts.budget ?? 5e6;
  if (n === 0) return { status: 'designable', word: '', nodes: 0 };
  for (const [i, j] of S.pairs) if (j - i <= theta) return { status: 'infeasible', nodes: 0 };
  const B = new Int32Array(N1 * N1), Cn = new Float64Array(N1 * N1);
  for (let i = 0; i <= n; i++) Cn[i * N1 + i] = 1;
  // closed[i]: ends j > i with [i, j) target-closed
  const closed = [];
  for (let i = 0; i < n; i++) {
    const list = [];
    let reach = i;
    for (let j = i; j < n; j++) {
      const p = S.partner[j];
      if (p !== -1 && p < i) break; // a pair leaves on the left
      if (p > reach) reach = p;
      if (reach <= j) list.push(j + 1);
    }
    closed.push(list);
  }
  const w = new Int8Array(n);
  const fam = model.table === 'wc' && !model.balanced ? [A] : model.balanced ? [A, C] : [A, U];
  const { lo, hi } = gcWindow(n);
  let nodes = 0, gc = 0, aborted = false;

  const rowOK = (i) => {
    const row = W[w[i]], base = i * N1, next = (i + 1) * N1;
    const ks = [];
    for (let k = i + 1 + theta; k < n; k++) if (row[w[k]] > 0) ks.push(k);
    for (let j = i + 1; j <= n; j++) {
      let b = B[next + j], c = Cn[next + j];
      for (let t = 0; t < ks.length; t++) {
        const k = ks[t];
        if (k >= j) break;
        const v = row[w[k]] + B[next + k] + B[(k + 1) * N1 + j];
        if (v < b) continue;
        let x = Cn[next + k] * Cn[(k + 1) * N1 + j];
        if (x > CAP) x = CAP;
        if (v > b) { b = v; c = x; } else { c += x; if (c > CAP) c = CAP; }
      }
      B[base + j] = b; Cn[base + j] = c;
    }
    for (const j of closed[i]) {
      let ts = 0;
      for (const [a, b2] of S.pairs) if (a >= i && b2 < j) ts += W[w[a]][w[b2]];
      if (B[base + j] !== ts || Cn[base + j] !== 1) return false;
    }
    return true;
  };

  const dfs = (i) => {
    if (i < 0) return true;
    if (++nodes > budget) { aborted = true; return false; }
    const q = S.partner[i];
    let choices;
    if (q > i) choices = [0, 1, 2, 3].filter((x) => W[x][w[q]] > 0);
    else if (i === n - 1) choices = fam;
    else choices = [0, 1, 2, 3];
    for (const x of choices) {
      if (model.balanced) {
        if (i + 3 < n && w[i + 1] === x && w[i + 2] === x && w[i + 3] === x) continue;
        const g2 = gc + (x === C || x === G ? 1 : 0);
        if (g2 > hi || g2 + i < lo) continue;
      }
      w[i] = x;
      const isGC = x === C || x === G;
      if (isGC) gc++;
      if (rowOK(i) && dfs(i - 1)) return true;
      if (isGC) gc--;
      if (aborted) return false;
    }
    return false;
  };

  const ok = dfs(n - 1);
  if (ok) return { status: 'designable', word: decodeWord(w), nodes };
  return { status: aborted ? 'budget' : 'undesignable', nodes };
}

// ------------------------------------------------------------ Lean citations
// Every entry names a declaration that exists in the workspace, with the module
// path relative to the rna-designability folder.


export const THEOREMS = {
  paper: { name: 'ContourProof.all_targets', path: 'formal/IsolatedPairs/ContourProof.lean',
    says: 'Every motif-free target with no maximal helix of length one is designable (strict WC, adjacent pairs allowed); the word is the R1/R2 construction.' },
  exchange: { name: 'ExchangeColor.designable_iff', path: 'formal/IsolatedPairs/ExchangeColor.lean',
    says: 'A target is designable iff some blocker set H hits every nonexpanding exchange and some 2-colouring constant on target arcs leaves no odd signed closed walk.' },
  pump: { name: 'PumpBoundary.boundary', path: `formal/IsolatedPairs/PumpBoundary.lean`,
    says: '(..)(((.)))(..)(.) is designable but (..)((.))(..)(.) is not: a three-pair stem cannot always lose a pair.' },
  repeatWindows: { name: 'RepeatWindows.undesignable', path: `formal/IsolatedPairs/RepeatWindows.lean`,
    says: 'For every r ≥ 2 the repeat target T(r) = L·G(Fʳ(H))·L has no designing word.' },
  noBounded: { name: 'RepeatCatalogue.no_bounded', path: `formal/IsolatedPairs/RepeatCatalogue.lean`,
    says: 'No bounded catalogue of re-cut gap patterns characterises designability on motif-free isolated-pair targets.' },
  noFinite: { name: 'ChainObstructions.no_finite_catalogue', path: `formal/IsolatedPairs/ChainObstructions.lean`,
    says: 'No finite catalogue of forbidden patterns characterises designability (independent second proof).' },
  antichain: { name: 'EligibleAntichain.antichain', path: `formal/IsolatedPairs/EligibleAntichain.lean`,
    says: 'The minimal obstructions form an infinite antichain with strictly increasing sizes.' },
  triple: { name: 'TripleWitness.obstruction', path: 'formal/IsolatedPairs/TripleWitness.lean',
    says: 'The 26-site target (.)(((.)(.((.)(.)))).)(..) is motif-free, has an isolated pair, and is not designable.' },
  badHost: { name: 'RNA.Hairpin.Locality.Windows.Native.bad_host', path: `formal/HairpinMinimum/NativeWindowChain.lean`,
    says: 'For every k, the native host with k + 2 middle layers is bad at θ = 2.' },
  noPlainCover: { name: 'RNA.Hairpin.Locality.Windows.Native.no_plain_forbidden_cover', path: `formal/HairpinMinimum/NativePlainDepth.lean`,
    says: 'For every θ ≥ 2 and every finite list of bad motifs, some plain bad input reaches none of them.' },
  unboundedCores: { name: 'RNA.Hairpin.Locality.Windows.Native.unbounded_cores', path: `formal/HairpinMinimum/NativePlainDepth.lean`,
    says: 'For every θ ≥ 2: minimal bad cores of unbounded depth exist, and no finite basis exists.' },
  plainAll: { name: 'RNA.Hairpin.Locality.Forest.plain_no_finite_forbidden_cover', path: `formal/HairpinMinimum/NativeFull.lean`,
    says: 'Every positive threshold, θ = 1 included: no exact finite forbidden-motif list for plain targets.' },
  nine: { name: 'SixPair.Planted.nine_allC', path: `formal/WobbleModels/G1NineDesign.lean`,
    says: 'G1 T → branchCount T ≤ 9 → AllCDesign T: one all-C-dot WC-normal word designs T in both wobble models.' },
  tenUnit: { name: 'SixPair.Chart.Semantics.concrete_exclusion', path: 'formal/WobbleModels/G1CheckReasons.lean',
    says: 'Chart certificate ⇒ no unit six-pair design (10-branch Y: 180,460 clauses, 498,188 LRAT actions).' },
  tenWeighted: { name: 'SixPair.WeightedSemantics.no_design', path: 'formal/WobbleModels/G1WeightedSemantics.lean',
    says: 'Chart certificate ⇒ no weighted design (10-branch Y: 91,901 clauses, 1,956,430 LRAT actions).' },
  shortRun: { name: 'SixPair.ShortRun.certificate', path: 'formal/WobbleModels/ShortRun.lean',
    says: 'Weighted and unweighted non-designability of the literal 1,420-site length-16 Y (102,991 checked reasons).' },
  seam12: { name: 'SixPair.Seam12Witness.certificate', path: `formal/WobbleModels/Seam12Witness.lean`,
    says: 'The 1,418-site source word is the unique optimum in both models (scores 378 and 756).' },
  stack: { name: 'RNA.Balanced.Cover.stack_balanced_design', path: `formal/BalancedDesign/Stack.lean`,
    says: 'p % 2 = 0 ∨ 5 ≤ p ⇒ stackWord p uniquely designs the p-stack, is 40–60% GC and has no repeated neighbours.' },
  hairpin: { name: 'RNA.Balanced.Cover.hairpin_run_three_design', path: `formal/BalancedDesign/HairpinDesign.lean`,
    says: '1 ≤ m ≤ 3, 2m ≤ p ⇒ hairpinWord p m uniquely designs the hairpin, is 40–60% GC, max run ≤ 3.' },
  sibling: { name: 'RNA.Balanced.Cover.sib_run_three_design', path: `formal/BalancedDesign/Sibling.lean`,
    says: '1 ≤ m,k ≤ 3, 2m ≤ p, 2k ≤ q ⇒ sibWord p m q k uniquely designs two sibling hairpins, 40–60% GC, run ≤ 3.' },
  gap49: { name: 'RNA.Balanced.Gap49.relaxation_gap', path: 'formal/BalancedDesign/GapFaces.lean',
    says: 'GC = 21 and GC = 28 pass every local face test of the 49-site target, yet no unique design has either count.' },
  optimizer: { name: 'RNA.Balanced.Compressed.optimize_spec', path: `formal/BalancedDesign/Optimizer.lean`,
    says: 'The executable compressed optimizer returns exactly the reference optimum (value, witness, run cap).' },
};

// ------------------------------------------------------- design orchestrator

/**
 * Choose the strongest available route for a target and model:
 *   1. a Lean-proved construction whose hypotheses hold (always re-verified by DP);
 *   2. exhaustive search for small targets (a complete decision);
 *   3. seeded local search verified by the exact DP.
 * status: 'designed' | 'undesignable' | 'unknown' | 'infeasible'.
 */
export function designFor(db, modelKey, opts = {}) {
  const model = modelOf(modelKey);
  const S = parseStructure(db);
  const cls = classify(S);
  const seed = opts.seed ?? 1;
  const exLimit = opts.exhaustiveLimit ?? 24;
  const notes = [];
  for (const [i, j] of S.pairs) {
    if (j - i <= model.theta) {
      return { status: 'infeasible', model: modelKey, cls, notes: [`pair (${i + 1}, ${j + 1}) has span ${j - i} ≤ θ = ${model.theta}`] };
    }
  }
  const done = (word, method, theorem, extra = {}) => {
    const analysis = analyze(S, encodeWord(word), model);
    return { status: analysis.designs ? 'designed' : 'unknown', model: modelKey, cls, word, method, theorem, analysis, notes, ...extra };
  };

  // 1 · Lean constructions
  let start = null;
  if (model.balanced) {
    const sh = balancedShape(S.db);
    if (sh && sh.kind === 'stack' && (sh.p % 2 === 0 || sh.p >= 5)) return done(stackWord(sh.p), 'StackBalance construction', 'stack');
    if (sh && sh.kind === 'hairpin' && sh.m >= 1 && sh.m <= 3 && 2 * sh.m <= sh.p) return done(hairpinWord(sh.p, sh.m), 'HairpinDesign construction', 'hairpin');
    if (sh && sh.kind === 'sibling' && sh.m <= 3 && sh.k <= 3 && 2 * sh.m <= sh.p && 2 * sh.k <= sh.q) return done(sibWord(sh.p, sh.m, sh.q, sh.k), 'Sibling construction', 'sibling');
    if (sh) notes.push('Shape recognised, but the Lean hypotheses (loop ≤ 3, 2·loop ≤ stem) do not hold.');
  }
  if (model.table === 'wc' && cls.admissible) {
    const pw = paperWord(S);
    if (pw) {
      if (model.theta === 0 && !model.balanced) return done(pw, 'R1/R2 general-k construction', 'paper');
      start = pw;
      notes.push('R1/R2 word used as a starting point (its theorem covers θ = 0 without the balance constraint).');
    }
  }
  let allC = false;
  if (model.table !== 'wc' && cls.g1 && cls.branchCount <= 9) {
    allC = true;
    notes.push('G1 with ≤ 9 branching faces: nine_allC guarantees an all-C-dot design in both wobble models; searching that shape.');
  }

  // 2 · complete decision for small targets
  if (S.n <= exLimit) {
    const ex = exhaustive(S, model, { budget: opts.budget ?? 3e6 });
    if (ex.status === 'designable') {
      const r = done(ex.word, 'exhaustive search', allC ? 'nine' : null, { nodes: ex.nodes });
      return r;
    }
    if (ex.status === 'undesignable') {
      return { status: 'undesignable', model: modelKey, cls, method: 'exhaustive search', nodes: ex.nodes, notes };
    }
    notes.push(`Exhaustive search stopped after ${ex.nodes} nodes.`);
  }

  // 3 · local search verified by DP
  const maxIter = opts.maxIter ?? (S.n <= 120 ? 4000 : S.n <= 300 ? 1200 : 300);
  const ls = localSearch(S, model, { seed, maxIter, allC, start, onProgress: opts.onProgress });
  return {
    status: ls.found ? 'designed' : 'unknown', model: modelKey, cls, word: ls.word,
    method: allC ? 'all-C local search' : 'local search', theorem: allC ? 'nine' : null,
    analysis: ls.analysis, iterations: ls.iterations, notes,
  };
}

// ------------------------------------------------------------- job runner

/**
 * One solver job, as the worker runs it: analyze | design | exhaust.
 * Shared by solver-worker.js and by the page itself when no worker can start
 * (pages opened from file:// may not start workers).
 */
export function runJob(msg, onProgress) {
  const t0 = typeof performance !== 'undefined' ? performance.now() : Date.now();
  let result;
  if (msg.op === 'analyze') {
    const S = parseStructure(msg.db);
    result = { analysis: analyze(S, encodeWord(msg.word), modelOf(msg.model)), cls: classify(S) };
  } else if (msg.op === 'design') {
    result = designFor(msg.db, msg.model, {
      seed: msg.seed ?? 1,
      onProgress: onProgress ? (iter, a) => onProgress({ iter, best: a.best, count: a.count, verdict: a.verdict }) : undefined,
    });
  } else if (msg.op === 'exhaust') {
    const S = parseStructure(msg.db);
    const model = modelOf(msg.model);
    result = { exhaustive: exhaustive(S, model, { budget: msg.budget ?? 2e7 }), cls: classify(S) };
    if (result.exhaustive.word) result.analysis = analyze(S, encodeWord(result.exhaustive.word), model);
  } else throw new Error(`unknown op ${msg.op}`);
  result.ms = (typeof performance !== 'undefined' ? performance.now() : Date.now()) - t0;
  return result;
}
