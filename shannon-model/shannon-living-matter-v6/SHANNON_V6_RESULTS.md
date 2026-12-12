# Results: the Shannon capacity of living matter, Phase 6

> **Phase 6 scope.** The exact phase certificate has factor 64033713646312613 / 20000000000000000. Its base-two logarithm exceeds 1.678831. The [subsequent integer proofs](../shannon-living-matter/README.md#single-stem-dna-update) narrow the interval to 1.76264646 < C(0) < 1.94774395 bits/nt.

**Pomirleanu Vlad-Andrei** · December 2026

Models and parameters: `PARAMETERS_V6.md`; data and checksums: `data/PROVENANCE_V6.md`.  Energies in dcal/mol, rates
in bits per nucleotide.  **Lean** = proved in Lean 4.34.0-rc1, replayed by `leanchecker`, axioms ⊆ {`propext`,
`Classical.choice`, `Quot.sound`} (`formal/audit/axioms.txt`).  **Exact integers** = certificate re-checked with
rational arithmetic by an independent program, not formalised.  **Computed** = C++17 engines and Python analyses,
attacked by the independent falsifier `tools/skeptic_v6.py`.  Refuted claims, failed targets and obstructed routes:
`DISPROVED_LOG_V6.md`; claims that survived: `SURVIVED_AUDIT_V6.md`.

Model throughout: the single-stem SantaLucia 2004 DNA model `DNA.CapacityBounds` of `../shannon-living-matter`
(read only) at τ = 0: run ≤ 3, GC 40–60 %, no G-quadruplex motif, no single-stem hairpin with
arm(u) + hp(l) < 0.

## Verification status

`formal/verify_all.sh`, run of 2026-12-12 03:14 (Lean 4.34.0-rc1, Darwin arm64, `PAR=3 PARCHECK=3`):
**PASSED in 862 s** (`formal/verify_all.log`).

1. clean build: 46 modules built in 191 s (this project and the sibling modules it reads);
2. `leanchecker`: 46 of 46 modules replayed in 657 s, 0 failed;
3. axiom audit: 19 headline theorems, only `propext`, `Classical.choice`, `Quot.sound` (`formal/audit/axioms.txt`);
4. source scan: 42 Lean files, 155 theorems, no `sorry`, `admit`, `axiom`, `native_decide`, `implemented_by`,
   `extern`, `unsafe`, `opaque`; authorship scan clean;
5. certificates: 34 generated Lean files reproduced byte for byte by `tools/w1_gen_lean.py`;
6. sibling projects: files unchanged during the run
   (SHA-256 `8e3b3eab23ead2a84019cc5c45bfe6b73c4e79c3cda547b2b3ff65245e8372e5`).

## Master result, single-stem capacity C(0)

| Bound | Value | Status | Source |
|---|---|---|---|
| lower | **1.645214** (was 1.599761, Phase 5) | **Lean** `DNAV6.capacity_lower_w1` | W = 5 tiered language, 472 windows |
| lower | **1.678831** (was 1.647493, Phase 5) | exact integers, `tools/w1_check.py check_cert` | W = 6 tiered language, 1757 windows, `data/w1/cert.txt` |
| upper | 1.962475 (unchanged) | Lean (Phase 3, 12-window certificate) | no Phase 6 route certified an improvement |
| targets | 1.72–1.85 (W1), 1.80–1.88 (W2), < 1.962475 (W3) | not reached | V6-D2 to V6-D5 |

    1.645214 ≤ C(0) ≤ 1.962475          (Lean kernel)
    1.678831 ≤ C(0)                      (exact-integer certificate, not formalised)

## Weapon 1. Exact danger radii and distance-tiered banning

**Danger radii** (`tools/w1_radius.py`; `data/w1/radius_k{3,4,5,6}.tsv`, `radius_summary.txt`).  L_max(u) = largest
loop l ≥ 3 with stacks(u) + atPen(u₀) + hp(l) < 0 (0 if none).

| k | arms | arms ever negative | max L_max | worst arm | complementary pairs with a negative stem |
|---|---|---|---|---|---|
| 3 | 64 | 16 | 8 | CGC | 8 |
| 4 | 256 | 205 | 37 | GCGC | 109 |
| 5 | 1024 | 1013 | 160 | CGCGC | 507 |
| 6 | 4096 | 4096 | 710 | GCGCGC | 2080 |

Premise "all 3-bp stems die at small radius": confirmed (radius 8).  Premise "all 4-bp stems die by radius ≤ 25":
refuted — 8 arms exceed 25 (six arms at 27, CGCG at 36, GCGC at 37) (V6-D1).  hp is not monotone on the table
(hp(4) > hp(5), hp(13) = 512 > hp(14) = 510, hp(29) = 632 > hp(30) = 630) but non-decreasing from 30 on.

**Lean** (`DNAV6/Radius.lean`): `hp_mono`, `radius_k3` .. `radius_k6` (for every arm, loops beyond 8 / 37 / 160 / 710
are non-negative), `sharp_k3` .. `sharp_k6` (the radii are attained), `stem_safe_beyond`.

**Tiered languages.**  A W-window shift of finite type; for every complementary arm pair of k letters: k = W: one
member forbidden; k < W: one member forbidden, or both allowed and the stems u x rc(u) avoided exactly at their
negative loops l ≤ L_max(u).  Counting by the bad-extension inequality with grouped pattern lengths; GC 40–60 % by
tilted large-deviation vectors whose exponents lie below log₂ β.

* W = 5, every pair of radius > 15 banned (`data/w1/w5_windows.txt`, 472 windows, 106 arms): h 1.663842, certified
  1.649751.  Kernel version (completion weights per group of arms, 10 groups of total radius ≤ 45):
  **log₂ β > 1.645214**.
* W = 6 (`data/w1/w6_windows.txt`, 1757 windows): h 1.693958, mu 0.005710, first-moment estimate 1.685721, 2081 patterns (max
  length 42), Sum Gamma 0.009195, **certified 1.678831** (exact integers: `data/w1/cert.txt`; GC low 1.667785 at
  θ = 16/25, high 1.638105 at θ = 97/50).
* The Phase 5 route (c) language with grouped lengths: 1.651296 (was 1.647493).
* The fixed 1757-window graph has entropy below 1.693959. Its first-moment expression fails as a ceiling. The [Round 1 certificate](../shannon-living-matter/capacity_tightening/CERTIFIED_BOUNDS_SUMMARY.md) proves a rate above 1.68606390 on the same graph.
  Target 1.72–1.85: not reached (V6-D2).

**Lean** (`DNAV6`): `bad_extension`, `TW_upper`, `adm_of_good`, `cover`, `tiered_lower`, and the generated
certificate (`CertsW1.lean`, 30 modules `W1Parts_<g>_<c>.lean`, `W1Bound.lean`, by `tools/w1_gen_lean.py`):

* `capacity_lower_w1`: for every N there is a nodup list Ws of admissible words of length 5N with
  BN^(5N) r0 ≤ BD^(5N) 2^64 (#Ws + L + H), L, H bounded by the tilted counts;
* `w1_exponents`: both GC exceptions grow strictly slower than β^(5N);
* `w1_rate`: 2^16452 BD^10000 < BN^10000, i.e. log₂ β > 1.6452.

The W = 6 language was not formalised: it needs more than 4 times the states and 3 times the vector steps of the
W = 5 check, beyond the per-module memory budget.

## Weapon 2. Short constraints plus a sparse long-loop tail

The residual tail is finite (stems have fewer than K pairs, so nothing is negative beyond the largest radius
present: 52 on the base, 57 on the W = 6 language) and small: mu_tail < 4·10⁻⁵ per letter beyond L0 = 22
(`data/w2/tail_base.txt`, `tail_w6.txt`).

* (a) First-moment alteration costs 10.3x (L0 = 10), 11.3x (15), 12.7x (22), 15.9x (30) the counting loss
  mu_tail/ln 2.  Disproved as an improvement.
* (b) Cluster expansion: the numerical condition holds, but the theorems need multiplicative polymer weights, which
  the Markov base measure does not give.  Obstructed; gain at most 0.0005 bit/nt even if valid.
* (c) Asymmetric LLL / Rosenfeld counting on the tail coincides with the Weapon 1 count (1.678831 computer-proved,
  1.645214 Lean).
* The unoptimised super-stem base gives log₂ β = 1.631952 and fails the GC condition (low-GC exponent 1.646726).

Target 1.80–1.88: not reached (V6-D3).  The limit is the entropy envelope of the base (≤ 1.694), not the tail.

## Weapon 3. Non-local upper bounds

* m-window bounds log₂ ρ_m: m = 8: 1.9823541, 9: 1.9781475, 10: 1.9741429, 11: 1.9670949, 12: 1.9624580.
* Route (b), block union over complementary pairs, B ∈ [200, 700]: disproved.  Every union value at m = 12 lies in
  [1.9633870, 1.9736259], above the window bound; break-even needs B p ≥ ln 2 = 0.693, while max (L + 2k) p = 0.138
  (V6-D4).
* Route (a), convex duality: (a1) marginal relaxation, gain exactly 0; (a2) window automaton with a GCGC recency
  tracker at m = 12: 1.9620807 < 1.962475 as a floating-point spectral radius only (180,355,072 states), not
  re-checked and not claimed; (a3) subadditive counting, best log₂ N(16)/16 = 1.9753465 (V6-D5).
* Long-range mass unseen by the 12-window: 0.03641 outermost negative stems per position; heuristic value 1.910
  (not a bound).

No Lean file was written for Weapon 3; the upper bound stays at 1.962475.

## Falsifier

`tools/skeptic_v6.py gate_words`: 600 words checked (`data/w1/sample_words.txt`, `sample_words_w6.txt`),
mismatches 0 (`data/skeptic/gate_words.txt`).  `gate_radius` recomputes every line of `data/w1/radius_k{k}.tsv`.

## Reproduction

    bash tools/reproduce.sh          # data, certificates, generated Lean files, falsifier gates
    bash formal/verify_all.sh        # clean build, leanchecker replay, axiom audit, scans, certificates, siblings
