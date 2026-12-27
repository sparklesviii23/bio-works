#!/usr/bin/env python3
"""
00_download_public_data.py
Reproducibly downloads all public primary inputs for the KRAS Resistance Escape Map:
  1. All 18 RCSB PDB mmCIF crystal structures (.cif.gz)
  2. Exact human KRAS4B coding sequence (RefSeq NM_004985.5) via NCBI E-utilities
  3. Prints verified retrieval instructions for Weng et al. (Nature 2024, MOESM6)
     and gnomAD v4.1 GraphQL exports (already cached in data/ when cloned from archive).

Usage:
    python3 code/00_download_public_data.py
"""
import ssl
import urllib.request
from pathlib import Path

BASE = Path(__file__).resolve().parent.parent
MMCIF_DIR = BASE / "data" / "pdb" / "mmcif"
MMCIF_DIR.mkdir(parents=True, exist_ok=True)

PDB_IDS = [
    "4obe", "6epl", "6oim", "6ut0", "6vjj", "6xi7",
    "7rpz", "7t47", "8g9p", "8tbf", "8tbl",
    "9ax6", "9bfx", "9bg6", "9bgb", "9bgc", "9dmm", "9pzy",
]

def make_ssl_context():
    try:
        import certifi
        return ssl.create_default_context(cafile=certifi.where())
    except ImportError:
        return ssl.create_default_context()

def download_file(url: str, dest: Path, ctx):
    if dest.exists() and dest.stat().st_size > 0:
        print(f"  [SKIP] {dest.relative_to(BASE)} (already exists)")
        return
    print(f"  [GET ] {url} -> {dest.relative_to(BASE)}")
    req = urllib.request.Request(url, headers={"User-Agent": "kras-resistance-escape-map/1.0"})
    with urllib.request.urlopen(req, context=ctx, timeout=60) as resp:
        dest.write_bytes(resp.read())

def main():
    ctx = make_ssl_context()
    print("=== 1. Downloading 18 RCSB PDB mmCIF structures ===")
    for pid in PDB_IDS:
        url = f"https://files.rcsb.org/download/{pid.upper()}.cif.gz"
        dest = MMCIF_DIR / f"pdb_0000{pid}.cif.gz"
        download_file(url, dest, ctx)

    print("\n=== 2. Downloading KRAS4B RefSeq CDS (NM_004985.5) ===")
    cds_dest = BASE / "data" / "kras_NM_004985_cds.fasta"
    cds_url = (
        "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi"
        "?db=nuccore&id=NM_004985.5&rettype=fasta_cds_na&retmode=text"
    )
    download_file(cds_url, cds_dest, ctx)

    print("\n=== 3. Auxiliary Public Datasets ===")
    dms_path = BASE / "data" / "dms" / "41586_2023_6954_MOESM6_ESM.xlsx"
    gnomad_path = BASE / "data" / "gnomad" / "kras_missense.json"
    print(f"  Weng et al. Nature 2024 MOESM6 : {'PRESENT' if dms_path.exists() else 'MISSING (download from PMC10866706 / Nature 626:643)'}")
    print(f"  gnomAD v4.1 KRAS missense JSON : {'PRESENT' if gnomad_path.exists() else 'MISSING (query https://gnomad.broadinstitute.org/api for ENSG00000133703)'}")
    print("\nDone.")

if __name__ == "__main__":
    main()
