"""Generate and independently rebuild every project source, reusing only pinned dependencies."""
import hashlib, json, os, re, shutil, subprocess, tempfile
from pathlib import Path
R=Path(__file__).resolve().parents[1]
F=R/'formal_verification'
def signature(path,line):
    # Local let bindings can contain := before the end of the theorem type.
    out=[]
    for s in path.read_text().splitlines()[line-1:]:
        if ':=' in s and not s.lstrip().startswith('let '):
            out.append(s.split(':=',1)[0])
            return '\n'.join(out).strip()
        out.append(s)
    raise ValueError(f'No declaration body in {path}:{line}')
def inventory():
    rows=[]; modules=[]
    for p in sorted((F/'CardiacResearch').glob('*.lean')):
        modules.append('CardiacResearch.'+p.stem)
        src=p.read_text()
        assert not re.search(r'\b(sorry|sorryAx|admit|native_decide|axiom|unsafe|implemented_by)\b',re.sub(r'/-.*?-/|--[^\n]*','',src,flags=re.S)),p.name
        ns=[]
        for i,line in enumerate(src.splitlines(),1):
            if line.startswith('namespace '):ns.append(line.split()[1])
            if line.startswith('end ') and ns and line.split()[1]==ns[-1]:ns.pop()
            m=re.match(r'(?:theorem|lemma)\s+(\S+)',line)
            if m:
                name='.'.join(ns+[m[1]])
                rows.append(dict(name=name,file='CardiacResearch/'+p.name,line=i,statement=signature(p,i)))
    assert len(set(r['name'] for r in rows))==len(rows)
    return rows,modules
def build():
    rows,modules=inventory()
    (F/'CardiacResearch.lean').write_text(''.join(f'import {m}\n' for m in modules)+'\n-- Generated from every project theorem and lemma by scripts/verify_lean.py.\n'+''.join('#print axioms '+r['name']+'\n' for r in rows))
    log=F/'audits/clean_build.log'
    with tempfile.TemporaryDirectory() as tmp,log.open('w') as stream:
        d=Path(tmp)
        for f in ['lean-toolchain','lakefile.lean','lake-manifest.json','CardiacResearch.lean']:shutil.copy(F/f,d/f)
        shutil.copytree(F/'CardiacResearch',d/'CardiacResearch',ignore=shutil.ignore_patterns('*.olean*','*.ilean*'))
        def call(args,wd=d):
            print('$',' '.join(args),file=stream,flush=True)
            cp=subprocess.run(args,cwd=wd,stdout=stream,stderr=subprocess.STDOUT,env={**os.environ,'LEAN_NUM_THREADS':'4'})
            print('exit',cp.returncode,file=stream,flush=True)
            cp.check_returncode()
        if not (F/'.lake/packages/mathlib').exists():call(['lake','exe','cache','get'],F)
        (d/'.lake').mkdir()
        (d/'.lake/packages').symlink_to((F/'.lake/packages').resolve(),target_is_directory=True)
        for path in sorted(d.rglob('*')):
            if path.is_file():print(hashlib.sha256(path.read_bytes()).hexdigest(),path.relative_to(d),file=stream)
        print('No source Git checkout. Fresh project build. Dependency cache reused.',file=stream)
        for pkg in json.loads((d/'lake-manifest.json').read_text())['packages']:
            if 'rev' in pkg:
                p=d/'.lake/packages'/pkg['name']
                found=subprocess.check_output(['git','rev-parse','HEAD'],cwd=p,text=True).strip()
                print(pkg['name'],found,pkg['rev'],file=stream)
                assert found==pkg['rev'],pkg['name']
        call(['lean','--version']);call(['lake','--version']);call(['lake','build','CardiacResearch'])
        shutil.copy(F/'audits/Dependencies.lean',d/'Dependencies.lean')
        call(['lake','env','lean','Dependencies.lean'])
    report=log.read_text()
    edges={l.split()[1]:sorted(l.split()[2:]) for l in report.splitlines() if l.startswith('EDGE ')}
    assert 'warning:' not in report and 'error:' not in report
    for row in rows:
        hit=re.search("'"+re.escape(row['name'])+"' (?:depends on axioms: \\[([^\\]]*)\\]|does not depend on any axioms)",report)
        assert hit,row['name']
        row['direct_project_references']=edges[row['name']]
        row['axioms']=sorted(set((hit.group(1) or '').replace(',',' ').split()))
        assert set(row['axioms'])<={'propext','Classical.choice','Quot.sound'}
    (F/'audits/axioms.json').write_text(json.dumps(rows,ensure_ascii=False,indent=2))
    print(len(modules),'modules',len(rows),'proved declarations',sum('warning:' in x for x in report.splitlines()),'warnings')
if __name__=='__main__':build()
