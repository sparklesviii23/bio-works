"""Download one public rat run at a time. Verify object and record checksums."""
from pathlib import Path
import urllib.request,shutil,hashlib,time,os,math

source={
"SRR29979665":(2687484457,"2a72b0cc4d1e87a4d7a8b10191666847-321"),
"SRR29979664":(1754244100,"af4c967d96605409afb36ede047464d0-210"),
"SRR29979667":(1675053910,"79fe57559af4b6d77cce31627a24d892-200"),
"SRR29979666":(2460446638,"ee639433fcb604ef09d4db0f01205f95-294"),
"SRR29979668":(1575800551,"f402566adc9adf21f76e821bb8657a11-188"),
"SRR29979669":(1426741341,"f75d39d773bac5c55ce2ae47c0248767-171")}
plan='421a13ee155b0e4850884abe788e853a7f1ebbacf026b4b9b126adaf8cf56800'
tmp=Path("tmp/rat")
root=Path("cache/rat")
def setup():
    assert hashlib.sha256(Path("paper/plans/rat_reads.tex").read_bytes()).hexdigest()==plan
    tmp.mkdir(exist_ok=True,parents=True)
    root.mkdir(exist_ok=True,parents=True)

def url(code):
    assert code in source
    return f"https://sra-pub-run-odp.s3.amazonaws.com/sra/{code}/{code}"

def verify(code,path):
    size,tag=source[code]
    assert path.stat().st_size==size
    md=hashlib.md5()
    sha=hashlib.sha256()
    block=8*2**20
    with path.open('rb') as f:
        while chunk:=f.read(block):
            md.update(hashlib.md5(chunk).digest())
            sha.update(chunk)
    assert tag==md.hexdigest()+'-'+str(math.ceil(size/block))
    return sha.hexdigest()

def get(code):
    setup()
    size,tag=source[code]
    path=tmp/(code+'.sra')
    stage=path.with_suffix(".part")
    if not path.exists():
        errors=0
        while not stage.exists() or stage.stat().st_size<size:
            offset=stage.stat().st_size if stage.exists() else 0
            if shutil.disk_usage(tmp).free<size-offset+1000*2**20:
                raise RuntimeError("Insufficient space for the next run")
            last=min(size-1,offset+96*2**20-1)
            req=urllib.request.Request(url(code),headers={'Range':f'bytes={offset}-{last}','User-Agent':'PH-reanalysis/1.0'})
            try:
                with urllib.request.urlopen(req,timeout=125) as f:
                    assert f.status==206 and f.headers['Content-Range']==f'bytes {offset}-{last}/{size}'
                    assert f.headers['ETag'].strip('"')==tag
                    with stage.open('ab') as out:
                        shutil.copyfileobj(f,out,length=1024**2)
                if stage.stat().st_size<=offset:raise IOError("No forward progress")
                print(code,stage.stat().st_size,size,time.strftime("%T"),flush=True)
                errors=0
            except Exception as e:
                print("Download",code,repr(e)[:150],flush=True)
                errors+=1
                if errors>12:raise
                time.sleep(min(60,2**errors))
        verify(code,stage)
        stage.replace(path)
    return path,verify(code,path)

