"""Compile small local kernels or lift the same scalar expressions into JavaScript."""
from .schema import ROOT,definitions
import ctypes as ct
from functools import lru_cache
from contextlib import contextmanager
from contextvars import ContextVar
import os,platform,re,subprocess,tempfile
import numpy as np
V=ct.POINTER(ct.c_double)
def ptr(a):
    assert isinstance(a,np.ndarray) and a.dtype==np.float64 and a.flags.c_contiguous
    return a.ctypes.data_as(V)

def files():
    return [ROOT/'src'/n for n in ('common.inc','fast.inc','slow.inc','step.inc') if (ROOT/'src'/n).is_file()]

def kernels():
    return '\n'.join(p.read_text() for p in files())

def source():
    head='#include <math.h>\n'
    decl='\n'.join(f'#define {k} ({v})' for k,v in definitions().items())
    extra=ROOT/'src/threshold.inc'
    return head+decl+'\n'+kernels()+'\n'+(extra.read_text() if extra.exists() else '')

_ACTIVE=ContextVar("sensitivity_library",default=None)

@contextmanager
def alternative(lib):
    """Scoped constitutive-law test. Reset even on a failed assertion."""
    token=_ACTIVE.set(lib)
    try:yield
    finally:_ACTIVE.reset(token)

@lru_cache(maxsize=1)
def _production():
    return compile_code(source())

def library():
    return _ACTIVE.get() or _production()

def compile_code(contents):
    work=ROOT/'.work'
    work.mkdir(exist_ok=True)
    libflag='-dynamiclib' if platform.system()=='Darwin' else '-shared'
    with tempfile.TemporaryDirectory(dir=work) as name:
        target=str(os.path.join(name,'slice.so'))
        cmd=[os.environ.get('CC','cc'),'-std=c11','-O3','-Wall','-Wextra','-Werror',
             '-fPIC',libflag,'-ffp-contract=off','-x','c','-','-o',target,'-lm']
        env={**os.environ,'TMPDIR':name,'CLANG_MODULE_CACHE_PATH':name}
        job=subprocess.run(cmd,input=contents,text=True,cwd=name,env=env,capture_output=True)
        if job.returncode:raise RuntimeError(job.stderr)
        lib=ct.CDLL(target)
    lib.fast_rhs.restype=None
    lib.fast_rhs.argtypes=[V,V,V]
    lib.advance_slice.restype=None
    lib.advance_slice.argtypes=[V,V,V,V,V,ct.c_int,ct.c_double,ct.c_int]
    lib.bath_block.restype=None
    lib.bath_block.argtypes=[V,V,V,V,V,ct.c_int,ct.c_double,V]+[ct.c_double]*5+[ct.c_int]
    lib.sequence_limit.restype=None
    lib.sequence_limit.argtypes=[V]*8+[ct.c_double]+[ct.c_int]*3
    return lib

def javascript():
    """Only scalars, indexed arrays, loops, comparisons and explicit returns.
    The browser verifier checks the generated model against the native build.
    """
    decl='const {exp,expm1,log,pow,sqrt,tanh,floor,abs: fabs,min: fmin,max: fmax}=Math;\n'
    decl+='const '+','.join(f'{k}={v}' for k,v in definitions().items())+';\n'
    def sig(m):
        args=[q.replace('*','').split()[-1] for q in m[2].split(',') if q.strip()]
        return 'function '+m[1]+'('+','.join(args)+'){'
    x=re.sub(r'^(?:double|void|int) (\w+)\(([^)]*)\)\s*\{',sig,kernels(),flags=re.M)
    x=re.sub(r'double (\w+)\[(\w+)\](?:\s*=\s*\{0\})?;',r'let \1=new Float64Array(\2);',x)
    x=re.sub(r'\b(?:int|double)\b','let',x)
    return decl+x

