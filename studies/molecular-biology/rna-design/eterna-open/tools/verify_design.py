"""Verify a design with ViennaRNA (defaults: Turner 2004, -d2, 37 C) and with the reference engine.   Author: Pomirleanu Vlad-Andrei
   verify_design.py TARGETFILE WORDFILE       unique MFE = the target is the MFE structure and no other structure has that energy"""
import subprocess, sys
import RNA
T = open(sys.argv[1]).read().strip(); ok = True
for w in open(sys.argv[2]).read().split():
    md = RNA.md(); fc = RNA.fold_compound(w, md); s, e = fc.mfe(); sub = fc.subopt(100); es = sorted((round(x.energy * 100), x.structure) for x in sub)
    best = [x for x in es if x[0] == es[0][0]]; second = next((x[0] for x in es if x[0] > es[0][0]), None)
    fc.exp_params_rescale(e); fc.pf(); p = fc.pr_structure(T)
    r = {}
    for cap in ("30", "0"): r[cap] = subprocess.run(["./fold_batch", "-cap", cap], input=f"x {w} {T}\n", capture_output=True, text=True, check=True).stdout.split("\t")
    good = len(w) == len(T) and s == T and [b[1] for b in best] == [T] and r["30"][4] == "unique"; ok &= good
    print(w); print(T)
    print(f"ViennaRNA {RNA.__version__}: dangles {md.dangles}, T {md.temperature}, max interior loop {RNA.MAXLOOP if hasattr(RNA, 'MAXLOOP') else 30}; length {len(w)}; MFE {round(e*100)} dcal/mol; MFE structure = target: {s == T}; structures with the MFE energy: {len(best)}; next energy: {second} (gap {second - es[0][0] if second is not None else '> 100'}); P(target) = {p:.4g}")
    print(f"reference engine: cap 30 {r['30'][4]}, MFE {r['30'][1]}, gap {r['30'][2]}; no cap {r['0'][4]}, gap {r['0'][2]}")
    print("UNIQUE MFE CONFIRMED" if good else "NOT A DESIGN")
sys.exit(0 if ok else 1)
