"""Write an offline copy containing only the analysis, extracts, results and documentation."""
from pathlib import Path
from zipfile import ZipFile,ZIP_DEFLATED
import hashlib
root=Path(__file__).resolve().parent
def bundle():
    files=sorted(f for pat in ['*.py','*.md','*requirements.txt','data/*','results/*','figures/*']
                 for f in root.glob(pat) if f.is_file() and not f.name.startswith('.'))
    manifest=root/'SHA256SUMS'
    manifest.write_text(''.join(f'{hashlib.sha256(f.read_bytes()).hexdigest()}  {f.relative_to(root)}\n' for f in files))
    with ZipFile(root/'adult_brain.zip','w',ZIP_DEFLATED,compresslevel=9) as z:
        for f in [*files,manifest]:z.write(f,Path('adult_brain')/f.relative_to(root))
    print(len(files),'files plus manifest')
if __name__=='__main__':bundle()
