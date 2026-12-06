#!/usr/bin/env python3
"""rna_cert.py — exact designability certificates from the command line.

Companion CLI of the RNA designability web companion (Pomirleanu Vlad-Andrei).
Pure Python 3 standard library. Every algorithm mirrors rna-core.js line for
line (same DP, same tie order, same mulberry32 random stream), so for the same
structure, model and seed the CLI and the web app print the same word.

Examples
  python3 cli/rna_cert.py "(..)(..)(..)" --model iso
  python3 cli/rna_cert.py "((((...))))" --model bal
  python3 cli/rna_cert.py "(((...)))" --model wc1 --word GGGAAACCC
  python3 cli/rna_cert.py "$(python3 cli/rna_cert.py --family repeat --k 2)" --model iso --budget 2e7

Model: a structure is a noncrossing partial matching; a pair (i, j) needs
j - i > theta and letters that pair in the model; the score sums the pair
weights; a word designs a target when the target is its unique optimum.
"""
import argparse
import json
import math
import re
import sys

LETTERS = 'ACGU'
A, C, G, U = 0, 1, 2, 3
CAP = 2 ** 52

MODELS = {
    'wc1': dict(label='Strict Watson–Crick (θ = 1)', theta=1, table='wc', balanced=False),
    'wc2': dict(label='Strict Watson–Crick (θ = 2)', theta=2, table='wc', balanced=False),
    'iso': dict(label='Isolated Pairs (WC, adjacent pairs allowed)', theta=0, table='wc', balanced=False),
    'wob': dict(label='Wobble GU — Unweighted (6-pair)', theta=0, table='six', balanced=False),
    'wobw': dict(label='Wobble GU — Weighted (WC = 2, GU = 1)', theta=0, table='wobw', balanced=False),
    'bal': dict(label='Balanced Design (40–60% GC, max run ≤ 3)', theta=0, table='wc', balanced=True),
}

WC_PAIRS = [(A, U), (U, A), (G, C), (C, G)]
SIX_PAIRS = [(A, U), (U, A), (G, C), (C, G), (G, U), (U, G)]


def weight_table(kind):
    W = [[0] * 4 for _ in range(4)]
    wc = 2 if kind == 'wobw' else 1
    W[A][U] = W[U][A] = wc
    W[C][G] = W[G][C] = wc
    if kind in ('six', 'wobw'):
        W[G][U] = W[U][G] = 1
    return W


def model_of(key):
    if key not in MODELS:
        raise SystemExit(f'unknown model {key}; choose from {", ".join(MODELS)}')
    m = dict(MODELS[key], key=key)
    m['W'] = weight_table(m['table'])
    return m


# ------------------------------------------------------------------ parsing
class Structure:
    def __init__(self, raw):
        db = re.sub(r'\s+', '', raw)
        n = len(db)
        partner = [-1] * n
        stack, blocked = [], []
        for i, c in enumerate(db):
            if c == '(':
                stack.append(i)
            elif c == ')':
                if not stack:
                    raise ValueError(f"unbalanced ')' at site {i + 1}")
                j = stack.pop()
                partner[i], partner[j] = j, i
            elif c in 'xX':
                blocked.append(i)
            elif c != '.':
                raise ValueError(f"unexpected character '{c}' at site {i + 1}")
        if stack:
            raise ValueError(f"unbalanced '(' at site {stack[-1] + 1}")
        self.db, self.n, self.partner, self.blocked = db, n, partner, blocked
        self.pairs = [(i, partner[i]) for i in range(n) if partner[i] > i]


def pairs_to_db(n, pairs):
    s = ['.'] * n
    for i, j in pairs:
        s[i], s[j] = '(', ')'
    return ''.join(s)


def encode(word):
    w = re.sub(r'\s+', '', word).upper().replace('T', 'U')
    out = []
    for i, ch in enumerate(w):
        if ch not in LETTERS:
            raise ValueError(f"unexpected letter '{ch}' at site {i + 1}")
        out.append(LETTERS.index(ch))
    return out


def decode(w):
    return ''.join(LETTERS[x] for x in w)


# ------------------------------------------------------- exact interval DP
def fold_tables(w, model):
    n, W, theta = len(w), model['W'], model['theta']
    N1 = n + 1
    B = [0] * (N1 * N1)
    Cn = [0] * (N1 * N1)
    for i in range(n + 1):
        Cn[i * N1 + i] = 1
    for i in range(n - 1, -1, -1):
        row = W[w[i]]
        ks = [k for k in range(i + 1 + theta, n) if row[w[k]] > 0]
        base, nxt = i * N1, (i + 1) * N1
        for j in range(i + 1, n + 1):
            b, c = B[nxt + j], Cn[nxt + j]
            for k in ks:
                if k >= j:
                    break
                v = row[w[k]] + B[nxt + k] + B[(k + 1) * N1 + j]
                if v < b:
                    continue
                x = min(Cn[nxt + k] * Cn[(k + 1) * N1 + j], CAP)
                if v > b:
                    b, c = v, x
                else:
                    c = min(c + x, CAP)
            B[base + j], Cn[base + j] = b, c
    return dict(n=n, B=B, Cn=Cn, N1=N1)


def pair_value(w, model, i, k):
    if k - i <= model['theta']:
        return 0
    return model['W'][w[i]][w[k]]


def traceback_into(t, w, model, i0, j0, out):
    B, N1 = t['B'], t['N1']
    stack = [(i0, j0)]
    while stack:
        i, j = stack.pop()
        if i >= j:
            continue
        b = B[i * N1 + j]
        if b == B[(i + 1) * N1 + j]:
            stack.append((i + 1, j))
            continue
        for k in range(i + 1, j):
            pv = pair_value(w, model, i, k)
            if pv > 0 and pv + B[(i + 1) * N1 + k] + B[(k + 1) * N1 + j] == b:
                out.append((i, k))
                stack.append((k + 1, j))
                stack.append((i + 1, k))
                break
    return out


def target_score(w, model, S):
    s = 0
    for i, j in S.pairs:
        v = pair_value(w, model, i, j)
        if v <= 0:
            return None
        s += v
    return s


def find_rival(t, w, model, S):
    B, N1, n = t['B'], t['N1'], t['n']
    best = B[n]
    ts = target_score(w, model, S)
    if ts is None or ts < best:
        return traceback_into(t, w, model, 0, n, [])
    stack = [(0, n)]
    while stack:
        i, j = stack.pop()
        if i >= j:
            continue
        b = B[i * N1 + j]
        tk = S.partner[i]
        if tk != -1 and B[(i + 1) * N1 + j] == b:
            return finish_rival(t, w, model, S, i, j, -1)
        for k in range(i + 1, j):
            if k == tk:
                continue
            pv = pair_value(w, model, i, k)
            if pv > 0 and pv + B[(i + 1) * N1 + k] + B[(k + 1) * N1 + j] == b:
                return finish_rival(t, w, model, S, i, j, k)
        if tk == -1:
            stack.append((i + 1, j))
        else:
            stack.append((tk + 1, j))
            stack.append((i + 1, tk))
    return None


def finish_rival(t, w, model, S, i, j, k):
    out = [(a, b) for a, b in S.pairs if a < i or b >= j]
    if k == -1:
        traceback_into(t, w, model, i + 1, j, out)
    else:
        out.append((i, k))
        traceback_into(t, w, model, i + 1, k, out)
        traceback_into(t, w, model, k + 1, j, out)
    out.sort(key=lambda p: p[0])
    return out


def gc_count(w):
    return sum(1 for x in w if x in (C, G))


def max_run(w):
    best, run = (1 if w else 0), 1
    for i in range(1, len(w)):
        run = run + 1 if w[i] == w[i - 1] else 1
        best = max(best, run)
    return best


def gc_window(n):
    return math.ceil(2 * n / 5), math.floor(3 * n / 5)


def balance_violation(w):
    n, g = len(w), gc_count(w)
    lo, hi = gc_window(n)
    v = lo - g if g < lo else (g - hi if g > hi else 0)
    run = 1
    for i in range(1, n):
        run = run + 1 if w[i] == w[i - 1] else 1
        if run > 3:
            v += 1
    return v


def analyze(S, w, model):
    if len(w) != S.n:
        raise ValueError(f'sequence has {len(w)} letters, structure has {S.n} sites')
    t = fold_tables(w, model)
    best, count = t['B'][S.n], t['Cn'][S.n]
    ts = target_score(w, model, S)
    bad = [(i, j) for i, j in S.pairs if pair_value(w, model, i, j) <= 0]
    if ts is None:
        verdict = 'incompatible'
    elif ts < best:
        verdict = 'beaten'
    elif count > 1:
        verdict = 'tie'
    else:
        verdict = 'unique'
    rival = None if verdict == 'unique' else find_rival(t, w, model, S)
    g = gc_count(w)
    lo, hi = gc_window(S.n)
    run = max_run(w)
    balanced_ok = S.n > 0 and lo <= g <= hi and run <= 3
    return dict(n=S.n, pairCount=len(S.pairs), best=best, count=count, saturated=count >= CAP,
                targetScore=ts, verdict=verdict, rival=rival, badPairs=bad, gc=g,
                gcPct=(100 * g / S.n if S.n else 0), maxRun=run, balancedOK=balanced_ok,
                designs=verdict == 'unique' and (not model['balanced'] or balanced_ok))


# --------------------------------------------------------------- face tree
def face_tree(S):
    children, dots, parent = {-1: []}, {-1: 0}, {}
    cur = [-1]
    for i in range(S.n):
        j = S.partner[i]
        if j > i:
            v = cur[-1]
            parent[i] = v
            children[v].append(i)
            children[i], dots[i] = [], 0
            cur.append(i)
        elif j != -1 and j < i:
            cur.pop()
        else:
            dots[cur[-1]] += 1
    degree = lambda v: len(children[v]) + (0 if v == -1 else 1)
    return children, dots, parent, degree


def helices(S):
    p, out = S.partner, []
    for i, j in S.pairs:
        if i > 0 and p[i - 1] == j + 1:
            continue
        length, a = 1, i
        while a + 1 < S.n and p[a + 1] == p[a] - 1 and p[a + 1] > a + 1:
            length += 1
            a += 1
        out.append((i, j, length))
    return out


def classify(S):
    children, dots, parent, degree = face_tree(S)
    max_deg, marked_ok, branch = 0, True, 0
    for v in children:
        d = degree(v)
        max_deg = max(max_deg, d)
        if dots[v] > 0 and d > 2:
            marked_ok = False
        if d >= 3:
            branch += 1
    hs = helices(S)
    iso = sum(1 for h in hs if h[2] == 1)
    g1 = max_deg <= 4
    if g1:
        for v in children:
            if dots[v] == 0:
                continue
            near = [v] + children[v] + ([parent[v]] if v != -1 else [])
            if any(degree(q) >= 3 for q in near):
                g1 = False
                break
    motif_free = max_deg <= 4 and marked_ok
    return dict(n=S.n, pairs=len(S.pairs), dots=S.n - 2 * len(S.pairs), maxDegree=max_deg,
                branchCount=branch, isolatedPairs=iso, helixCount=len(hs), motifFree=motif_free,
                g1=g1, admissible=motif_free and iso == 0)


# ----------------------------------------------- constructions from proofs
COMP = {'A': 'U', 'U': 'A', 'G': 'C', 'C': 'G'}


def paper_word(S):
    """Rules R1/R2 of the general-k construction (ContourProof.all_targets)."""
    children, _, _, _ = face_tree(S)
    w = ['A'] * S.n
    direction, order = {}, [-1]
    q = 0
    while q < len(order):
        v = order[q]
        q += 1
        for k, a in enumerate(children[v]):
            if v == -1:
                if k >= 4:
                    return None
                letter = 'GCAU'[k]
                direction[a] = 'C' if letter == 'C' else 'G'
            else:
                if k >= 3:
                    return None
                letter = (direction[v] + 'AU')[k]
                direction[a] = direction[v]
            w[a] = letter
            w[S.partner[a]] = COMP[letter]
            order.append(a)
    return ''.join(w)


def opening(i):
    return 'A' if i % 2 == 0 else 'C'


def stack_word(p):
    return ''.join(opening(i) if i < p else COMP[opening(2 * p - 1 - i)] for i in range(2 * p))


def hairpin_word(p, m):
    n = 2 * p + m
    return ''.join(opening(i) if i < p else opening(p) if i < p + m else COMP[opening(n - 1 - i)]
                   for i in range(n))


def sib_word(p, m, q, k):
    L = 2 * p + m
    n = L + 2 * q + k
    out = []
    for i in range(n):
        if i < p:
            out.append(opening(i))
        elif i < p + m:
            out.append(opening(p))
        elif i < L:
            out.append(COMP[opening(L - 1 - i)])
        elif i < L + q:
            out.append(COMP[opening(i - L)])
        elif i < L + q + k:
            out.append(opening(q))
        else:
            out.append(opening(n - 1 - i))
    return ''.join(out)


def balanced_shape(db):
    m = re.fullmatch(r'(\(+)(\.*)(\)+)', db)
    if m and len(m.group(1)) == len(m.group(3)):
        p, loop = len(m.group(1)), len(m.group(2))
        return dict(kind='stack', p=p) if loop == 0 else dict(kind='hairpin', p=p, m=loop)
    m = re.fullmatch(r'(\(+)(\.+)(\)+)(\(+)(\.+)(\)+)', db)
    if m and len(m.group(1)) == len(m.group(3)) and len(m.group(4)) == len(m.group(6)):
        return dict(kind='sibling', p=len(m.group(1)), m=len(m.group(2)), q=len(m.group(4)), k=len(m.group(5)))
    return None


# --------------------------------------------------------- infinite families
def repeat_family(r):
    x = '(..)'
    for _ in range(r):
        x = f'(((.){x}).)'
    return f'(.)(.((.){x}))(.)'


def native_host(k):
    return '(.x(xx).' + '(' * (k + 1) + 'xx(xx).x(xx).' + ').x(xx).' * k + ')xx)'


def g1_caterpillar(k):
    s = '((...))'
    for _ in range(k):
        s = f'((((...)){s}))'
    return s


FAMILIES = {'repeat': repeat_family, 'host': native_host, 'g1': g1_caterpillar}


# ------------------------------------------------------ seeded randomness
class Rng:
    """mulberry32, identical to rng() in rna-core.js."""

    def __init__(self, seed):
        self.a = seed & 0xFFFFFFFF

    def next(self):
        M = 0xFFFFFFFF
        self.a = (self.a + 0x6D2B79F5) & M
        t = self.a
        t = ((t ^ (t >> 15)) * (t | 1)) & M
        t = (t ^ ((t + (((t ^ (t >> 7)) * (t | 61)) & M)) & M)) & M
        return ((t ^ (t >> 14)) & M) / 4294967296

    def int(self, k):
        return math.floor(self.next() * k)


# ---------------------------------------------------------------- designer
def cost_of(a, model, w):
    viol = balance_violation(w) if model['balanced'] else 0
    gap = 10 ** 9 if a['targetScore'] is None else a['best'] - a['targetScore']
    return (viol, gap, a['count'])


def hot_sites(S, a):
    s = set()
    for i, j in a['badPairs']:
        s.update((i, j))
    if a['rival']:
        T, Rv = set(S.pairs), set(a['rival'])
        for p in a['rival']:
            if p not in T:
                s.update(p)
        for p in S.pairs:
            if p not in Rv:
                s.update(p)
    return sorted(s)


def local_search(S, model, seed=1, max_iter=2000, all_c=False, start=None):
    R = Rng(seed)
    pair_set = WC_PAIRS if (model['table'] == 'wc' or all_c) else SIX_PAIRS
    if start:
        w = encode(start)
    else:
        w = [C if (all_c or model['table'] != 'wc') else A] * S.n
        for i, j in S.pairs:
            x, y = WC_PAIRS[R.int(4)]
            w[i], w[j] = x, y
    if all_c:
        for i in range(S.n):
            if S.partner[i] == -1:
                w[i] = C
    a = analyze(S, w, model)
    cost = cost_of(a, model, w)
    it = 0
    while it < max_iter and not a['designs']:
        hot = hot_sites(S, a)
        pos = hot[R.int(len(hot))] if hot else R.int(S.n)
        if all_c and S.partner[pos] == -1:
            if not S.pairs:
                break
            pos = S.pairs[R.int(len(S.pairs))][0]
        old = list(w)
        q = S.partner[pos]
        if q != -1:
            i, j = min(pos, q), max(pos, q)
            choice = pair_set[R.int(len(pair_set))]
            if choice[0] == w[i] and choice[1] == w[j]:
                choice = pair_set[(pair_set.index(choice) + 1) % len(pair_set)]
            w[i], w[j] = choice
        else:
            w[pos] = (w[pos] + 1 + R.int(3)) % 4
        b = analyze(S, w, model)
        c2 = cost_of(b, model, w)
        if c2 <= cost:
            a, cost = b, c2
        else:
            w = old
        it += 1
    return dict(word=decode(w), analysis=a, iterations=it, found=a['designs'])


# ----------------------------------------------------- exhaustive decision
def exhaustive(S, model, budget=5e6):
    n, W, theta = S.n, model['W'], model['theta']
    N1 = n + 1
    if n == 0:
        return dict(status='designable', word='', nodes=0)
    if any(j - i <= theta for i, j in S.pairs):
        return dict(status='infeasible', nodes=0)
    B = [0] * (N1 * N1)
    Cn = [0] * (N1 * N1)
    for i in range(n + 1):
        Cn[i * N1 + i] = 1
    closed = []
    for i in range(n):
        lst, reach = [], i
        for j in range(i, n):
            p = S.partner[j]
            if p != -1 and p < i:
                break
            reach = max(reach, p)
            if reach <= j:
                lst.append(j + 1)
        closed.append(lst)
    w = [0] * n
    if model['table'] == 'wc' and not model['balanced']:
        fam = [A]
    elif model['balanced']:
        fam = [A, C]
    else:
        fam = [A, U]
    lo, hi = gc_window(n)
    st = dict(nodes=0, gc=0, aborted=False)

    def row_ok(i):
        row = W[w[i]]
        base, nxt = i * N1, (i + 1) * N1
        ks = [k for k in range(i + 1 + theta, n) if row[w[k]] > 0]
        for j in range(i + 1, n + 1):
            b, c = B[nxt + j], Cn[nxt + j]
            for k in ks:
                if k >= j:
                    break
                v = row[w[k]] + B[nxt + k] + B[(k + 1) * N1 + j]
                if v < b:
                    continue
                x = min(Cn[nxt + k] * Cn[(k + 1) * N1 + j], CAP)
                if v > b:
                    b, c = v, x
                else:
                    c = min(c + x, CAP)
            B[base + j], Cn[base + j] = b, c
        for j in closed[i]:
            ts = sum(W[w[a]][w[b2]] for a, b2 in S.pairs if a >= i and b2 < j)
            if B[base + j] != ts or Cn[base + j] != 1:
                return False
        return True

    def dfs(i):
        if i < 0:
            return True
        st['nodes'] += 1
        if st['nodes'] > budget:
            st['aborted'] = True
            return False
        q = S.partner[i]
        if q > i:
            choices = [x for x in range(4) if W[x][w[q]] > 0]
        elif i == n - 1:
            choices = fam
        else:
            choices = [0, 1, 2, 3]
        for x in choices:
            if model['balanced']:
                if i + 3 < n and w[i + 1] == x and w[i + 2] == x and w[i + 3] == x:
                    continue
                g2 = st['gc'] + (1 if x in (C, G) else 0)
                if g2 > hi or g2 + i < lo:
                    continue
            w[i] = x
            is_gc = x in (C, G)
            if is_gc:
                st['gc'] += 1
            if row_ok(i) and dfs(i - 1):
                return True
            if is_gc:
                st['gc'] -= 1
            if st['aborted']:
                return False
        return False

    sys.setrecursionlimit(max(1000, 4 * n + 100))
    if dfs(n - 1):
        return dict(status='designable', word=decode(w), nodes=st['nodes'])
    return dict(status='budget' if st['aborted'] else 'undesignable', nodes=st['nodes'])


# ------------------------------------------------------- design orchestrator
def design_for(db, model_key, seed=1, exhaustive_limit=24, budget=3e6, max_iter=None):
    model = model_of(model_key)
    S = Structure(db)
    cls = classify(S)
    notes = []
    for i, j in S.pairs:
        if j - i <= model['theta']:
            return dict(status='infeasible', model=model_key, cls=cls,
                        notes=[f'pair ({i + 1}, {j + 1}) has span {j - i} ≤ θ = {model["theta"]}'])

    def done(word, method, theorem, **extra):
        a = analyze(S, encode(word), model)
        return dict(status='designed' if a['designs'] else 'unknown', model=model_key, cls=cls, word=word,
                    method=method, theorem=theorem, analysis=a, notes=notes, **extra)

    start = None
    if model['balanced']:
        sh = balanced_shape(S.db)
        if sh and sh['kind'] == 'stack' and (sh['p'] % 2 == 0 or sh['p'] >= 5):
            return done(stack_word(sh['p']), 'StackBalance construction', 'stack')
        if sh and sh['kind'] == 'hairpin' and 1 <= sh['m'] <= 3 and 2 * sh['m'] <= sh['p']:
            return done(hairpin_word(sh['p'], sh['m']), 'HairpinDesign construction', 'hairpin')
        if sh and sh['kind'] == 'sibling' and sh['m'] <= 3 and sh['k'] <= 3 and 2 * sh['m'] <= sh['p'] and 2 * sh['k'] <= sh['q']:
            return done(sib_word(sh['p'], sh['m'], sh['q'], sh['k']), 'Sibling construction', 'sibling')
        if sh:
            notes.append('Shape recognised, but the Lean hypotheses (loop ≤ 3, 2·loop ≤ stem) do not hold.')
    if model['table'] == 'wc' and cls['admissible']:
        pw = paper_word(S)
        if pw:
            if model['theta'] == 0 and not model['balanced']:
                return done(pw, 'R1/R2 general-k construction', 'paper')
            start = pw
            notes.append('R1/R2 word used as a starting point (its theorem covers θ = 0 without the balance constraint).')
    all_c = False
    if model['table'] != 'wc' and cls['g1'] and cls['branchCount'] <= 9:
        all_c = True
        notes.append('G1 with ≤ 9 branching faces: nine_allC guarantees an all-C-dot design in both wobble models; searching that shape.')
    if S.n <= exhaustive_limit:
        ex = exhaustive(S, model, budget)
        if ex['status'] == 'designable':
            return done(ex['word'], 'exhaustive search', 'nine' if all_c else None, nodes=ex['nodes'])
        if ex['status'] == 'undesignable':
            return dict(status='undesignable', model=model_key, cls=cls, method='exhaustive search',
                        nodes=ex['nodes'], notes=notes)
        notes.append(f'Exhaustive search stopped after {ex["nodes"]} nodes.')
    if max_iter is None:
        max_iter = 4000 if S.n <= 120 else 1200 if S.n <= 300 else 300
    ls = local_search(S, model, seed=seed, max_iter=max_iter, all_c=all_c, start=start)
    return dict(status='designed' if ls['found'] else 'unknown', model=model_key, cls=cls, word=ls['word'],
                method='all-C local search' if all_c else 'local search', theorem='nine' if all_c else None,
                analysis=ls['analysis'], iterations=ls['iterations'], notes=notes)


# ------------------------------------------------------------ Lean citations
# Theorems whose constructions the designer uses (same keys as THEOREMS in rna-core.js).
THEOREMS = {
    'paper': ('ContourProof.all_targets',
              'formal/IsolatedPairs/ContourProof.lean'),
    'stack': ('RNA.Balanced.Cover.stack_balanced_design',
              'formal/BalancedDesign/Stack.lean'),
    'hairpin': ('RNA.Balanced.Cover.hairpin_run_three_design',
                'formal/BalancedDesign/HairpinDesign.lean'),
    'sibling': ('RNA.Balanced.Cover.sib_run_three_design',
                'formal/BalancedDesign/Sibling.lean'),
    'nine': ('SixPair.Planted.nine_allC (existence of an all-C design; this word found by search)',
             'formal/WobbleModels/G1NineDesign.lean'),
}


# ------------------------------------------------------------------- output
INK = '\033[38;2;237;234;226m'
GOLD = '\033[38;2;201;164;107m'
RUST = '\033[38;2;196;99;82m'
DIM = '\033[38;2;110;107;99m'
OFF = '\033[0m'


def paint(colour, text, on):
    return f'{colour}{text}{OFF}' if on else text


def report(S, model, res, colour):
    print(paint(DIM, f'model    {model["label"]}', colour))
    print(paint(DIM, f'target   {S.db}', colour))
    c = res.get('cls')
    if c:
        print(paint(DIM, f'shape    n={c["n"]} pairs={c["pairs"]} dots={c["dots"]} branching faces={c["branchCount"]} '
                         f'isolated pairs={c["isolatedPairs"]} motif-free={c["motifFree"]} G1={c["g1"]}', colour))
    for note in res.get('notes', []):
        print(paint(DIM, f'note     {note}', colour))
    st = res['status']
    if st == 'infeasible':
        print(paint(RUST, 'INFEASIBLE  the target itself breaks the minimum span', colour))
        return
    if st == 'undesignable':
        print(paint(RUST, f'NO DESIGN  exhaustive search over every word ({res["nodes"]} nodes): '
                          'no sequence has this target as its unique optimum.', colour))
        return
    a = res['analysis']
    print(paint(INK, f'word     {res["word"]}', colour))
    print(paint(DIM, f'method   {res["method"]}', colour))
    print(f'score    {a["best"]}   optimal structures {a["count"]}{"+" if a["saturated"] else ""}'
          f'   GC {a["gcPct"]:.1f}%   max run {a["maxRun"]}')
    if st == 'designed':
        print(paint(GOLD, 'CERTIFIED UNIQUE OPTIMUM  (exact DP: the target is the only maximum structure)', colour))
    else:
        print(paint(RUST, f'NOT CERTIFIED  verdict={a["verdict"]}', colour))
        if a['rival']:
            print(paint(RUST, f'rival    {pairs_to_db(S.n, a["rival"])}', colour))
    if res.get('theorem') and st == 'designed':
        name, path = THEOREMS[res['theorem']]
        print(paint(GOLD, f'lean     {name}', colour))
        print(paint(DIM, f'module   {path}', colour))


def main(argv=None):
    ap = argparse.ArgumentParser(description='Exact RNA designability certificates (mirrors the web companion).')
    ap.add_argument('structure', nargs='?', help='dot-bracket target; x marks a blocked site')
    ap.add_argument('--model', default='iso', choices=list(MODELS))
    ap.add_argument('--word', help='verify this sequence instead of designing one')
    ap.add_argument('--seed', type=int, default=1)
    ap.add_argument('--budget', type=float, default=3e6, help='exhaustive search node budget')
    ap.add_argument('--exhaustive-limit', type=int, default=24, help='largest n searched exhaustively')
    ap.add_argument('--family', choices=list(FAMILIES), help='print a member of an infinite family')
    ap.add_argument('--k', type=int, default=2)
    ap.add_argument('--json', action='store_true')
    args = ap.parse_args(argv)

    if args.family:
        print(FAMILIES[args.family](args.k))
        return 0
    if not args.structure:
        ap.error('a dot-bracket structure is required')
    model = model_of(args.model)
    S = Structure(args.structure)
    if args.word:
        a = analyze(S, encode(args.word), model)
        res = dict(status='designed' if a['designs'] else 'unknown', cls=classify(S), word=args.word.upper(),
                   method='given word', analysis=a, notes=[])
    else:
        res = design_for(S.db, args.model, seed=args.seed, exhaustive_limit=args.exhaustive_limit, budget=args.budget)
    if args.json:
        a = res.get('analysis')
        out = dict(status=res['status'], word=res.get('word'), method=res.get('method'), theorem=res.get('theorem'),
                   cls=res.get('cls'), nodes=res.get('nodes'), iterations=res.get('iterations'))
        if a:
            out.update(best=a['best'], count=a['count'], verdict=a['verdict'], gc=a['gc'], maxRun=a['maxRun'],
                       rival=pairs_to_db(S.n, a['rival']) if a['rival'] else None)
        print(json.dumps(out, ensure_ascii=False))
    else:
        report(S, model, res, sys.stdout.isatty())
    return 0 if res['status'] == 'designed' else 1


if __name__ == '__main__':
    sys.exit(main())
