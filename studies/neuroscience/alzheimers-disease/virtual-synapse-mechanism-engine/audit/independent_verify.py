"""Verify the slice package. From the project root run python -B -m audit.independent_verify.

Default mode changes no results, checks existing digests and repeats the
science audits. --science refreshes computed audit records before rendering.
--seal checks the rendered work and finalizes an offline distributable.
"""
from __future__ import annotations
from hashlib import sha256
from pathlib import Path
import argparse, json, os, re, shutil, sys, zipfile
if __package__ in ('',None):sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
if sys.flags.optimize:raise RuntimeError('Keep Python assertions enabled for verification')
from src.io import ROOT,write,read,publish,basic
from audit import lean, observations, dynamics, alternatives, evoked, activity, returns, pulses

NAME='virtual-synapse-mechanism-engine'
ZIP=ROOT/(NAME+'.zip')
MANIFEST=ROOT/'SHA256SUMS.txt'

def normalize(x):
    return json.loads(json.dumps(x,default=basic,allow_nan=False))

def check(obj,ref,src):
    if isinstance(ref,dict):
        assert obj.keys()==ref.keys(),src
        for k,r in ref.items():check(obj[k],r,src+'/'+k)
    elif isinstance(ref,list):
        assert len(obj)==len(ref),src
        for i,(r,q) in enumerate(zip(ref,obj)):check(q,r,src+'/'+str(i))
    elif isinstance(ref,float):
        assert abs(float(obj)-ref)<=1.e-10*max(1.,abs(ref)),(src,obj,ref)
    else:assert obj==ref,(src,obj,ref)

def science(save=False):
    for name,run in [('lean',lean.verify),('independent_dynamics',dynamics.verify),
                     ('independent_results',observations.verify),('independent_alternatives',alternatives.verify),
                     ('independent_evoked',evoked.verify),('independent_activity',activity.verify),
                     ('independent_returns',returns.verify),('independent_pulses',pulses.verify)]:
        print('Re-evaluating',name,flush=True)
        a=normalize(dict(run(),tier=2))
        if save:write(name,a)
        else:
            expected=read(name)
            if name=='lean' and expected['version']!=a['version']:
                print('Audited using Lean',a['version'],'originally',expected['version'])
                expected['version']=a['version']
            check(a,expected,name)
    assert read('independent_dynamics')['max_absolute_drift']<1.e-10
    assert read('physics')['max_drift']<1.e-10

def files():
    for path in sorted(ROOT.rglob('*')):
        rel=path.relative_to(ROOT)
        if rel.parts[0]=='.work' or path.name=='.DS_Store':continue
        assert not path.is_symlink(),path
        if not path.is_file() or path in (ZIP,MANIFEST):continue
        assert not set(rel.parts)&{'__pycache__','.lake','.venv','.git','.pytest_cache'}
        assert path.suffix not in {'.pyc','.mp4','.so','.o','.olean','.dylib','.csv','.npy'}
        yield rel.as_posix(),path

def sizes(final=False):
    values=dict(total=sum(p.stat().st_size for p in ROOT.rglob('*') if p.is_file()),
        allocated=sum(getattr(p.stat(),'st_blocks',0)*512 for p in ROOT.rglob('*')),
        results=sum(p.stat().st_size for p in (ROOT/'results').rglob('*') if p.is_file()),
        figures=sum(p.stat().st_size for p in (ROOT/'figures').rglob('*') if p.is_file()),
        formal=sum(p.stat().st_size for p in (ROOT/'formal').rglob('*') if p.is_file()))
    if final:
        values['html']=(ROOT/'interactive/virtual_brain_slice.html').stat().st_size
        assert 0<values['html']<400_000 and 0<values['figures']<5_000_000
    assert values['total']<25_000_000 and values['allocated']<25_000_000
    assert 0<values['results']<5_000_000 and 0<values['formal']<2_000_000
    print('Size in bytes',values)
    return values

def inventory():
    return ''.join(sha256(p.read_bytes()).hexdigest()+'  '+name+'\n' for name,p in files())

def seal():
    publish(MANIFEST,inventory())
    out=ROOT/'.work'/ZIP.name
    out.parent.mkdir(exist_ok=True)
    with zipfile.ZipFile(out,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=9) as z:
        for name,path in list(files())+[(MANIFEST.name,MANIFEST)]:
            k=zipfile.ZipInfo(NAME+'/'+name)
            k.create_system=3
            k.external_attr=(0o100755 if path.name=='run.sh' else 0o100644)<<16
            z.writestr(k,path.read_bytes(),compress_type=zipfile.ZIP_DEFLATED,compresslevel=9)
    out.replace(ZIP)

def digests():
    assert MANIFEST.read_text()==inventory(),'Hash mismatch in tree'
    if not ZIP.is_file():
        print('Checked',len(list(files())),'file hashes in extracted project')
        return
    with zipfile.ZipFile(ZIP,'r') as z:
        assert z.testzip() is None
        docs=list(files())+[(MANIFEST.name,MANIFEST)]
        assert set(z.namelist())=={NAME+'/'+k for k,p in docs}
        for k,p in docs:assert z.read(NAME+'/'+k)==p.read_bytes(),k
    print('Checked',len(docs)-1,'file hashes, archive',sha256(ZIP.read_bytes()).hexdigest())

def documents():
    from audit.publication import verify as publication
    from audit.browser import verify as browser
    details=publication()
    print('Manuscript, guide and graphics',details)
    b=browser()
    assert b['offline']
    check(normalize(dict(tier=2,**b)),read('browser'),'browser')
    print('Offline browser verification',b)

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    mode=parser.add_mutually_exclusive_group()
    mode.add_argument('--science',action='store_true',help='write the audit records before publication')
    mode.add_argument('--seal',action='store_true',help='verify everything and produce hashes and archive')
    mode.add_argument('--hashes',action='store_true',help='check existing digests and sizes only')
    options=parser.parse_args()
    if not options.hashes:
        science(options.science)
        if options.science:
            sizes()
            return
        documents()
    if options.seal:seal()
    digests()
    sizes(True)
    print('VERIFIED')

if __name__=='__main__':main()
