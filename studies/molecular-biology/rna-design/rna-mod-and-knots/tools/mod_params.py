#!/usr/bin/env python3
"""Modified-nucleotide nearest-neighbour parameters: exact integers (dcal/mol) from the ViennaRNA 2.8.0 JSON files.

Every value of a JSON file is a decimal number in kcal/mol with at most two decimals (checked); it is converted exactly,
1 kcal/mol = 100 dcal/mol, with `decimal.Decimal`.  ViennaRNA itself converts with the C cast `(int)(x * 100.)`, which
truncates the binary product; the entries where the two conversions differ are listed by `--report`.

Output: data/mod_params.json (read by tools/mod_engine.hpp and tools/gen_mod_lean.py).
Author: Pomirleanu Vlad-Andrei
"""
import decimal, hashlib, json, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
DATA = os.path.join(HERE, "..", "data")

# letter of the model -> (JSON file, one-letter code in the file)
MODS = {
    "P": ("rna_mod_pseudouridine_parameters.json", "P"),                    # pseudouridine, Hudson et al. 2013
    "M": ("rna_mod_n1methylpseudouridine_kierzek_parameters.json", "1"),     # N1-methylpseudouridine, Kierzek et al. 2026
    "S": ("rna_mod_m6A_parameters.json", "6"),                               # N6-methyladenosine, Kierzek et al. 2022
    "I": ("rna_mod_inosine_parameters.json", "I"),                           # inosine, Wright et al. 2007, 2018
}
ALT = {"M_dutta": ("rna_mod_n1methylpseudouridine_dutta_parameters.json", "1")}  # not used by the model
SECTIONS = {"stacking_energies": 4, "terminal_energies": 2, "mismatch_energies": 4, "dangle5_energies": 3, "dangle3_energies": 3}


def exact(x, strict=True):
    d = decimal.Decimal(repr(x)) * 100
    if strict and d != d.to_integral_value():
        raise SystemExit(f"value {x} has more than two decimals")
    return int(d.to_integral_value(rounding=decimal.ROUND_HALF_EVEN))


def vienna(x):
    return int(x * 100.)  # C cast: truncation toward zero


def load(fname, code, letter, strict=True):
    path = os.path.join(DATA, "vienna", fname)
    raw = open(path, "rb").read()
    d = json.loads(raw)["modified_base"]
    out = {"letter": letter, "file": fname, "sha256": hashlib.sha256(raw).hexdigest(), "name": d["name"],
           "fallback": d["fallback"], "partners": d["pairing_partners"],
           "sources": [{"doi": s["doi"], "journal": s["journal"], "year": s["year"], "title": s["title"]} for s in d["sources"]]}
    diffs = []
    for sec, ln in SECTIONS.items():
        tab = {}
        for key, val in d.get(sec, {}).items():
            assert len(key) == ln, (fname, sec, key)
            k = key.replace(code, "X")
            assert set(k) <= set("ACGUX") and "X" in k, (fname, sec, key)
            tab[k] = exact(val, strict)
            if vienna(val) != tab[k]:
                diffs.append((sec, key, val, tab[k], vienna(val)))
        out[sec.replace("_energies", "")] = tab
    return out, diffs


def main():
    report = "--report" in sys.argv
    res, alld = {}, []
    for letter, (f, code) in MODS.items():
        res[letter], dd = load(f, code, letter)
        alld += [(letter,) + x for x in dd]
    alt = {}
    for name, (f, code) in ALT.items():
        alt[name], _ = load(f, code, name, strict=False)
    json.dump({"mods": res, "unused": alt}, open(os.path.join(DATA, "mod_params.json"), "w"), indent=1, sort_keys=True)
    with open(os.path.join(DATA, "mod_params.txt"), "w") as f:  # flat form for the C++ engine
        f.write("# letter fallback partners | letter section key value   (dcal/mol, X = the modified base)\n")
        for letter, m in res.items():
            f.write(f"mod {letter} {m['fallback']} {''.join(m['partners'])}\n")
            for sec in SECTIONS:
                s = sec.replace("_energies", "")
                for k, v in sorted(m[s].items()):
                    f.write(f"par {letter} {s} {k} {v}\n")
    n = sum(len(m[s.replace("_energies", "")]) for m in res.values() for s in SECTIONS)
    print(f"{len(res)} modifications, {n} parameters written to data/mod_params.json")
    if report:
        print(f"{len(alld)} entries where ViennaRNA's (int)(x*100.) differs from the exact value:")
        for x in alld:
            print("  %s %-10s %-5s %7s exact %5d vienna %5d" % x)


if __name__ == "__main__":
    main()
