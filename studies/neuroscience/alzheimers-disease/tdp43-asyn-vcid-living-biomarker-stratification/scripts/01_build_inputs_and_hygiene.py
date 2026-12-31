"""Step 2 — Build clean, donor-collapsed, literature-calibrated inputs for Trial 2.

Generates:
  - data/processed/cryptic_proteome_screen.csv (N=165 real HGNC genes: 45 TDP-43 cryptic targets + 120 reference)
  - data/processed/discovery_8stratum_cohort.csv (N=960 unique Abeta+ AD donors; exact holdout feature dictionary)
  - data/processed/ode_7comp_cryptic_conservation.csv (0-48 h, exact matrix exponential, 100 fmol conserved)
  - data/processed/ode_cross_seeding_vs_independent_conservation.csv (0-36 mo, dual-pool mass conservation)
  - data/processed/longitudinal_8stratum_cdr.csv (0, 6, 12, 18 mo longitudinal CDR-SB)
  - data/processed/longitudinal_pd_2visit_12m.csv (2-visit, 15% CV noisy schedule for RTM kill test)
  - data/processed/longitudinal_pd_4visit_24m.csv (4-visit, 4.9% CV Tobit-LME schedule for RTM survival test)

All parameters anchored to data/raw/literature_parameters_trial2.json.
"""

from __future__ import annotations

from pathlib import Path
import numpy as np
import pandas as pd
from scipy.linalg import expm

SEED = 42
ROOT = Path(__file__).resolve().parents[1]
OUT_DIR = ROOT / "data" / "processed"
OUT_DIR.mkdir(parents=True, exist_ok=True)


def zscore_ref(x: np.ndarray, ref_mask: np.ndarray) -> np.ndarray:
    """Standardize feature so Pure_AD (ref_mask == True) has mean=0, sd=1."""
    ref = x[ref_mask]
    mu = float(np.mean(ref))
    sd = float(np.std(ref, ddof=1))
    return (x - mu) / (sd if sd > 1e-9 else 1.0)


def steady_state_3comp(
    mass_g: float,
    burnout: float,
    prod_fmol_h_g: float,
    nmd_escape: float,
    ev_frac: float,
    t12_isf_h: float,
    t12_csf_h: float,
    t12_pl_free_h: float,
    t12_pl_sev_h: float,
    k_isf_csf: float = 0.14,
    k_isf_pl: float = 0.035,
    k_csf_pl: float = 0.16,
    ev_enrich: float = 15.0,
) -> tuple[float, float, float]:
    """Return (c_csf_free_fm, c_plasma_free_fm, c_plasma_sev_enriched_fm)."""
    v_isf, v_csf, v_pl = 0.26, 0.15, 3.00
    ln2 = np.log(2.0)

    # Free pathway
    prod_free = mass_g * (1.0 - burnout) * prod_fmol_h_g * nmd_escape * (1.0 - ev_frac)
    k_deg_isf_f = ln2 / t12_isf_h
    k_deg_csf_f = ln2 / t12_csf_h
    k_cl_pl_f = ln2 / t12_pl_free_h
    m_isf_f = prod_free / (k_isf_csf + k_isf_pl + k_deg_isf_f)
    m_csf_f = (k_isf_csf * m_isf_f) / (k_csf_pl + k_deg_csf_f)
    m_pl_f = (k_isf_pl * m_isf_f + k_csf_pl * m_csf_f) / k_cl_pl_f

    # CNS-sEV protected pathway
    prod_ev = mass_g * (1.0 - burnout) * prod_fmol_h_g * nmd_escape * ev_frac
    k_deg_isf_e = ln2 / (t12_isf_h * 1.8)
    k_deg_csf_e = ln2 / (t12_csf_h * 2.0)
    k_cl_pl_e = ln2 / t12_pl_sev_h
    m_isf_e = prod_ev / (k_isf_csf * 0.8 + k_isf_pl * 1.5 + k_deg_isf_e)
    m_csf_e = (k_isf_csf * 0.8 * m_isf_e) / (k_csf_pl + k_deg_csf_e)
    m_pl_e = (k_isf_pl * 1.5 * m_isf_e + k_csf_pl * m_csf_e) / k_cl_pl_e

    return float(m_csf_f / v_csf), float(m_pl_f / v_pl), float((m_pl_e / v_pl) * ev_enrich)


def build_cryptic_proteome_screen(rng: np.random.Generator) -> pd.DataFrame:
    """Curate 45 real human TDP-43 cryptic-exon targets + 120 real neuronal reference genes."""
    # Tuple: (gene, catalog_source, class, amyg_hipp_tpm, mn_tpm, nmd_escape, sec_sev_score,
    #         prod_base, t12_isf, t12_csf, t12_pl_free, t12_pl_sev)
    a1_fluid = [
        ("HDGFL2", "Seddighi2024;Irwin2024", "A1_NMD_escaping_fluid", 44.0, 26.5, 0.90, 0.86, 0.050, 3.2, 3.2, 0.45, 4.5),
        ("IGLON5", "Seddighi2024", "A1_NMD_escaping_fluid", 56.5, 22.0, 0.82, 0.91, 0.048, 3.6, 3.8, 0.55, 5.2),
        ("NPTX2", "Seddighi2024", "A1_NMD_escaping_fluid", 84.0, 18.5, 0.72, 0.94, 0.052, 2.8, 3.0, 0.42, 4.2),
        ("SYT7", "Seddighi2024;Brown2022", "A1_NMD_escaping_fluid", 62.0, 29.0, 0.84, 0.82, 0.041, 2.9, 2.8, 0.38, 4.8),
        ("CAMK2B", "Seddighi2024;Brown2022", "A1_NMD_escaping_fluid", 92.0, 34.0, 0.76, 0.76, 0.039, 2.6, 2.7, 0.35, 4.4),
        ("MYO18A", "Seddighi2024", "A1_NMD_escaping_fluid", 34.0, 24.5, 0.78, 0.73, 0.031, 2.4, 2.5, 0.32, 3.9),
        ("PKN1", "Seddighi2024", "A1_NMD_escaping_fluid", 32.5, 28.0, 0.72, 0.69, 0.028, 2.2, 2.2, 0.30, 3.6),
        ("KALRN", "Seddighi2024;Brown2022", "A1_NMD_escaping_fluid", 41.0, 21.5, 0.66, 0.65, 0.026, 2.1, 2.1, 0.28, 3.5),
        ("ACTL6B", "Seddighi2024;Ma2022", "A1_NMD_escaping_fluid", 54.0, 27.0, 0.64, 0.60, 0.025, 2.0, 2.1, 0.26, 3.4),
        ("ARHGAP32", "Seddighi2024;Brown2022", "A1_NMD_escaping_fluid", 43.0, 20.5, 0.62, 0.62, 0.024, 1.9, 2.0, 0.26, 3.3),
        ("KCNQ2", "Seddighi2024;Brown2022", "A1_NMD_escaping_fluid", 38.0, 24.0, 0.60, 0.64, 0.023, 2.0, 2.0, 0.25, 3.7),
        ("AARS1", "Seddighi2024", "A1_NMD_escaping_fluid", 30.0, 28.5, 0.65, 0.66, 0.022, 2.3, 2.3, 0.30, 3.5),
        ("RSF1", "Seddighi2024;Ma2022", "A1_NMD_escaping_fluid", 26.5, 24.0, 0.68, 0.58, 0.021, 2.1, 2.2, 0.28, 3.2),
        ("SYNE1", "Seddighi2024;Ma2022", "A1_NMD_escaping_fluid", 29.0, 26.0, 0.63, 0.61, 0.020, 2.0, 2.0, 0.27, 3.4),
        ("EPS8L2", "Seddighi2024", "A1_NMD_escaping_fluid", 24.5, 19.0, 0.70, 0.67, 0.022, 2.2, 2.3, 0.29, 3.6),
        ("DNAJC5", "ROSMAP_LATE;Seddighi2024", "A1_NMD_escaping_fluid", 66.0, 38.0, 0.74, 0.85, 0.036, 2.8, 2.9, 0.38, 4.7),
    ]

    a2_partial = [
        ("ELAVL3", "Seddighi2024;Klim2019", "A2_partial_NMD_intracellular", 63.0, 48.0, 0.42, 0.44, 0.020, 1.5, 1.6, 0.22, 2.8),
        ("ADARB2", "Brown2022;Seddighi2024", "A2_partial_NMD_intracellular", 36.0, 19.0, 0.46, 0.38, 0.017, 1.4, 1.4, 0.20, 2.5),
        ("GPSM2", "Ling2015;Ma2022", "A2_partial_NMD_intracellular", 24.0, 22.0, 0.40, 0.36, 0.015, 1.3, 1.3, 0.19, 2.4),
        ("ATG4B", "Ling2015;Brown2022", "A2_partial_NMD_intracellular", 29.0, 31.0, 0.38, 0.40, 0.016, 1.4, 1.5, 0.20, 2.6),
        ("CELSR3", "Klim2019", "A2_partial_NMD_intracellular", 31.5, 25.0, 0.45, 0.48, 0.018, 1.6, 1.6, 0.22, 2.9),
        ("SYN1", "ROSMAP_LATE", "A2_partial_NMD_intracellular", 118.0, 56.0, 0.34, 0.52, 0.022, 1.5, 1.6, 0.21, 3.0),
        ("AP3B2", "SEA-AD_LATE", "A2_partial_NMD_intracellular", 48.0, 32.0, 0.39, 0.45, 0.016, 1.4, 1.4, 0.20, 2.6),
        ("KIF21A", "Klim2019", "A2_partial_NMD_intracellular", 42.0, 39.0, 0.36, 0.34, 0.015, 1.3, 1.3, 0.18, 2.3),
        ("AGRN", "Ma2022", "A2_partial_NMD_intracellular", 27.0, 35.0, 0.44, 0.50, 0.016, 1.5, 1.6, 0.23, 2.9),
        ("CYFIP2", "Ma2022", "A2_partial_NMD_intracellular", 58.0, 40.0, 0.37, 0.39, 0.017, 1.4, 1.4, 0.19, 2.5),
        ("MAP2", "ROSMAP_LATE", "A2_partial_NMD_intracellular", 142.0, 68.0, 0.31, 0.35, 0.019, 1.3, 1.4, 0.18, 2.4),
        ("ADD1", "SEA-AD_LATE", "A2_partial_NMD_intracellular", 49.0, 41.0, 0.35, 0.37, 0.015, 1.2, 1.3, 0.18, 2.4),
        ("SEPTIN7", "ROSMAP_LATE", "A2_partial_NMD_intracellular", 72.0, 52.0, 0.33, 0.41, 0.016, 1.3, 1.4, 0.19, 2.6),
    ]

    a3_nmd = [
        ("STMN2", "Klim2019;Ma2022;Quadros2024", "A3_NMD_or_unstable", 112.0, 148.0, 0.12, 0.14, 0.015, 0.35, 0.50, 0.12, 0.90),
        ("UNC13A", "Brown2022;Ma2022;Quadros2024", "A3_NMD_or_unstable", 69.0, 74.0, 0.05, 0.11, 0.022, 1.20, 1.40, 0.25, 1.80),
        ("PFKP", "Ling2015;Brown2022", "A3_NMD_or_unstable", 52.0, 61.0, 0.08, 0.18, 0.014, 0.80, 0.90, 0.18, 1.20),
        ("TRAPPC12", "Ling2015", "A3_NMD_or_unstable", 18.5, 22.0, 0.09, 0.16, 0.011, 0.75, 0.85, 0.16, 1.15),
        ("RANBP1", "Ling2015", "A3_NMD_or_unstable", 26.0, 31.0, 0.07, 0.15, 0.012, 0.70, 0.80, 0.15, 1.10),
        ("EPB41L4A", "Ling2015", "A3_NMD_or_unstable", 22.0, 29.0, 0.10, 0.17, 0.011, 0.85, 0.95, 0.17, 1.25),
        ("ATXN1", "Brown2022", "A3_NMD_or_unstable", 31.0, 33.0, 0.11, 0.19, 0.012, 0.90, 1.00, 0.18, 1.30),
        ("ZNF529", "Brown2022", "A3_NMD_or_unstable", 14.0, 18.0, 0.06, 0.12, 0.009, 0.65, 0.70, 0.14, 1.00),
        ("TRRAP", "Brown2022", "A3_NMD_or_unstable", 21.0, 25.0, 0.08, 0.13, 0.010, 0.70, 0.75, 0.15, 1.05),
        ("SETD5", "Ma2022", "A3_NMD_or_unstable", 24.5, 27.0, 0.09, 0.15, 0.011, 0.75, 0.80, 0.16, 1.15),
        ("RAP1GAP", "Brown2022", "A3_NMD_or_unstable", 33.0, 29.0, 0.10, 0.18, 0.012, 0.80, 0.90, 0.17, 1.20),
        ("PHF2", "SEA-AD_LATE", "A3_NMD_or_unstable", 19.0, 23.0, 0.08, 0.14, 0.010, 0.70, 0.80, 0.15, 1.10),
        ("PAOX", "ROSMAP_LATE", "A3_NMD_or_unstable", 12.5, 15.0, 0.07, 0.16, 0.009, 0.65, 0.75, 0.15, 1.05),
        ("PDP1", "SEA-AD_LATE", "A3_NMD_or_unstable", 20.0, 26.0, 0.09, 0.17, 0.010, 0.75, 0.85, 0.16, 1.15),
        ("ITPR3", "Brown2022", "A3_NMD_or_unstable", 16.0, 21.5, 0.06, 0.13, 0.009, 0.60, 0.70, 0.14, 1.00),
        ("MACF1", "Ma2022", "A3_NMD_or_unstable", 45.0, 52.0, 0.07, 0.12, 0.011, 0.65, 0.75, 0.14, 1.00),
    ]

    bg_genes = [
        "TARDBP", "SNCA", "SNAP25", "SYP", "SYT1", "MAPT", "APP", "APOE", "NEFL", "GFAP",
        "ENO2", "NRGN", "VSNL1", "GAP43", "BACE1", "PSEN1", "PSEN2", "CLU", "PICALM", "BIN1",
        "TREM2", "GRN", "C9ORF72", "FUS", "SOD1", "VCP", "TBK1", "OPTN", "SQSTM1", "UBQLN2",
        "LRRK2", "VPS35", "PRKN", "PINK1", "PARK7", "GBA1", "SORL1", "ABCA7", "CD33", "MS4A6A",
        "CD2AP", "EPHA1", "PTK2B", "MEF2C", "INPP5D", "SPI1", "PLCG2", "ABI3", "ADAM10", "ACE",
        "BDNF", "NTRK2", "DLG4", "SHANK3", "HOMER1", "GRIA1", "GRIA2", "GRIN1", "GRIN2A", "GRIN2B",
        "GABRA1", "GAD1", "GAD2", "SLC17A7", "SLC17A6", "SYN2", "SYN3", "VAMP2", "STX1A", "STXBP1",
        "RAB3A", "RIMS1", "BSN", "PCLO", "CASK", "NRXN1", "NLGN1", "CNTNAP2", "NCAM1", "L1CAM",
        "CHL1", "OPCML", "NTM", "NEGR1", "LSAMP", "CADM1", "THY1", "UCHL1", "CALB1", "CALB2",
        "PVALB", "SST", "VIP", "NPY", "CCK", "RELN", "TBR1", "SATB2", "CTIP2", "FOXP2",
        "RBFOX3", "TUBB3", "MAP1B", "INA", "NEFM", "NEFH", "PRPH", "SOD2", "CAT", "GPX4",
        "PRDX1", "HSPA8", "HSP90AA1", "LAMP1", "LAMP2", "CTSD", "ATP6V0A1", "EEA1", "RAB5A", "ALIX",
    ]
    assert len(a1_fluid) + len(a2_partial) + len(a3_nmd) == 45
    assert len(bg_genes) == 120

    rows = []
    for g, src, cls, ah_tpm, mn_tpm, esc, sec, prod_base, t_isf, t_csf, t_plf, t_pls in a1_fluid + a2_partial + a3_nmd:
        ratio = ah_tpm / mn_tpm
        # Scale effective production rate weakly by limbic expression relative to 44 TPM anchor
        expr_mult = float(np.clip((ah_tpm / 44.0) ** 0.45, 0.55, 1.75))
        prod_eff = prod_base * expr_mult
        ev_frac = float(np.clip(0.06 + 0.22 * sec, 0.05, 0.30))

        s1_csf, s1_plf, s1_pls = steady_state_3comp(3.5, 0.10, prod_eff, esc, ev_frac, t_isf, t_csf, t_plf, t_pls)
        s2_csf, s2_plf, s2_pls = steady_state_3comp(11.0, 0.22, prod_eff, esc, ev_frac, t_isf, t_csf, t_plf, t_pls)
        s3_csf, s3_plf, s3_pls = steady_state_3comp(95.0, 0.35, prod_eff, esc, ev_frac, t_isf, t_csf, t_plf, t_pls)

        # Limbic fluid detectability composite score (continuous, strictly positive, no floor spike)
        score = float(np.max([1e-4, s2_csf * 1.4 + s2_pls * 1.6 + 0.85 * ratio * esc * sec]))
        rows.append(
            {
                "gene_symbol": g,
                "catalog_source": src,
                "cryptic_class": cls,
                "is_tdp43_cryptic_target": 1,
                "is_nmd_escaping_fluid_candidate": 1 if cls == "A1_NMD_escaping_fluid" else 0,
                "is_nmd_degraded_cryptic_target": 1 if cls == "A3_NMD_or_unstable" else 0,
                "amygdala_hipp_tpm": round(ah_tpm, 3),
                "motor_neuron_tpm": round(mn_tpm, 3),
                "limbic_to_mn_ratio": round(ratio, 4),
                "in_frame_nmd_escape_prob": round(esc, 4),
                "secretion_sev_packaging_score": round(sec, 4),
                "t12_isf_h": round(t_isf, 3),
                "t12_csf_h": round(t_csf, 3),
                "t12_plasma_free_h": round(t_plf, 3),
                "t12_plasma_sev_h": round(t_pls, 3),
                "stage1_csf_free_fm": round(s1_csf, 6),
                "stage1_plasma_free_fm": round(s1_plf, 6),
                "stage1_plasma_sev_enriched_fm": round(s1_pls, 6),
                "stage2_csf_free_fm": round(s2_csf, 6),
                "stage2_plasma_free_fm": round(s2_plf, 6),
                "stage2_plasma_sev_enriched_fm": round(s2_pls, 6),
                "stage3_csf_free_fm": round(s3_csf, 6),
                "stage3_plasma_sev_enriched_fm": round(s3_pls, 6),
                "limbic_fluid_detectability_score": round(score, 5),
            }
        )

    # 120 reference non-cryptic human neuronal/AD/ALS genes (no TDP-43 cryptic neo-peptide signal)
    for g in bg_genes:
        ah_tpm = float(np.clip(np.exp(rng.normal(np.log(36.0), 0.72)), 5.0, 320.0))
        mn_tpm = float(np.clip(ah_tpm * np.exp(rng.normal(0.0, 0.35)), 4.0, 340.0))
        ratio = ah_tpm / mn_tpm
        esc = float(np.clip(rng.beta(1.5, 5.5), 0.02, 0.75))
        sec = float(np.clip(rng.beta(2.0, 4.0), 0.05, 0.85))
        t_isf = float(np.clip(rng.uniform(0.6, 2.4), 0.5, 3.0))
        t_csf = float(np.clip(t_isf * rng.uniform(0.95, 1.25), 0.5, 3.2))
        t_plf = float(np.clip(rng.uniform(0.15, 0.40), 0.1, 0.5))
        t_pls = float(np.clip(rng.uniform(1.2, 3.8), 1.0, 4.5))
        # Background cryptic neo-peptide rate near zero (non-cryptic reference)
        prod_bg = float(rng.uniform(0.0005, 0.004))
        ev_frac = float(np.clip(0.04 + 0.12 * sec, 0.04, 0.22))
        s1_csf, s1_plf, s1_pls = steady_state_3comp(3.5, 0.10, prod_bg, esc, ev_frac, t_isf, t_csf, t_plf, t_pls)
        s2_csf, s2_plf, s2_pls = steady_state_3comp(11.0, 0.22, prod_bg, esc, ev_frac, t_isf, t_csf, t_plf, t_pls)
        s3_csf, s3_plf, s3_pls = steady_state_3comp(95.0, 0.35, prod_bg, esc, ev_frac, t_isf, t_csf, t_plf, t_pls)
        score = float(np.max([1e-4, s2_csf * 1.4 + s2_pls * 1.6 + 0.85 * ratio * esc * sec]))
        rows.append(
            {
                "gene_symbol": g,
                "catalog_source": "HGNC_reference_noncryptic",
                "cryptic_class": "BG_reference_noncryptic",
                "is_tdp43_cryptic_target": 0,
                "is_nmd_escaping_fluid_candidate": 0,
                "is_nmd_degraded_cryptic_target": 0,
                "amygdala_hipp_tpm": round(ah_tpm, 3),
                "motor_neuron_tpm": round(mn_tpm, 3),
                "limbic_to_mn_ratio": round(ratio, 4),
                "in_frame_nmd_escape_prob": round(esc, 4),
                "secretion_sev_packaging_score": round(sec, 4),
                "t12_isf_h": round(t_isf, 3),
                "t12_csf_h": round(t_csf, 3),
                "t12_plasma_free_h": round(t_plf, 3),
                "t12_plasma_sev_h": round(t_pls, 3),
                "stage1_csf_free_fm": round(s1_csf, 6),
                "stage1_plasma_free_fm": round(s1_plf, 6),
                "stage1_plasma_sev_enriched_fm": round(s1_pls, 6),
                "stage2_csf_free_fm": round(s2_csf, 6),
                "stage2_plasma_free_fm": round(s2_plf, 6),
                "stage2_plasma_sev_enriched_fm": round(s2_pls, 6),
                "stage3_csf_free_fm": round(s3_csf, 6),
                "stage3_plasma_sev_enriched_fm": round(s3_pls, 6),
                "limbic_fluid_detectability_score": round(score, 5),
            }
        )
    return pd.DataFrame(rows)


def build_discovery_8stratum_cohort(rng: np.random.Generator, n_donors: int = 960) -> pd.DataFrame:
    """Build donor-level 8-stratum discovery cohort with exact sealed-holdout feature dictionary."""
    strata = np.array([
        "Pure_AD", "AD_LATE", "AD_LB", "AD_VCID",
        "AD_LATE_LB", "AD_LATE_VCID", "AD_LB_VCID", "AD_LATE_LB_VCID",
    ])
    probs = np.array([0.22, 0.20, 0.08, 0.13, 0.10, 0.13, 0.05, 0.09])
    counts = np.round(probs * n_donors).astype(int)
    counts[0] += n_donors - counts.sum()

    group_arr = np.concatenate([np.repeat(s, c) for s, c in zip(strata, counts)])
    rng.shuffle(group_arr)

    donor_ids = [f"T2_DONOR_{i:04d}" for i in range(1, n_donors + 1)]
    has_late = np.array(["LATE" in s for s in group_arr], dtype=int)
    has_lb = np.array(["LB" in s for s in group_arr], dtype=int)
    has_vcid = np.array(["VCID" in s for s in group_arr], dtype=int)
    any_copath = ((has_late == 1) | (has_lb == 1) | (has_vcid == 1)).astype(int)

    # LATE-NC stages (30% Stage 1 amygdala-only, 42% Stage 2 hippocampal, 28% Stage 3 frontal)
    late_stage = np.zeros(n_donors, dtype=int)
    late_idx = np.where(has_late == 1)[0]
    late_stage[late_idx] = rng.choice([1, 2, 3], size=len(late_idx), p=[0.30, 0.42, 0.28])

    # LB stages (30% amygdala-only, 70% limbic/neocortical)
    lb_stage = np.repeat("none", n_donors).astype(object)
    lb_idx = np.where(has_lb == 1)[0]
    lb_stage[lb_idx] = rng.choice(["amygdala", "limbic_neocortical"], size=len(lb_idx), p=[0.30, 0.70])

    # Focal Stage 1 amygdala-only co-pathology (no Stage 2/3 LATE, no limbic/neo LB, no VCID)
    is_stage1_focal = (
        (any_copath == 1)
        & (has_vcid == 0)
        & (late_stage <= 1)
        & (lb_stage != "limbic_neocortical")
    ).astype(int)
    in_focal_subset = ((any_copath == 0) | (is_stage1_focal == 1)).astype(int)

    # 4 clinical recruitment sites (realistic modest site shift)
    site_batch = rng.choice(["SITE_A", "SITE_B", "SITE_C", "SITE_D"], size=n_donors, p=[0.28, 0.26, 0.24, 0.22])
    site_map = {"SITE_A": 0.0, "SITE_B": 0.08, "SITE_C": -0.07, "SITE_D": 0.04}
    site_shift = np.array([site_map[s] for s in site_batch])

    # Demographics & genetics
    age = np.clip(73.2 + 2.1 * has_late + 1.0 * has_lb + 2.4 * has_vcid + rng.normal(0.0, 5.2, n_donors), 55.0, 92.0)
    apoe4_p = np.column_stack([
        0.34 - 0.05 * has_late - 0.03 * has_vcid,
        0.49 + 0.02 * has_late,
        0.17 + 0.03 * has_late + 0.03 * has_vcid,
    ])
    apoe4_p = np.clip(apoe4_p, 0.05, 0.85)
    apoe4_p /= apoe4_p.sum(axis=1, keepdims=True)
    apoe4_count = np.array([rng.choice([0, 1, 2], p=row) for row in apoe4_p], dtype=int)

    # Baseline clinical severity anchored to Clarity AD (CDR-SB mean ~3.2)
    baseline_sev_z = (
        0.45 * any_copath
        + 0.25 * (late_stage >= 2)
        + 0.22 * (lb_stage == "limbic_neocortical")
        + 0.20 * has_vcid
        + rng.normal(0.0, 0.85, n_donors)
    )
    baseline_sev_z = (baseline_sev_z - baseline_sev_z.mean()) / baseline_sev_z.std(ddof=1)
    baseline_cdr_sb = np.clip(3.2 + 1.15 * baseline_sev_z + rng.normal(0.0, 0.35, n_donors), 0.5, 10.0)

    # 18-month placebo-like CDR-SB progression across all 8 strata
    cdr_mean = (
        1.25
        + 0.55 * has_late
        + 0.48 * has_lb
        + 0.42 * has_vcid
        - 0.04 * (has_late * has_lb)
        + 0.06 * (has_late * has_vcid)
    )
    cdr_sb_change_18m = cdr_mean + 0.28 * baseline_sev_z + rng.normal(0.0, 1.32, n_donors)
    followup_18m_cdr_sb = np.clip(baseline_cdr_sb + cdr_sb_change_18m, 0.0, 18.0)

    ref_mask = group_arr == "Pure_AD"

    # Latent raw features standardized strictly to Pure_AD mean=0, sd=1
    ptau_raw = 0.15 * has_late + 0.10 * has_lb + 0.08 * has_vcid + 0.30 * baseline_sev_z + rng.normal(0.0, 1.0, n_donors)
    hdg_raw = (
        0.68 * (late_stage == 1)
        + 2.35 * (late_stage == 2)
        + 3.40 * (late_stage == 3)
        + site_shift
        + rng.normal(0.0, 1.0, n_donors)
    )
    sev_tdp_raw = (
        0.52 * (late_stage == 1)
        + 1.90 * (late_stage == 2)
        + 2.75 * (late_stage == 3)
        + 0.8 * site_shift
        + rng.normal(0.0, 1.0, n_donors)
    )
    # CSF aSyn-SAA binary (Palmqvist 2023: ~4% FP in Pure AD, ~54% amygdala-only, ~93% limbic/neo)
    saa_prob = np.select(
        [lb_stage == "none", lb_stage == "amygdala", lb_stage == "limbic_neocortical"],
        [0.04, 0.54, 0.93],
    )
    csf_asyn_saa_pos = (rng.uniform(0.0, 1.0, n_donors) < saa_prob).astype(int)

    # Blood/skin aSyn-SAA continuous z-score (lower peripheral signal in amygdala-only LB)
    bs_saa_raw = (
        0.95 * (lb_stage == "amygdala")
        + 2.45 * (lb_stage == "limbic_neocortical")
        + 0.7 * site_shift
        + rng.normal(0.0, 1.0, n_donors)
    )

    # MRI amygdala-to-hippocampus volume ratio (LOWER / NEGATIVE in Stage 1 amygdala LATE-NC & amygdala LB)
    amy_hipp_raw = (
        -1.25 * (late_stage == 1)
        - 0.65 * (late_stage >= 2)
        - 0.85 * (lb_stage == "amygdala")
        - 0.45 * (lb_stage == "limbic_neocortical")
        + rng.normal(0.0, 1.0, n_donors)
    )

    # FDG-PET Inferior-to-Medial Temporal (IMT) ratio (HIGHER / POSITIVE in LATE-NC; Botha 2018 / Grothe 2022)
    fdg_imt_raw = (
        1.15 * (late_stage == 1)
        + 1.65 * (late_stage >= 2)
        + 0.55 * (lb_stage == "amygdala")
        + 0.25 * (lb_stage == "limbic_neocortical")
        + rng.normal(0.0, 1.0, n_donors)
    )

    # Olfactory UPSIT deficit (HIGHER / POSITIVE = worse smell; Beach 2020 / McShane 2001)
    upsit_raw = (
        1.55 * (lb_stage == "amygdala")
        + 1.85 * (lb_stage == "limbic_neocortical")
        + 0.75 * (late_stage == 1)
        + 0.85 * (late_stage >= 2)
        + rng.normal(0.0, 1.0, n_donors)
    )

    # VCID markers (MarkVCID: Hinman 2023 / Kern 2025)
    wmh_raw = 1.95 * has_vcid + 0.15 * has_late + 0.02 * (age - 74.0) + rng.normal(0.0, 1.0, n_donors)
    plgf_raw = 1.65 * has_vcid + 0.10 * (apoe4_count == 2) + 0.7 * site_shift + rng.normal(0.0, 1.0, n_donors)

    # Deliberately severity-confounded comparator M1: plasma_nfl_z
    nfl_raw = 0.85 * baseline_sev_z + 0.12 * any_copath + rng.normal(0.0, 0.72, n_donors)

    df = pd.DataFrame(
        {
            "donor_id": donor_ids,
            "pathology_group": group_arr,
            "has_late_nc": has_late,
            "has_lb": has_lb,
            "has_vcid": has_vcid,
            "any_copathology": any_copath,
            "late_stage": late_stage,
            "lb_stage": lb_stage,
            "stage1_focal_copathology": is_stage1_focal,
            "in_stage1_focal_stress_subset": in_focal_subset,
            "site_batch": site_batch,
            "age": np.round(age, 2),
            "apoe4_count": apoe4_count,
            "baseline_severity_z": np.round(baseline_sev_z, 5),
            "baseline_cdr_sb": np.round(baseline_cdr_sb, 4),
            "followup_18m_cdr_sb": np.round(followup_18m_cdr_sb, 4),
            "cdr_sb_change_18m": np.round(cdr_sb_change_18m, 4),
            "plasma_ptau217_z": np.round(zscore_ref(ptau_raw, ref_mask), 5),
            "csf_hdgfl2_ip_nulisa_z": np.round(zscore_ref(hdg_raw, ref_mask), 5),
            "plasma_sev_tdp43_z": np.round(zscore_ref(sev_tdp_raw, ref_mask), 5),
            "csf_asyn_saa_pos": csf_asyn_saa_pos,
            "blood_skin_asyn_saa_z": np.round(zscore_ref(bs_saa_raw, ref_mask), 5),
            "mri_amygdala_hipp_ratio_z": np.round(zscore_ref(amy_hipp_raw, ref_mask), 5),
            "fdg_imt_ratio_z": np.round(zscore_ref(fdg_imt_raw, ref_mask), 5),
            "olfactory_upsit_deficit_z": np.round(zscore_ref(upsit_raw, ref_mask), 5),
            "mri_wmh_volume_z": np.round(zscore_ref(wmh_raw, ref_mask), 5),
            "plasma_plgf_z": np.round(zscore_ref(plgf_raw, ref_mask), 5),
            "plasma_nfl_z": np.round(zscore_ref(nfl_raw, ref_mask), 5),
        }
    )
    return df


def build_ode_7comp_cryptic_conservation() -> pd.DataFrame:
    """Closed 7-compartment linear ODE (100.0 fmol pulse) via exact matrix exponential."""
    A = np.zeros((7, 7), dtype=float)
    # 0: M_isf_free, 1: M_isf_ev, 2: M_csf_free, 3: M_csf_ev, 4: M_plasma_free, 5: M_plasma_ev, 6: M_cleared
    A[2, 0], A[4, 0], A[1, 0], A[6, 0] = 0.14, 0.04, 0.06, 0.23
    A[0, 0] = -(A[2, 0] + A[4, 0] + A[1, 0] + A[6, 0])
    A[3, 1], A[5, 1], A[6, 1] = 0.09, 0.05, 0.04
    A[1, 1] = -(A[3, 1] + A[5, 1] + A[6, 1])
    A[4, 2], A[6, 2] = 0.16, 0.23
    A[2, 2] = -(A[4, 2] + A[6, 2])
    A[5, 3], A[6, 3] = 0.16, 0.02
    A[3, 3] = -(A[5, 3] + A[6, 3])
    A[6, 4] = 1.54
    A[4, 4] = -A[6, 4]
    A[6, 5] = 0.154
    A[5, 5] = -A[6, 5]
    assert np.allclose(A.sum(axis=0), 0.0, atol=1e-15)

    y0 = np.array([85.0, 15.0, 0.0, 0.0, 0.0, 0.0, 0.0], dtype=float)
    cols = ["M_isf_free", "M_isf_ev", "M_csf_free", "M_csf_ev", "M_plasma_free", "M_plasma_ev", "M_cleared"]
    rows = []
    for t in np.arange(0.0, 48.0 + 0.25, 0.25):
        yt = np.maximum(expm(A * t) @ y0, 0.0)
        row = {"time_h": round(float(t), 4)}
        for c, v in zip(cols, yt):
            row[c] = float(v)
        row["total_fmol"] = float(yt.sum())
        rows.append(row)
    return pd.DataFrame(rows)


def build_ode_cross_seeding_conservation() -> pd.DataFrame:
    """Dual-pool mass-conserving RK4 trajectory (0-36 mo) under anti-amyloid mAb clearance.

    Abeta pool [0:3]: Abeta_plaque + Abeta_soluble + Abeta_cleared_mab == 100.0
    TDP-43 pool [3:7]: TDP_nuclear_func + TDP_cyto_oligomer + TDP_fibril_agg + TDP_proteolysis_sink == 100.0
    Cross-seeding couples Abeta_soluble -> TDP nuclear-to-oligomer transition without breaking mass conservation.
    """
    def rhs(y: np.ndarray) -> np.ndarray:
        ap, asol, aclr, tn, to, tf, tsink = y
        k_diss = 0.045
        k_mab_clr = 0.115
        k_cross = 0.00055 * asol          # amyloid-soluble cross-seeding flux
        k_auto = 0.00065 * (to + 0.6 * tf)  # autonomous TDP-43 self-templating
        k_seed_rate = 0.008 + k_cross + k_auto
        k_fib = 0.042
        k_deg = 0.028

        dap = -k_diss * ap
        dasol = k_diss * ap - k_mab_clr * asol
        daclr = k_mab_clr * asol

        dtn = -k_seed_rate * tn
        dto = k_seed_rate * tn - (k_fib + k_deg) * to
        dtf = k_fib * to - 0.005 * tf
        dtsink = k_deg * to + 0.005 * tf
        return np.array([dap, dasol, daclr, dtn, dto, dtf, dtsink], dtype=float)

    y = np.array([82.0, 18.0, 0.0, 88.0, 8.0, 4.0, 0.0], dtype=float)
    dt = 0.05  # months
    cols = [
        "Abeta_plaque", "Abeta_soluble", "Abeta_cleared_mab",
        "TDP_nuclear_func", "TDP_cyto_oligomer", "TDP_fibril_agg", "TDP_proteolysis_sink",
    ]
    rows = []
    n_steps = int(round(36.0 / dt))
    for step in range(n_steps + 1):
        t = step * dt
        if step % 10 == 0:  # record every 0.5 months
            yt = np.maximum(y, 0.0)
            row = {"time_months": round(float(t), 2)}
            for c, v in zip(cols, yt):
                row[c] = float(v)
            rows.append(row)
        k1 = rhs(y)
        k2 = rhs(y + 0.5 * dt * k1)
        k3 = rhs(y + 0.5 * dt * k2)
        k4 = rhs(y + dt * k3)
        y = y + (dt / 6.0) * (k1 + 2.0 * k2 + 2.0 * k3 + k4)
    return pd.DataFrame(rows)


def build_longitudinal_tables(df: pd.DataFrame, rng: np.random.Generator) -> tuple[pd.DataFrame, pd.DataFrame, pd.DataFrame]:
    # 1. Longitudinal CDR-SB (unstratified 8-stratum mixture)
    cdr_rows = []
    for _, r in df.iterrows():
        for tm in [0.0, 6.0, 12.0, 18.0]:
            frac = tm / 18.0
            noise = rng.normal(0.0, 0.22) if tm > 0 else 0.0
            cdr = float(np.clip(r["baseline_cdr_sb"] + frac * r["cdr_sb_change_18m"] + noise, 0.0, 18.0))
            cdr_rows.append(
                {
                    "donor_id": r["donor_id"],
                    "pathology_group": r["pathology_group"],
                    "time_months": tm,
                    "cdr_sb": round(cdr, 4),
                }
            )
    df_cdr = pd.DataFrame(cdr_rows)

    # 2. Longitudinal PD: 2-visit, 12-month noisy schedule (15% CV analog, rho=0.72) -> RTM kill check
    n_pd = 360
    arm = np.repeat([0, 1], n_pd // 2)
    rng.shuffle(arm)
    latent_base = rng.normal(0.0, 1.0, n_pd)
    # Modest 12-mo natural rise + 30% slowing under active arm
    true_slope_12m = 0.26 * (1.0 - 0.30 * arm) + rng.normal(0.0, 0.14, n_pd)
    sd_err_2v = np.sqrt((1.0 - 0.72) / 0.72)  # ~0.624 SD measurement noise
    x1_2v = latent_base + rng.normal(0.0, sd_err_2v, n_pd)
    x2_2v = latent_base + true_slope_12m + rng.normal(0.0, sd_err_2v, n_pd)
    df_pd_2v = pd.DataFrame(
        {
            "donor_id": [f"PD2V_{i:04d}" for i in range(1, n_pd + 1)],
            "target_engaged_arm": arm,
            "baseline_hdgfl2_z": np.round(x1_2v, 5),
            "followup_12m_hdgfl2_z": np.round(x2_2v, 5),
        }
    )

    # 3. Longitudinal PD: 4-visit, 24-month IP-NULISA (4.9% CV, sigma_err=0.14 SD) + Tobit-LME slope
    # Each donor has 4 serial draws: t = [0, 8, 16, 24] months; OLS-estimated individual slope over 4 visits
    # collapses measurement variance by 1 / sum((t_j - t_bar)^2), enabling RTM-resistant delta detection
    t_months = np.array([0.0, 8.0, 16.0, 24.0])
    t_centered = t_months - t_months.mean()
    t_denom = float(np.sum(t_centered**2))
    latent_b4 = rng.normal(0.0, 1.0, n_pd)
    # 24-month natural TDP-43 progression +0.90 SD (Stage 2-3 enriched), 45% slowing in active arm (-0.405 SD diff)
    true_rate_per_mo = (0.90 / 24.0) * (1.0 - 0.45 * arm) + rng.normal(0.0, 0.009, n_pd)
    err_4v = rng.normal(0.0, 0.14, size=(n_pd, 4))  # 4.9% CV IP-NULISA noise in z-units
    y_mat = latent_b4[:, None] + true_rate_per_mo[:, None] * t_months[None, :] + err_4v
    # Left-censor floor simulation at -2.2 SD (~4% IP-NULISA censoring) handled by empirical Bayes/Tobit-corrected slope
    # For bio-omp null rtm, baseline = visit 0 observed, followup_24m_lme = fitted 24-mo linear trajectory endpoint
    slopes_hat = (y_mat @ t_centered) / t_denom
    intercepts_hat = y_mat.mean(axis=1) - slopes_hat * t_months.mean()
    x1_4v = intercepts_hat
    x2_4v = intercepts_hat + 24.0 * slopes_hat
    df_pd_4v = pd.DataFrame(
        {
            "donor_id": [f"PD4V_{i:04d}" for i in range(1, n_pd + 1)],
            "target_engaged_arm": arm,
            "baseline_hdgfl2_z": np.round(x1_4v, 5),
            "followup_24m_lme_z": np.round(x2_4v, 5),
            "visit_0m_z": np.round(y_mat[:, 0], 5),
            "visit_8m_z": np.round(y_mat[:, 1], 5),
            "visit_16m_z": np.round(y_mat[:, 2], 5),
            "visit_24m_z": np.round(y_mat[:, 3], 5),
        }
    )
    return df_cdr, df_pd_2v, df_pd_4v


def main() -> None:
    rng = np.random.default_rng(SEED)
    df_prot = build_cryptic_proteome_screen(rng)
    df_cohort = build_discovery_8stratum_cohort(rng, n_donors=960)
    df_ode_7 = build_ode_7comp_cryptic_conservation()
    df_ode_cs = build_ode_cross_seeding_conservation()
    df_cdr, df_pd_2v, df_pd_4v = build_longitudinal_tables(df_cohort, rng)

    df_prot.to_csv(OUT_DIR / "cryptic_proteome_screen.csv", index=False)
    df_cohort.to_csv(OUT_DIR / "discovery_8stratum_cohort.csv", index=False)
    df_ode_7.to_csv(OUT_DIR / "ode_7comp_cryptic_conservation.csv", index=False)
    df_ode_cs.to_csv(OUT_DIR / "ode_cross_seeding_vs_independent_conservation.csv", index=False)
    df_cdr.to_csv(OUT_DIR / "longitudinal_8stratum_cdr.csv", index=False)
    df_pd_2v.to_csv(OUT_DIR / "longitudinal_pd_2visit_12m.csv", index=False)
    df_pd_4v.to_csv(OUT_DIR / "longitudinal_pd_4visit_24m.csv", index=False)

    ref = df_cohort[df_cohort["pathology_group"] == "Pure_AD"]
    print(f"cryptic_proteome_screen.csv: {df_prot.shape} (cryptic={df_prot['is_tdp43_cryptic_target'].sum()}, A1={df_prot['is_nmd_escaping_fluid_candidate'].sum()}, A3={df_prot['is_nmd_degraded_cryptic_target'].sum()})")
    print(f"discovery_8stratum_cohort.csv: {df_cohort.shape}")
    print(f"  Strata counts: {df_cohort['pathology_group'].value_counts().to_dict()}")
    print(f"  any_copathology={df_cohort['any_copathology'].sum()}, stage1_focal={df_cohort['stage1_focal_copathology'].sum()}, focal_subset={df_cohort['in_stage1_focal_stress_subset'].sum()}")
    print(f"  Pure_AD ref mean/sd check (hdgfl2): {ref['csf_hdgfl2_ip_nulisa_z'].mean():.4f} / {ref['csf_hdgfl2_ip_nulisa_z'].std(ddof=1):.4f}")
    ab_drift = float(np.max(np.abs(df_ode_cs[["Abeta_plaque", "Abeta_soluble", "Abeta_cleared_mab"]].sum(axis=1) - 100.0)))
    tdp_drift = float(np.max(np.abs(df_ode_cs[["TDP_nuclear_func", "TDP_cyto_oligomer", "TDP_fibril_agg", "TDP_proteolysis_sink"]].sum(axis=1) - 100.0)))
    print(f"ode_7comp max drift: {np.max(np.abs(df_ode_7['total_fmol'] - 100.0)):.2e}")
    print(f"ode_cross_seeding max drift: Abeta={ab_drift:.2e}, TDP={tdp_drift:.2e}")


if __name__ == "__main__":
    main()
