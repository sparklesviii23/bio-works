# Quarantined Conceptual Models and Superseded Scripts

This directory records conceptual or superseded scripts excluded from the active empirical and explicit-solvent repository:

- Conceptual parameter-sweep ODE scripts (`w2_3_tmdd_selective_trap_engine.py`, `w2_4_group2_edema_group3_vq.py`, `w4_1_pop_hif2a_genetic_axes.py`, `w4_2_ssc_schisto_drug_group5.py` Parts B--E, `w4_3_pediatric_pregnancy_structural_padn.py`, `w4_4_exercise_ph_gene_therapy_screening.py`): hand-parameterized physiological models not fitted to patient-level cohorts. They are excluded from active scripts in this repository (retained only locally as archive records); transcriptomic analyses of public human `GSE33463` and `GSE113439` cohorts remain valid empirical tables.
- `w5_5_bmpr2_3g2f_atomistic_ddg.py`: superseded by `src/fix_2_bmpr2_thermodynamic_cycle.py`, which subtracts an unfolded tripeptide reference to remove net-charge bias, and further evaluated with explicit saline molecular dynamics in `src/b5_bmpr2_3g2f_explicit_md.py`.
- `I83N` forward-only `BMP9` `48,400x` claim: retracted after bidirectional explicit-solvent testing revealed a `9.80 kcal/mol` reverse salt-bridge hysteresis trap (`ARG14--GLU33`).
- `ActRIIA N84F`, neutral `F102A`, and charged `K75E` substitutions: falsified in explicit `TIP3P + 150 mM NaCl` molecular dynamics.
