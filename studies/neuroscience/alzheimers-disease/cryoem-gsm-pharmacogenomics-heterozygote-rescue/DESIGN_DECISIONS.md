# Design Decisions and Audit Record

- **Strict zero-refit separation:** `src/module1_cryoem_mwc_kernel.py` freezes `M0`, `M1`, and `M2` solely from `7D8X`/`6IYC` coordinates, `PMC9627667` MD contacts, side-chain chemistry, and wild-type `IC50`s.
- **Cryo-EM coordinate audit:** `7D8X` Chain B matches UniProt `P49768` with zero mismatches; `6IYC` Chain B carries engineered `Q112C`. Kabsch SVD superposition across `307` shared `CA` atoms yields `RMSD = 1.063 Å`.
- **Missing-data honesty:** `AlphaMissense` (`M0`) scores only `3` of `10` `PMC6945062` mutants; its `AUC = 1.000` is explicitly labeled underpowered and non-generalizable.
- **Verification note:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology. Scope note: not medical advice or clinical dosing guidance.
