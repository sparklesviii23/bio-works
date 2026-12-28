"""Local backup of source, reports and anonymous aggregates. Never include raw records."""
import hashlib,zipfile
from pathlib import Path
R=Path(__file__).resolve().parents[1]
def paths():
    for root in ['documentation','environment','epidemiology','execution_logs','figures','formal_verification','independent_reviews','literature','manuscripts','mathematics','presentation','research_logs','results','scripts','simulations','statistical_analysis','tests','validation','data/metadata']:
        for p in (R/root).rglob('*'):
            if any(k.startswith('.') or k in {'__pycache__','raw','work'} for k in p.relative_to(R).parts):continue
            if p.is_file() and not p.is_symlink() and p.suffix not in {'.pyc','.olean','.ilean'}:yield p
    for extra in ['README.md','reproduce_all.sh','.gitignore','archive/v1/v1.tar.gz','archive/v1/SHA256SUMS','data/zenodo/metadata.json','data/zenodo/versions.json','data/zenodo/3465811.json','data/zenodo/4383364.json','data/zenodo/huca_dictionary.csv']:
        yield R/extra
if __name__=='__main__':
    files=sorted(set(paths())-{R/'SHA256SUMS-v2'})
    entries={p:p.relative_to(R).as_posix() for p in files}
    assert all('/raw/' not in k and not k.endswith(('.dat','.hea','.xlsx','.zip','.xml')) for k in entries.values())
    manifest=R/'SHA256SUMS-v2'
    manifest.write_text(''.join(f'{hashlib.sha256(p.read_bytes()).hexdigest()}  {k}\n' for p,k in entries.items()))
    out=R/'archive/cardiac-research-v2-local.zip'
    with zipfile.ZipFile(out,'w',zipfile.ZIP_DEFLATED) as z:
        for p,k in entries.items():z.write(p,k)
        z.write(manifest,manifest.name)
    with zipfile.ZipFile(out) as z:assert z.testzip() is None
    print(len(entries),'files plus manifest, archive SHA256',hashlib.sha256(out.read_bytes()).hexdigest())
