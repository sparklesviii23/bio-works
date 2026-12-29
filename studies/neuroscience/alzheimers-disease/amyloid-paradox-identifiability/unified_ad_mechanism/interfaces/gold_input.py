"""Public preclinical lecanemab immunogold annotations. Freeze a specific source commit."""

from pathlib import Path
import urllib.parse, csv, subprocess, hashlib
from concurrent.futures import ThreadPoolExecutor

BASE = "https://raw.githubusercontent.com/sim-som/filament_particle_co_localization/f224c8056876076a491d5ec5ffc948e77e34c710/coordinate_data/"
PAIRS = {
    "APP23": "APP23_C7/{}_APP23",
    "ARTE10": "ARTE10_2H/{}_all_files_merged_ARTE10-fixed",
    "Swe": "Swe_8H/{}_all_files_merged_Swe-fixed",
    "ArcSwe": "ArcSwe_Lecanemab/{} ArcSwe",
    "SwDI": "SweDI_Lecanemab/{}_SwDI",
    "APPPS1": "APPPS1_Lecanemab/{} APPPS1",
}
OUT = Path(__file__).resolve().parent / "data"


def get(pair):
    model, kind = pair
    url = BASE + urllib.parse.quote(PAIRS[model].format(kind) + ".csv")
    fname = model + "_" + kind + ".csv"
    path = OUT / fname
    if not path.exists():
        blob = subprocess.check_output(["curl", "-fsSL", "--retry", "3", url])
        path.write_bytes(blob)
    raw = path.read_bytes()
    return dict(
        model=model,
        kind=kind,
        file=fname,
        sha256=hashlib.sha256(raw).hexdigest(),
        url=url,
        evidence="[OBSERVED BIOCHEMISTRY/PRECLINICAL]",
    )


if __name__ == "__main__":
    with ThreadPoolExecutor(4) as pool:
        rows = list(pool.map(get, [(model, k) for model in PAIRS for k in ("Points", "Shapes")]))
    with (OUT / "gold_manifest.csv").open("w", newline="") as fp:
        out = csv.DictWriter(fp, rows[0].keys())
        out.writeheader()
        out.writerows(rows)
