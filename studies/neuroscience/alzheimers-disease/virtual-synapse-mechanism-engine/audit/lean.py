"""Compile every Lean source and request each theorem's actual dependencies."""
from __future__ import annotations
from hashlib import sha256
from pathlib import Path
import os, re, shutil, subprocess
from src.io import ROOT,write

def binary():
    lean=os.environ.get('LEAN') or os.environ.get('lean')
    fixed=Path.home()/'.elan/toolchains/leanprover--lean4---v4.36.0/bin/lean'
    return lean or (str(fixed) if fixed.exists() else shutil.which('lean'))

def verify():
    exe=binary()
    if not exe:raise RuntimeError('Set LEAN to an installed Lean 4 executable')
    raw=subprocess.run([exe,'--version'],text=True,capture_output=True,check=True)
    ver=re.search(r'version (4\.\d+\.\d+)',raw.stdout).group(1)
    deps={}
    files={}
    for path in sorted((ROOT/'formal').rglob('*.lean')):
        source=path.read_text()
        assert re.findall('^import (.+)$',source,re.M)==['Std']
        assert not re.search(r'\b(sorry|admit|axioms?|unsafe|native_decide|partial|implemented_by|opaque|extern|run_cmd|elab|macro)\b|^\s*#',source,re.M)
        [namespace]=re.findall(r'^namespace (\w+)$',source,re.M)
        names=[namespace+'.'+v for v in re.findall(r'^theorem (\w+)',source,re.M)]
        assert names and len(names)==len(re.findall(r'\btheorem\b',re.sub(r'/-.*?-/', '', source,flags=re.S)))
        check=''.join('\n#print axioms '+n for n in names)
        output=subprocess.run([exe,'-DwarningAsError=true','--stdin'],text=True,input=source+check+'\n',
                            capture_output=True,cwd=ROOT)
        if output.returncode or output.stderr:raise RuntimeError(output.stdout+output.stderr)
        matches=re.findall(r"'([\w.]+)' (?:depends on axioms:\s*\[([^\]]*)\]|does not depend on any axioms)",output.stdout)
        assert sorted(n for n,v in matches)==sorted(names),(path,output.stdout)
        for name,val in matches:
            dependencies=sorted(q.strip() for q in val.split(',') if q.strip())
            assert set(dependencies)<={'propext','Quot.sound','Classical.choice'},(name,dependencies)
            assert name not in deps
            deps[name]=dependencies
        files[path.name]=dict(sha256=sha256(path.read_bytes()).hexdigest(),names=names,count=len(names))
        print(path.name,len(names),'theorems verified',flush=True)
    assert files and all(v['count']>0 for v in files.values())
    return dict(tier=2,scope='Integer abstractions and conditional propositions',version=ver,
        total=len(deps),files=files,dependencies=deps,custom_axioms=0,placeholders=0)

if __name__=='__main__':
    data=verify()
    print('Lean',data['version'],data['total'])
    write('lean',data)

