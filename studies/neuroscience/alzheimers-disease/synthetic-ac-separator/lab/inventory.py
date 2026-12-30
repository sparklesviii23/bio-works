"""Create an integrity list and, optionally, a portable release archive."""
from .config import *
import hashlib,sys,stat,zipfile
from pathlib import Path

MANIFEST=ROOT/'SHA256SUMS'
ARCHIVE=ROOT/'laboratory.zip'
def collect():
    return sorted(p for p in ROOT.rglob('*') if p.is_file() and p not in [MANIFEST,ARCHIVE]
                  and not any(q.startswith('.') or q=='__pycache__' for q in p.relative_to(ROOT).parts)
                  and p.suffix not in ('.pyc','.zip'))
def run(package=False):
    from .tables import report
    report()
    selected=collect()
    content={p:hashlib.sha256(p.read_bytes()).hexdigest() for p in selected}
    lines=[h+'  '+p.relative_to(ROOT).as_posix() for p,h in content.items()]
    publish(MANIFEST,('\n'.join(lines)+'\n').encode())
    # The test log, scorecard and manifest only exist after the complete
    # build has finished. Check all relative release links here as well.
    import re
    for p in selected:
        if p.suffix!='.md':continue
        for link in re.findall(r'\]\(([^)]+)\)',p.read_text()):
            if link.startswith(('https://','http://','#')):continue
            q=(p.parent/link.split('#')[0]).resolve()
            assert q.is_relative_to(ROOT) and q.exists(),(p,link)
    print('Integrity list',len(content),'files.',flush=True)
    if package:
        folder=ROOT.name+'/'
        import io
        pack=io.BytesIO()
        with zipfile.ZipFile(pack,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=6) as z:
            for a in [*selected,MANIFEST]:z.write(a,folder+a.relative_to(ROOT).as_posix())
        publish(ARCHIVE,pack.getvalue())
        with zipfile.ZipFile(ARCHIVE) as z:
            assert z.testzip() is None
            assert z.getinfo(folder+'run.sh').external_attr>>16 & stat.S_IXUSR
            for p,h in content.items():
                assert hashlib.sha256(z.read(folder+p.relative_to(ROOT).as_posix())).hexdigest()==h
        print('Archive verified',ARCHIVE.stat().st_size,'bytes.',flush=True)
if __name__=='__main__':run('--package' in sys.argv)
