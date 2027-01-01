# Design Decisions and Methodological Rationale

**Author:** Pomirleanu Vlad-Andrei  
**Verification Note:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.  
**Scope Note:** Scope note: theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.

---

## 1. Pure Lean 4 Core Structural Induction Over Brute-Force Decision Procedures

To guarantee transparent, auditable machine verification without opaque compiler evaluation, [formal/QuadrupletHammingCodeBounds.lean](formal/QuadrupletHammingCodeBounds.lean) uses pure Lean 4.36.0 core types without `Mathlib` or `native_decide`.
- **Fiber decomposition for Theorem 1 & Theorem 2:** Rather than enumerating $2^{64 + 256}$ boolean code pairs, `kraft_fiber_bound` bounds each 3-base prefix fiber $t \in \mathrm{Fin}\,4^3$ locally ($4\,\mathbb{I}[c_3(t)] + \sum_{b \in \mathrm{Fin}\,4} \mathbb{I}[c_4(t,b)] \le 4$) and lifts the inequality globally via structural linearity of `sumTriplet`.
- **Recursive slice decomposition for Theorem 6:** Bounding synonymous point-mutation edges across all $21^{64}$ codon assignments via Monte Carlo cannot exclude rare extremal codes. Instead, `internalEdges3_slice_le` and `internalEdges2_slice_le` formalize the generalized Hart–Lindsey coordinate-slice decomposition on $H(3,4) \to H(2,4) \to K_4$, where cross-slice edges between distinct fibers $S_i, S_j$ satisfy $2|S_i \cap S_j| \le 2\min(|S_i|, |S_j|)$, and `grind` discharges the finite Presburger step for $s \le 6$.

---

## 2. Neutral Stop-Codon Imputation in $H(3,4)$ Spectral Dirichlet Forms

On the full 64-vertex Hamming graph $H(3,4)$, the Kronecker-sum Laplacian $L_{H(3,4)} = L_{K_4}^{\oplus 3}$ has exact eigenvalues $\{0^1, 4^9, 8^{27}, 12^{27}\}$, whereas deleting 3 stop vertices alters the induced-subgraph eigenvalues slightly per genetic code table. Imputing stop-codon coordinates in [src/module1_symbolic_theorems.py](src/module1_symbolic_theorems.py) and [src/module4_trna_dms_and_natural_codes.py](src/module4_trna_dms_and_natural_codes.py) at each genetic code's exact 61-sense mean Polar Requirement $\bar{v}_{\mathrm{sense}}$ preserves $\bar{v}_{64} = \bar{v}_{\mathrm{sense}}$, adds zero artificial variance to $\|v - \bar{v}\mathbf{1}\|_2^2$, and makes the universal Courant–Fischer spectral floor $\lambda_2 = 4.0$ and $64!$ permutation expectation $64/7 \approx 9.1429$ exact across all codes. In parallel, [src/module4_trna_dms_and_natural_codes.py](src/module4_trna_dms_and_natural_codes.py) also computes the direct sense-to-sense mean-squared mutational load (excluding all stop-adjacent edges) to confirm full concordance under both metrics (`p = 0.0002` in the block-preserving shuffle benchmark).

---

## 3. Distinguishing Exact 4-Base Window Collisions from 3-Base Prefix Collisions

In an unblanked *E. coli* cell ([src/module2_ecoli_proteome_collisions.py](src/module2_ecoli_proteome_collisions.py)), an engineered quadruplet tRNA with strict 4-base Watson–Crick pairing collides primarily at in-frame 4-base windows `(codon_i, base1_of_codon_{i+1})`, whereas fourth-base wobble or pervasive `32–38` loop flexibility expands off-target hazard toward all occurrences of the 3-base prefix `codon_i`. Reporting **both** exact 4-base window counts (`quadruplet_table_256`) and 3-base prefix counts (`triplet_table_64`) across all `290` essential *E. coli* K-12 ORFs brackets both strict-cognate and wobble-decoding regimes, showing that even the minimum 4-base sense windows (`AGGA`: `M = 14`; `UCGA`: `M = 156`; `CCCU`: `M = 49`) impose steep unblanked survival walls unless cleared by `Syn61` (`M = 0`) or isolated via orthogonal `ribo-Q` channels.

---

- **Dynamic mmCIF Tokenization and Insertion-Code Handling for 8-nt Anticodon Loops**

Crystallographic structures of frameshift-suppressor tRNAs such as `SufA6` (`4L47`, `4LFZ`, `4L71`, `4LEL`, `1VVJ`) encode the eighth anticodon-loop nucleotide via PDB insertion code `37A` (`auth_seq_id = 37`, `pdbx_PDB_ins_code = A`) while often carrying thousands of `HETATM` solvent molecules on ribosomal `auth_asym_id` chains (`8UX8`, `8B0X`). [src/module3_pdb_audit.py](src/module3_pdb_audit.py) parses `_atom_site` headers dynamically, excludes solvent/ion records prior to rRNA chain length filtering, keys residues by `(auth_seq_id, pdbx_PDB_ins_code)`, assigns A-site versus P-site occupancy by relative distance to `A1492/A1493/G530` versus `16S C1400`, and automatically flags crystallographic stabilization traps (`PAR`, `GCP`, `PPU`).

---

## 5. Exact Markov-Recycle vs Feed-Forward Two-Checkpoint Slippage and Viterbi Synonymous DP

Formalizing Theorem 8 (`efg_pawl_twostage_translocation_slippage_bound` in [formal/QuadrupletHammingCodeBounds.lean](formal/QuadrupletHammingCodeBounds.lean)) distinguishes two physical kinetic topologies for sequential anticodon-neck (`delta_loop`) and EF-G / `16S C1397–A1503` pawl (`delta_pawl`) gating:
- Under feed-forward steric rectification, composite slippage equals `qEffRectify = delta_loop * delta_pawl` (`4.00e-4` at `2e-2 × 2e-2`).
- Under Markov pre-translocation recycling, denominator `1 - delta_loop * (1 - delta_pawl) < 1` makes `qEffRecycle` strictly larger than `delta_loop * delta_pawl` (`1/2451 = 4.07997e-4 > 1/2500 = 4.00000e-4`), bounded above universally by `(delta_loop * delta_pawl) / (1 - delta_loop)` and by Hopfield odds product `eta_loop * delta_pawl` where `eta_loop = delta_loop / (1 - delta_loop)`. Machine verification in Lean 4 certifies both `qEffRectify <= 1/2500 < 1/2000` and `qEffRecycle <= 1/2451 < 1/2000 = 5e-4`.

In [src/module5_translocation_pawl_and_slippery_recoding.py](src/module5_translocation_pawl_and_slippery_recoding.py), greedy left-to-right codon replacement could inadvertently create an upstream `codon_{i-1} + codon_i[0]` slippery motif when editing `codon_i`. Formulating ORF-wide synonymous recoding as a Viterbi shortest-path dynamic program over synonymous codon states guarantees the globally minimum codon- and nucleotide-edit solution with zero newly created upstream motifs and `100%` verified amino-acid identity across all `4,300` *E. coli* K-12 `MG1655` ORFs.
