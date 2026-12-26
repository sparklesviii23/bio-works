#!/usr/bin/env python3
"""Audit of the enthalpy tables: decodes formal/Frontiers/EnthalpyParams.lean and compares every entry with the official file rna_turner2004.par.
Reads both files independently of the generator.   Author: Pomirleanu Vlad-Andrei"""
import hashlib, os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__)); VIENNA = os.path.join(HERE, "../../turner-designability/data/vienna"); PAR = os.path.join(VIENNA, "rna_turner2004.par")
want = next(l.split()[0] for l in open(os.path.join(VIENNA, "SHA256SUMS")) if l.split()[1] == "rna_turner2004.par"); raw = open(PAR, "rb").read(); assert hashlib.sha256(raw).hexdigest() == want, "checksum of the parameter file"
sec = {}; loops = {}
for block in re.split(r"^# ", raw.decode(), flags=re.M)[1:]:
    name, _, body = block.partition("\n"); body = re.sub(r"/\*.*?\*/", " ", body, flags=re.S)
    if name.strip() in ("Triloops", "Tetraloops", "Hexaloops"): loops.update({a: int(h) for a, _, h in re.findall(r"([ACGU]+)\s+(-?\d+)\s+(-?\d+)", body)})
    else: sec[name.strip()] = [None if t == "INF" else int(t) for t in re.findall(r"INF|-?\d+", body)]
lean = open(os.path.join(HERE, "../formal/Frontiers/EnthalpyParams.lean"), encoding="utf-8").read(); count = 0
def body(name): return re.search(rf"^def {name} : [^\n]*:=(.*?)(?=^\s*$|^def |^/--|^end )", lean, flags=re.M | re.S).group(1)
def ints(name): return [int(x) for x in re.findall(r"-?\d+", body(name))]
def rows(name, width): return [[(int(h, 16) >> (16 * k) & 65535) - 32768 for k in range(width)] for h in re.findall(r"0x([0-9a-f]+)", body(name))]
def same(a, b, what):
    global count
    assert a == b, (what, a, b); count += 1
v = ints("stack")
for a in range(6):
    for b in range(6): same(v[6 * a + b], sec["stack_enthalpies"][7 * a + b], ("stack", a, b))
for lean_name, name in (("mismatchH", "mismatch_hairpin"), ("mismatchI", "mismatch_internal"), ("mismatch1nI", "mismatch_internal_1n"), ("mismatch23I", "mismatch_internal_23"), ("mismatchM", "mismatch_multi"), ("mismatchExt", "mismatch_exterior")):
    r = rows(lean_name, 16); t = sec[name + "_enthalpies"]; assert len(r) == 6 and len(t) == 7 * 25
    for a in range(6):
        for x in range(4):
            for y in range(4): same(r[a][4 * x + y], t[25 * a + 5 * x + y + 6], (name, a, x, y))
for d in ("dangle5", "dangle3"):
    v = ints(d); t = sec[d + "_enthalpies"]
    for a in range(6):
        for x in range(4): same(v[4 * a + x], t[5 * a + x + 1], (d, a, x))
r = rows("int11", 16); t = sec["int11_enthalpies"]
for a in range(6):
    for b in range(6):
        for x in range(4):
            for y in range(4): same(r[6 * a + b][4 * x + y], t[25 * (7 * a + b) + 5 * x + y + 6], ("int11", a, b, x, y))
r = rows("int21", 64); t = sec["int21_enthalpies"]
for a in range(6):
    for b in range(6):
        for x in range(4):
            for y in range(4):
                for z in range(4): same(r[6 * a + b][16 * x + 4 * y + z], t[125 * (7 * a + b) + 25 * (x + 1) + 5 * (y + 1) + z + 1], ("int21", a, b, x, y, z))
r = rows("int22", 256); t = sec["int22_enthalpies"]
for a in range(6):
    for b in range(6):
        for k in range(256): same(r[6 * a + b][k], t[256 * (6 * a + b) + k], ("int22", a, b, k))
for k in ("hairpin", "bulge", "internal"):
    v = ints(k); assert len(v) == 31
    for l in range(31): same(v[l], sec[k + "_enthalpies"][l] or 0, (k, l))
scalar = lambda k: int(re.search(rf"^def {k} : Int := (-?\d+)", lean, re.M).group(1)); ml, nn, mi = sec["ML_params"], sec["NINIO"], sec["Misc"]
for k, e in (("mlUnpaired", ml[1]), ("mlClosing", ml[3]), ("mlIntern", ml[5]), ("ninio", nn[1]), ("ninioCap", nn[2]), ("terminalAU", mi[3])): same(scalar(k), e, k)
sp = {"".join(re.findall(r"\.([ACGU])", a)): int(e) for a, e in re.findall(r"\(\[([^\]]*)\], (-?\d+)\)", body("special"))}; assert sp == loops, "special loops"; count += len(sp)
dimer = open(os.path.join(HERE, "../formal/Frontiers/Dimer.lean"), encoding="utf-8").read(); same(int(re.search(r"^def duplexInit : Int := (\d+)", dimer, re.M).group(1)), mi[0], "DuplexInit")
print(f"{count} entries of the enthalpy tables and DuplexInit agree with rna_turner2004.par (sha256 {want[:16]}...)")
