"""Typeset the two A4 documents with the same LaTeX settings."""
from pathlib import Path
import re,subprocess,shutil,sys
def compile_document(tex,out=None,preview=False):
    target=Path('tmp/pdfs',tex.stem)
    target.mkdir(parents=True,exist_ok=True)
    job=subprocess.run(['tectonic','--keep-intermediates','--keep-logs','--outdir',str(target),str(tex)],stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
    (target/'build.txt').write_text(job.stdout)
    if job.returncode:
        print(job.stdout[-1070:]);raise SystemExit(job.returncode)
    log=(target/(tex.stem+'.log')).read_text(errors='replace')
    errors=[s[:160] for s in log.splitlines() if any(k in s for k in ('Overfull','Missing character','undefined','multiply defined','LaTeX Error','has changed. Rerun'))]
    print(tex.name,len(errors),'issues')
    for line in errors[:15]:print(line)
    if errors and not preview:raise SystemExit(1)
    if out:
        Path('output/pdf').mkdir(exist_ok=True,parents=True)
        shutil.copyfile(target/(tex.stem+'.pdf'),Path('output/pdf',out+'.pdf'))
def preview():
    import manuscript
    manuscript.index(partial=True)
    p=Path('paper');m=(p/'main.tex').read_text()
    m=re.sub(r'\\input\{(sections/[^}]+)\}',lambda x:x[0] if (p/x[1]).exists() else '',m)
    m=re.sub(r'(?:\\studyPart\{[^}]+\}\s*)?(?:\\section\{[^}]+\}\s*)+(?=\\studyPart|\\appendix)','',m)
    (p/'preview.tex').write_text(m)
    compile_document(p/'preview.tex',preview=True)
if __name__=='__main__':
    if '--preview' in sys.argv:preview()
    else:
        compile_document(Path('paper/main.tex'),'PH-Research')
        compile_document(Path('paper/methods.tex'),'PH-Methods')

