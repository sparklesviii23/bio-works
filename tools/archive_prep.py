"""ArchiveII: from the raw file to the list of distinct pseudoknot-free structures.   Author: Pomirleanu Vlad-Andrei
   archive_prep.py        writes data/archiveII/structures.tsv (id, family, length, number of sequences with this structure, class, structure, example name)
Input: archiveii.raw.txt of github.com/shanry/RNA-Undesign (the input of the FastMotif authors, commit in data/archiveII/SOURCE.md): three lines for each entry
(number length name / sequence / structure in extended dot-bracket notation).
Steps: 1. pairs written with [] {} <> or letters are removed (pseudoknots);  2. identical structures of a family are merged;
3. class: ok | short_hairpin (a hairpin loop with fewer than 3 sites, no structure of the energy model) | big_loop (a bulge or internal loop with more than
30 unpaired sites, never considered by RNAfold) | open (no pair)."""
import collections, os, re
D = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "data", "archiveII")
L = [l for l in open(f"{D}/archiveii.raw.txt").read().split("\n") if l]; assert len(L) % 3 == 0
FAM = [("tRNA", "tRNA"), ("5s", "5S rRNA"), ("srp", "SRP"), ("RNaseP", "RNaseP"), ("tmRNA", "tmRNA"), ("grp1", "Group I intron"), ("grp2", "Group II intron"), ("telomerase", "telomerase"), ("16s", "16S rRNA"), ("23s", "23S rRNA")]
def loops(s):
    st, p = [], [-1] * len(s)
    for i, c in enumerate(s):
        if c == "(": st.append(i)
        elif c == ")": j = st.pop(); p[i], p[j] = j, i
    assert not st; short = big = 0
    for i in range(len(s)):
        if p[i] > i:
            k, b, u = i + 1, 0, 0
            while k < p[i]:
                if p[k] > k: b += 1; k = p[k] + 1
                else: u += 1; k += 1
            short += b == 0 and u < 3; big += b == 1 and u > 30
    return short, big
fam = collections.defaultdict(lambda: [0, set(), collections.OrderedDict(), 0]); chars = collections.Counter(); unknown = collections.Counter()
for k in range(0, len(L), 3):
    name, seq, ss = L[k].split()[2], L[k + 1].strip(), L[k + 2].strip(); assert len(seq) == len(ss) == int(L[k].split()[1]), name
    b = os.path.basename(name); f = next((v for q, v in FAM if b.lower().startswith(q.lower())), None)
    if f is None: unknown[b.split("_")[0]] += 1; continue
    chars.update(ss); t = re.sub(r"[^.()]", ".", ss); F = fam[f]; F[0] += 1; F[1].add(seq); F[3] += t != ss; F[2].setdefault(t, [0, b])[0] += 1
print("entries", len(L) // 3, "symbols in structures", dict(chars), "unknown families", dict(unknown))
tot = collections.Counter()
with open(f"{D}/structures.tsv", "w") as o:
    o.write("id\tfamily\tlength\tsequences\tclass\tstructure\texample\n")
    print(f"{'family':16s} {'seqs':>5} {'uniq seq':>8} {'with pk':>7} {'structures':>10} {'ok':>5} {'short hp':>8} {'big loop':>8} {'open':>5}  length")
    for q, f in FAM:
        if f not in fam: continue
        n, S, T, pk = fam[f]; c = collections.Counter(); ln = []
        for i, (t, (m, b)) in enumerate(T.items()):
            s, g = loops(t); cl = "open" if "(" not in t else "short_hairpin" if s else "big_loop" if g else "ok"; c[cl] += 1; ln.append(len(t)); o.write(f"{q}{i}\t{f}\t{len(t)}\t{m}\t{cl}\t{t}\t{b}\n")
        print(f"{f:16s} {n:5d} {len(S):8d} {pk:7d} {len(T):10d} {c['ok']:5d} {c['short_hairpin']:8d} {c['big_loop']:8d} {c['open']:5d}  {min(ln)}-{max(ln)}"); tot.update(seqs=n, uniq=len(S), pk=pk, st=len(T), **c)
    print("total", dict(tot))
