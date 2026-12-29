"""Optional provenance audit for clinical visits, CSF measurements and binding assays.

Run with --fetch to cache missing public PDFs. The default is offline. Page
numbers count PDF sheets from one. Hashes pin the reviewed document versions.
This checks transcription, not transfer from an assay to a human synapse.
"""

import argparse
import csv
import hashlib
import subprocess
import sys
import unicodedata
from pathlib import Path

import numpy as np

import clearance
import kinetics

ROOT = Path(__file__).resolve().parents[1]
CACHE = ROOT / "private"
PMC = "https://pmc-oa-opendata.s3.amazonaws.com"
FILES = {
    "fda301": (
        "https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf",
        "e74fb0d9c8a01c058b03d654cd8b9d6a4f2a5d07b8e21149a6e46d5c4609b747",
    ),
    "pmda": (
        "https://www.pmda.go.jp/files/000267068.pdf",
        "2b108f9184b122a72dea06a5eec6d2c93764f96b7c3d1ade12f4291a02c953f7",
    ),
    "horie25": (
        (
            "https://www.eisaimedicalinformation.com/-/media/Files/EisaiMedicalInformation/"
            "Neurology/Congress-Materials/CTAD-2025/Horie-et-al_Effects-of-LEC-on-PF_CTAD25-final.pdf"
            "?hash=304348d8-7554-4f86-97fb-c184adfe48ae"
        ),
        "7739fec272516d4ef932de715d71cb7f1117e0fd028b799abdee5234253cce7b",
    ),
    "PMC4822297.1": (
        f"{PMC}/PMC4822297.1/PMC4822297.1.pdf",
        "4cddcf4d6d97f71aaa7734996847d4d68309ca34e2c049bdba7311441f123a4c",
    ),
    "PMC11646937.1": (
        f"{PMC}/PMC11646937.1/PMC11646937.1.pdf",
        "481b5c10d4313d112e4e4f86e497983111555d52fe011d0c0a964c3e1d950821",
    ),
    "PMC11084061.1": (
        f"{PMC}/PMC11084061.1/PMC11084061.1.pdf",
        "9fb219164a5d54734eff075e06f17c82e4f355d5d13a2df903c13b94e47eb3ef",
    ),
    "PMC10119362.1": (
        f"{PMC}/PMC10119362.1/PMC10119362.1.pdf",
        "c65a81701486d21a35900e770c046ab63453c779c3cb4e3f66e6456b606d7ef5",
    ),
    "PMC12010060.1": (
        f"{PMC}/PMC12010060.1/PMC12010060.1.pdf",
        "8f9c819de94dd15260d05bb03e8f96b05a110d47a0bf62dc4b35f053a069e42d",
    ),
    "PMC12255133.1": (
        f"{PMC}/PMC12255133.1/PMC12255133.1.pdf",
        "825b782f95ccf801e1a2ba97001535276008944b69df48d476358cab8b6f2d58",
    ),
}


def check_files(fetch):
    for name, (url, digest) in FILES.items():
        path = CACHE / f"{name}.pdf"
        if path.exists():
            data = path.read_bytes()
        elif fetch:
            data = subprocess.check_output(
                ["curl", "-fsSL", "--retry", "2", "--max-time", "120", url]
            )
        else:
            raise SystemExit(
                f"Missing {path.name}. Run verify_sources.py --fetch first."
            )
        if hashlib.sha256(data).hexdigest() != digest:
            raise ValueError(f"{path.name} differs from the reviewed PDF. Check {url}")
        if not path.exists():
            CACHE.mkdir(mode=0o700, exist_ok=True)
            path.write_bytes(data)


def compact(text):
    # Poppler can separate exponents and ligatures, and retain soft hyphens.
    text = unicodedata.normalize("NFKC", text)
    return "".join(text.translate(str.maketrans("−–", "--", "\xad")).split())


def match(name, page, *fragments):
    """Match ordered, page-specific anchor phrases, including units and groups."""
    path = CACHE / f"{name}.pdf"
    text = subprocess.check_output(
        ["pdftotext", "-raw", "-f", str(page), "-l", str(page), path, "-"],
        encoding="utf-8",
    )
    remaining = compact(text)
    for fragment in fragments:
        _, found, remaining = remaining.partition(compact(fragment))
        if not found:
            raise ValueError(f"Check {name} PDF page {page}, expected {fragment!r}")


def check_clinical():
    # The existing checker imports the local models module. Run it in its own
    # interpreter so the two projects' module search paths remain independent.
    folder = ROOT / "mechanisms"
    with (folder / "visits.csv").open() as stream:
        visits = [(int(r["month"]), int(r["week"])) for r in csv.DictReader(stream)]
    if visits != [(3, 13), (6, 27), (9, 39), (12, 53), (15, 65), (18, 79)]:
        raise ValueError("Check clinical visit schedule and order")
    subprocess.run(
        [
            sys.executable,
            "-B",
            "-c",
            "from source_check import check_table; check_table()",
        ],
        cwd=folder,
        check=True,
    )
    with (ROOT / "dual" / "soluble.csv").open() as stream:
        rows = list(csv.DictReader(stream))
    if [r["month"] for r in rows] != ["12", "18"]:
        raise ValueError("Check CSF visit schedule")
    match(
        "horie25",
        8,
        "CSF total Aβ-PF levels (free and bound)",
        *(
            f"lecanemab: {r['treated_percent']}%, placebo: {r['placebo_percent']}%, "
            f"p={r['p_value']}" + middle + f" at {r['month']} month"
            for r, middle in zip(rows, ["", ", numerically higher in lecanemab"])
        ),
    )
    trends = kinetics.trends(np.array([53, 79]) * 7)
    for name, arm in (("u", "placebo_percent"), ("replay", "treated_percent")):
        np.testing.assert_allclose(
            (trends[name] - 1) * 100, [float(r[arm]) for r in rows]
        )
    print("CTAD slide 8 matches both arms' total CSF PF changes and p-values.")


def check_pmda():
    match(
        "pmda",
        13,
        "mean KD or KD1",
        "small Aβ (1-42) PF",
        "large Aβ (1-42) PF",
        "2290, 0.97, 0.16, 1.33, and 1.79 nmol/L",
        "mean KD1",
        "crosslinked Aβ (1-42) oligomers",
        "dimer to trimer",
        "hexamer to octamer",
        "octamer to dodecamer",
        "1.92, 3.02, 270, 67.3, and 29.1 nmol/L",
    )
    match(
        "pmda", 14, "ka1", "6.6 × 10⁵", "(lecanemab)", "kd1", "0.0013 s⁻¹ (lecanemab)"
    )
    match(
        "pmda",
        15,
        "fetal rat hippocampal neurons",
        "dendritic spines",
        "(IC50) in binding was 8.2 nmol/L [95% CI: 2.3, 30]",
    )
    match(
        "pmda",
        16,
        "lecanemab (2 and 20 nmol/L)",
        "1000 nmol/L",
        "mouse hippocampal slices",
        "+62.8%",
        "+18.3%",
        "+36.8% and +47.4%",
    )
    match(
        "pmda",
        34,
        "10 mg/kg",
        "biweekly",
        "CSF lecanemab concentrations",
        "24 hours and 14 days",
        "seventh dose",
        "263 ± 106 and 116 ± 109 ng/mL",
        "0.133% and 0.290%",
        "Table 16.",
        "6 84 307 ± 70.2 1.88 5720 ± 1230",
        "37700 ± 9110 127 ± 29.9",
        "Study 104",
        "274 ng/mL",
        "0.803%",
    )
    np.testing.assert_allclose(
        [kinetics.TARGETS[key].kd for key in ("low", "mid", "high")],
        [270, 67.3, 29.1],
    )
    # Logovinsky groups late samples over days 10–14. PMDA labels this day 14.
    match(
        "PMC4822297.1",
        7,
        "Table 5 CSF",
        "24 h after final dose",
        "10-14 days after final dose",
        "CSF (ng/mL) Serum (μg/mL)",
        "SAD6 (15) 96.3 (45.1) 265 (63.1)",
        "MAD3 (3) 25.0 (13.3) 44.1 (4.55)",
        "MAD4 (10) 263 (106) 211 (46.0) 0.13 % (0.03 %) 116 (109) 37.5 (21.8) 0.29 % (0.14 %)",
    )
    # This tests calibration to the measurements, not out-of-sample validation.
    np.testing.assert_allclose(
        kinetics.phase1(*kinetics.calibration())[:2, 1], [263, 116]
    )
    print(
        "PMDA binding, rat spine inhibition, mouse LTP and Logovinsky serum/CSF anchors verified."
    )


def check_assays():
    match(
        "PMC10119362.1",
        10,
        "Table 6",
        "Small Aβ protofibril",
        "Lecanemab 5.3±1.1×10⁵ 4.5±1.7×10⁻⁴ 0.97±0.66",
        "Large Aβ protofibril",
        "Lecanemab 7.6±2.1×10⁵ 1.1±0.36×10⁻⁴ 0.16±0.07",
        "Aβ fibril",
        "Lecanemab 1.5±0.47×10⁵ 2.5±0.91×10⁻⁴ 1.8±0.93",
    )
    # Yang's table is an embedded image. The results restate the rates.
    match(
        "PMC12255133.1",
        6,
        "Aβ40(S26C)2 dimers",
        "KD 1.4±0.02 nM for lecanemab",
        "lecanemab (ka=2.28±4.66×10⁶ M⁻¹ s⁻¹)",
        "kd=3.25±0.0201×10⁻³ s⁻¹ for lecanemab",
    )
    match(
        "PMC12010060.1",
        6,
        "MCI+ AD+",
        "CSF lecanemab-associated Aβ-PF, pg/ml",
        "n = 34 0.110 (0.056) n = 64 0.105 (0.058)",
    )
    for key, on, off in (
        ("small", 5.3e5, 4.5e-4),
        ("large", 7.6e5, 1.1e-4),
        ("dimer", 2.28e6, 3.25e-3),
    ):
        assay = kinetics.TARGETS[key]
        np.testing.assert_allclose([assay.on, assay.off], [on, off])
        if key in ("small", "large"):
            np.testing.assert_allclose(assay.pg_ml, 0.110)
    np.testing.assert_allclose(clearance.FIBRIL_KD_NM, 1.8)
    print(
        "Söderberg and Yang SPR values and Noguchi-Shinohara CSF PF concentrations verified."
    )


def check_pk_and_clearance():
    match(
        "PMC11646937.1",
        6,
        "TABLE 1",
        "CL (L/h) 0.0154",
        "V1 (L) 3.24",
        "V2 (L) 2.00",
        "Q (L/h) 0.00718",
        "BW 72",
        "ALB 43",
    )
    np.testing.assert_allclose(
        [kinetics.CL, kinetics.V1, kinetics.V2, kinetics.Q],
        [0.0154, 3.24, 2.00, 0.00718],
    )
    # Month 3 is a chart estimate and is outside this text audit.
    match(
        "pmda",
        73,
        "Table 52.",
        "Month 6",
        "-36.214 [",
        "Month 12",
        "-52.014 [",
        "Month 18",
        "-59.118 [",
    )
    np.testing.assert_allclose(clearance.PET_CL[1:], [36.214, 52.014, 59.118])
    match("PMC11084061.1", 5, "ARIA-E 15/897 (1.7) 113/898 (12.6) 219/1612 (13.6)")
    match(
        "PMC11084061.1",
        6,
        "Core+OLE",
        "3 months (71%) or 6 months (92%",
        "60 of 111",
        "90 days",
        "90 of 111",
        "120 days",
    )
    print(
        "Majid PK parameters, PMDA PET months 6–18, and Honig ARIA-E anchors verified."
    )


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--fetch", action="store_true", help="Download missing PDFs only"
    )
    check_files(parser.parse_args().fetch)
    check_clinical()
    check_pmda()
    check_assays()
    check_pk_and_clearance()
