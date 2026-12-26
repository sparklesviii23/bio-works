"""Reproduce the PH analysis, public reanalysis, conditional proofs and reports.

Use the specified Python environment. The methods supplement gives the commands.
No source in the supplied research archive runs. Only public data are retrieved.
"""

import argparse, os, sys, subprocess, time
from pathlib import Path

ROOT = Path(__file__).resolve().parent
os.chdir(ROOT)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "mode",
        choices=["all", "analysis", "report", "check"],
        nargs="?",
        default="check",
    )
    parser.add_argument(
        "--archive",
        type=Path,
        default=Path.home() / "Downloads" / "PH-Complete-Research.zip",
    )
    parser.add_argument(
        "--from-step", help="Resume from an analysis stage after fixing a failed run."
    )
    parser.add_argument(
        "--keep-nuclei",
        action="store_true",
        help="Keep large individual downloaded h5 matrices after reduction.",
    )
    args = parser.parse_args()
    if not __debug__:
        raise SystemExit("Python optimization disables required assertions.")
    for d in [
        "results",
        "cache",
        "cache/geo",
        "cache/genetics",
        "tmp/runlogs",
        "tmp/pdfs",
        "output/pdf",
        "audit",
    ]:
        Path(d).mkdir(exist_ok=True, parents=True)
    env = os.environ.copy()
    env.update(
        PYTHONPATH=str(ROOT / "src"),
        PYTHONHASHSEED="0",
        SYMPY_GROUND_TYPES="python",
        PYTHONUNBUFFERED="1",
        OPENBLAS_NUM_THREADS="1",
        VECLIB_MAXIMUM_THREADS="1",
        OMP_NUM_THREADS="1",
        MKL_NUM_THREADS="1",
        MPLBACKEND="Agg",
    )
    for cert in [
        "/opt/homebrew/etc/openssl@4/cert.pem",
        "/etc/ssl/certs/ca-certificates.crt",
        "/etc/ssl/cert.pem",
    ]:
        if Path(cert).exists():
            env.setdefault("SSL_CERT_FILE", cert)
            break
    steps = []

    def py(key, *argv):
        steps.append((key, [sys.executable, "src/" + key + ".py", *map(str, argv)]))

    def expr(key, s):
        steps.append((key, [sys.executable, "-c", s]))

    if args.mode in ("all", "analysis"):
        py("ingest", args.archive.expanduser().resolve())
        py("prior")
        py("zeros")
        py("molecular")
        py("affinity")
        py("affinity_check")
        py("binding_mixed")
        py("mixed_check")
        py("safety")
        py("regional")
        py("more_bbj")
        py("panuk")
        py("ldref")
        py("eqtl", *"51-919 51-933 51-934 51-935 53-1000 19-373 29-549 54-1003".split())
        for k in [
            "genetics",
            "traits",
            "uktraits",
            "multisignal",
            "linkage_check",
            "carrier_pv",
        ]:
            py(k)
        py("rv_bulk")
        py("rv_hemo")
        py("rv_pah")
        py("sn_extract", *([] if args.keep_nuclei else ["--prune"]))
        if (
            not Path("cache/geo/spatial_compact.csv.gz").exists()
            or not Path("results/spatial_genes.txt").exists()
        ):
            expr(
                "spatial_download",
                "from geo import geo;geo(345643,'RV_Xenium_ambient_corrected_568651cells.rds')",
            )
            steps.append(("spatial_R", ["Rscript", "src/spatial.R"]))
        py("sn_analysis")
        for k in [
            "lesions",
            "lesion_stress",
            "perturb",
            "bmp_early",
            "mixtures",
            "mixture_holdout",
            "phospho",
            "clinical",
            "protein",
            "multiome",
        ]:
            py(k)
        expr("lineage", "from multiome import lineage;lineage()")
        for k in ["axis_stress", "chamber", "lung", "lung_ext"]:
            py(k)
        expr("sc335228", "from lung_ext import pseudobulk;pseudobulk(335228)")
        for k in [
            "glycolysis",
            "pseudouridine",
            "psi_stress",
            "rna_sensitivity",
            "valve",
            "valve_stress",
            "artery_platelet",
            "suhx",
            "missing_panel",
            "outcomes",
            "aspire_robust",
            "imaging",
            "population",
            "gtex",
            "wave",
            "wave_energy",
            "rvphysics",
            "groups",
            "bounds",
        ]:
            py(k)
        for k in [
            "release","visibility","turnover","domain_followup","frailty","family_counts",
            "qtlcheck","pahgen","qtl_original","qtl_reanalysis","genome_scan",
            "coloc_bounds","pah_multi","mr_replay","rare_counts","count_shape","count_sim",
            "count_moments","vessel_proxy","lesion_subset","flow","flow_extra","metabolites",
            "metabolite_checks","rna_bridge","rna_family","cycle","scg","cycle_exact","cycle_minimum",
            "cdg","decay","parallel_rc","flow_finite","flow_tests","pvsummary","loadplot",
            "loadorder","wall","coupling_order","reserve_proof","thresholds",
        ]:
            py(k)
        steps.append(("threshold_check", ["Rscript","--vanilla","src/threshold_check.R"]))
        for k in ["gas_sharp","oxygen","cteph","cathepsin","ctartery","ctmix","pvod"]:
            py(k)
        steps.append(("pvod_check", ["Rscript","--vanilla","src/pvod_check.R"]))
        for k in ["screen","platelet_block","coding","coding_check","ratio_audit","ratio_intervals",
                  "notch","mi_annotation","mirna_orient","count_law","bleed_exposure",
                  "safety_refit","safety_joint","safety_sources","rank_margins","platelet_curve",
                  "withdrawal","periodic","study_status",
                  "trial_prediction","walk_certificate","walk_round","walk_null",
                  "trial_review","trial_subset","trial_information","trial_contrast",
                  "trial_tipping","trial_radius","trial_pair","trial_catalog","trial_screen",
                  "trial_predict","trial_mass"]:
            py(k)
        steps.append(("trial_check",["Rscript","--vanilla","src/trial_check.R"]))
        for k in ["suhx_exact","suhx_threshold","rat_raw","animal_names","met_trial","met_retention"]:
            py(k)
        steps.append(("met_check",["Rscript","--vanilla","src/met_check.R"]))


        py("pet")
        for step in ["site_sum","site_gaussian","site_decision","site_minimax","site_interval","site_area","site_transfer","site_offset","site_cone","site_drift"]:
            py(step)


        for step in ["width","ratio_filter","filter_check"]:
            py(step)
        for step in ["pvd_fields","pvd_overlap","pvd_time","pvd_check","cluster","walk_missing","walk_decision","chain"]:
            py(step)
        steps.append(("cluster_check",["Rscript","--vanilla","src/cluster_check.R"]))
        for step in ["assignment_exact","gradient","grad_check"]:
            py(step)
        py("gtex_wide")
        py("donor_links")
        py("blood_matrix")
        py("blood_balance")
        py("notch_survival")
        py("notch_hazard")
        py("notch_marks")
        steps.append(("notch_check",["Rscript","--vanilla","src/notch_check.R"]))
        py("rat_expression")
        py("rat_names")
        py("rat_translation")
        py("rat_scale")
        py("rat_bars")
        py("rat_scans")
        py("rat_overlap")
        for k in "artery artery_rank artery_effect artery_gram artery_window artery_proof artery_check artery_matrix".split():
            py(k)
        steps.append(("artery_r",["Rscript","--vanilla","src/artery_check.R"]))
        py("sources")
    if args.mode in ("all", "report"):
        for k in ["plots","manuscript","typeset"]:
            py(k)
    if args.mode in ("all", "report", "check"):
        py("verify")
    if args.from_step:
        keys = [s[0] for s in steps]
        if args.from_step not in keys:
            parser.error("stage absent, choose from " + ", ".join(keys))
        steps = steps[keys.index(args.from_step) :]
    for i, (tag, cmd) in enumerate(steps, 1):
        p = Path("tmp/runlogs", tag + ".log")
        start = time.monotonic()
        print(f"[{i}/{len(steps)}] {tag}", flush=True, end=" ")
        with p.open("w") as f:
            status = subprocess.run(cmd, stdout=f, stderr=subprocess.STDOUT, env=env)
        if status.returncode:
            print("FAILED", p)
            print(p.read_text(errors="replace")[-1700:])
            raise SystemExit(status.returncode)
        print(f"OK {time.monotonic() - start:.1f} s", flush=True)
        if tag == "verify":
            print(p.read_text()[-880:])


if __name__ == "__main__":
    main()
