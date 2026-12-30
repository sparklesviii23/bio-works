"""Preserve a previous log until a successful check and an intact replacement."""
import subprocess,sys
from .config import publish,OUT

def run(name,*args):
    if name not in ('lean','evidence','tests'):raise ValueError(name)
    p=subprocess.run([sys.executable,'-B','-u',*args],stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
    sys.stdout.buffer.write(p.stdout)
    sys.stdout.flush()
    if p.returncode:raise SystemExit(p.returncode)
    header='\n[ '+' '.join(args)+' ]\n'
    publish(OUT/(name+'.txt'),header.encode()+p.stdout)
if __name__=='__main__':run(*sys.argv[1:])
