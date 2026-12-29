"""Pack only the reproducible files. Exclude all temporary data, application caches and environments."""
from pathlib import Path
import hashlib,zipfile
ROOT=Path(__file__).resolve().parent
def bundle():
    files=[f for f in ROOT.iterdir() if f.is_file() and (f.suffix in {'.py','.template','.html','.sh','.md','.txt'})]
    for folder in ['adult','clinical','molecular','inputs','results','figures']:
        files.extend(p for p in (ROOT/folder).rglob('*') if p.is_file() and not any(s.startswith('.') or s=='__pycache__' for s in p.relative_to(ROOT).parts))
    sums=ROOT/'SHA256SUMS'
    sums.write_text(''.join(f'{hashlib.sha256(p.read_bytes()).hexdigest()}  {p.relative_to(ROOT)}\n' for p in sorted(files)))
    with zipfile.ZipFile(ROOT/'full_mechanism_lab.zip','w',zipfile.ZIP_DEFLATED,compresslevel=9) as z:
        for p in sorted(files+[sums]):z.write(p,Path('full_mechanism_lab')/p.relative_to(ROOT))
    print(len(files),'analysis files plus checksums')
if __name__=='__main__':bundle()
