"""Reproduce the public input cache without replacing existing files or frozen hashes."""
import argparse
import csv
import hashlib
import json
from pathlib import Path
import subprocess
import tempfile
from urllib.parse import urlparse

ROOT = Path(__file__).resolve().parent
WORK = ROOT / 'work'
POST = {'sv.json': {'molecularProfileIds': [
    'aml_ohsu_2022_structural_variants', 'laml_tcga_pan_can_atlas_2018_structural_variants']}}
ARCHIVE = {
    'uk_calls.csv': 'Medical-Studies/Leukemia/01-Confirmation/Files/leukemia/data/'
                    'UKCTOCS_non-germline_variants_calls_SNVs_indels_mCAs_rounded_ages.csv',
    **{f'epic-{i}.xlsx': 'Medical-Studies/Leukemia/02-Variant-transfer/Files/extensions/'
       f'leukemia/epic-{i}.xlsx' for i in [1, 2]},
}


def manifest(path):
    with (ROOT / path).open(newline='', encoding='utf-8') as stream:
        rows = list(csv.DictReader(stream))
    data = {r['file']: r for r in rows}
    if not rows or len(data) != len(rows):
        raise ValueError(f'Empty or duplicate entries in {path}')
    for name, row in data.items():
        if Path(name).name != name or name in ('', '..') or not row['source'].startswith('https://'):
            raise ValueError(f'Invalid source in {path} for {name}')
    return data


def verify(path, row):
    digest = hashlib.sha256()
    with path.open('rb') as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b''):
            digest.update(chunk)
    if path.stat().st_size != int(row['bytes']) or digest.hexdigest() != row['sha256']:
        raise ValueError(f"expected {row['sha256']}, observed {digest.hexdigest()}")


def obtain(row, offline):
    name = row['file']
    path = WORK / name
    if path.exists() or offline:
        verify(path, row)
        return
    with tempfile.TemporaryDirectory(dir=WORK) as tmp:
        candidate = Path(tmp) / 'response'
        cmd = ['curl', '-fsSL', '--retry', '2', '--connect-timeout', '20', '--max-time', '180',
               '--proto', '=https', '-o', str(candidate)]
        if name in POST:
            cmd.extend(['-H', 'Content-Type: application/json', '--data', json.dumps(POST[name])])
        subprocess.run([*cmd, row['source']], check=True)
        verify(candidate, row)
        path.hardlink_to(candidate)  # Atomic installation fails if another writer arrived first.


def accession(row):
    name, url = row['file'], row['source']
    path = urlparse(url).path
    if name in POST:
        return 'aml_ohsu_2022 + laml_tcga_pan_can_atlas_2018'
    if 'cbioportal.org' in url:
        return path.split('/')[3].removesuffix('_mutations').removesuffix('_sequenced')
    if 'figshare.com' in url:
        return 'Fabre · Figshare ' + path.split('/')[-1]
    if 'pmc-oa' in url:
        return path.split('/')[1]
    if 'europepmc' in url:
        return path.split('/')[-2]
    if 'seer.cancer.gov' in url:
        return 'SEER CSR ' + path.split('/')[3] + ' · table 13.13'
    if 'preAML_evolutionary_dynamics' in url:
        return 'UKCTOCS · 5a53fe78'
    if 'emily-mitchell' in url:
        return 'Mitchell · 23d221e8'
    return {'lbc.tsv.gz': 'GSE178936', 'bick.txt': 'BioVU · bicklab/mtp',
            'life.xlsx': 'NCHS NVSR 74(2) · Table 1', 'allofus.pdf': 'CDC stacks 231491'}[name]


def document(current, prior):
    lines = [
        '# Public data sources', '',
        'The current analysis uses the cache under `work/`. Keep participant-level files local. '
        'Each digest covers the bytes on disk, including gzip or workbook packaging where applicable.', '',
        'Run `python download.py` to fetch missing current files with curl and verify all current files. '
        'Use `--verify-only` for an offline check or add `--include-prior` for the earlier inputs. '
        'Run `python download.py --docs` to regenerate this page offline from the manifests.', '',
        'Existing files are never replaced. A checksum mismatch stops installation of that file and '
        'returns a failing exit status. Live APIs can change record order or content. Review differences '
        'against the archived response before using a newer release.', '',
        '## Request details', '',
        'All requests use GET except `sv.json`, which uses POST with `Content-Type: application/json` '
        'and the following body.', '', '```json', json.dumps(POST['sv.json']), '```', '',
        'The TCGA mutation and clinical releases use `laml_tcga`. Structural variants use '
        '`laml_tcga_pan_can_atlas_2018` and link by patient ID. MSK 2020 `XRT_TX` records radiation '
        'and `RADIOTHERAPY_TX` records radioisotopes. The MSK 2023 supplement and portal roster have '
        'different denominators and cannot be linked by workbook row number.', '',
        '## Archive copies', '',
        'Three inputs came from existing archive copies. Their public retrieval URLs appear below. '
        'Their checksums describe the cached files. The remote copies were not downloaded again.', '',
        *[f'- `{k}` came from `{v}`' for k, v in ARCHIVE.items()], '',
    ]
    for title, entries, note in [
        ('Current public inputs', current, 'URLs in `sources.json` and local digests frozen in `raw_manifest.csv`.'),
        ('Earlier analysis inputs', prior, 'Values transcribed from `data/sources.csv` for `prepare.py`. '
         'Rows can overlap the current inventory. Earlier digests were inherited from that extraction. '
         'Save the original manifest before running `prepare.py`, which rewrites it.')]:
        lines.extend([f'## {title} ({len(entries)})', '', note, '',
                      '| Cache file | Accession or source | Bytes | SHA-256 | Request |',
                      '|---|---|---:|---|---|'])
        for name, row in entries.items():
            method = 'POST' if name in POST else 'GET'
            lines.append(f"| `{name}` | {accession(row)} | {row['bytes']} | `{row['sha256']}` | "
                         f"{method} <{row['source']}> |")
        lines.append('')
    (ROOT / 'DATA_SOURCES.md').write_text('\n'.join(lines), encoding='utf-8')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument('--verify-only', action='store_true', help='require cached files, no network')
    modes.add_argument('--docs', action='store_true', help='only regenerate DATA_SOURCES.md')
    parser.add_argument('--include-prior', action='store_true', help='include data/sources.csv inputs')
    args = parser.parse_args()
    current = manifest('raw_manifest.csv')
    if json.loads((ROOT / 'sources.json').read_text()) != {k: r['source'] for k, r in current.items()}:
        raise ValueError('sources.json differs from the frozen source manifest')
    if args.docs or args.include_prior:
        prior = manifest('data/sources.csv')
        if args.docs:
            document(current, prior)
            return
        for key in current.keys() & prior.keys():
            if current[key] != prior[key]:
                raise ValueError(f'Conflicting releases for {key}')
        current.update(prior)
    if not args.verify_only:
        WORK.mkdir(exist_ok=True)
    failures = 0
    for name, row in current.items():
        try:
            obtain(row, args.verify_only)
        except (OSError, ValueError, subprocess.CalledProcessError) as error:
            print(f'FAILED {name} — {error}')
            failures += 1
    print(f'Verified {len(current) - failures}/{len(current)} files')
    if failures:
        raise SystemExit(1)


if __name__ == '__main__':
    main()
