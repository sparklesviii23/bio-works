# Phase 6: parameters

Author: Pomirleanu Vlad-Andrei

* DNA model: single-stem SantaLucia 2004 model `DNA.CapacityBounds` of ../shannon-living-matter (read only), τ = 0:
  run ≤ 3, GC 40–60 % (inclusive over the entire word as in `Admissible`), no G-quadruplex motif, no single-stem hairpin with
  arm(u) + hp(l) < 0. arm(u) = sum of nearest-neighbour stacks + terminal AT penalty (5 dcal/mol) if u starts with A
  or T; each missing loop entry, including gaps below 30, uses `hp(x) + floor(log2((l/x)^2606) / 25)` with x the preceding table length (`DNA.SantaLucia.hp`).
* Radii: L_max(u) = largest loop l ≥ 3 with arm(u) + hp(l) < 0, for all 4^k arms, k = 3..6 (data/w1/radius_k*.tsv).
* Weapon 1 languages: W-window shifts of finite type, W = 5 (472 windows, kernel) and W = 6 (1757 windows, exact
  integers); pairs of radius > 15 banned in the kernel language; defect groups of total radius ≤ 45 (10 groups x 3
  ranges of defect lengths); GC tilt parameters in data/w1/w5_vector.txt and cert.txt.
* Weapon 2: L0 ∈ {10, 15, 22, 30}; residual densities under the maximal-entropy Markov measure of the base language.
* Weapon 3: blocks B ∈ {200, 300, 400, 500, 600, 700}; windows m = 6, 8, 10, 12; trackers of strong 4-mers with loops
  ≤ 37. The 12-window tracker run (about 25 min) is skipped by tools/reproduce_w3.sh unless `W3_HEAVY=1`.
* Resources: Lean workers `max(1, min(nproc, floor(avail_GB / 6)))` with `CAP_GB = 15` (tools/hw.sh); every Lean
  process limited by `-M 6000` (formal/lakefile.toml; development builds used `-M 4500`); peak resident 4.7 GB per
  kernel module; one Lean
  process at a time under `lockf /tmp/bio-works-v6-lean.lock` during development.
* Toolchain: Lean 4 v4.34.0-rc1 (formal/lean-toolchain), Mathlib as pinned in formal/lake-manifest.json.
