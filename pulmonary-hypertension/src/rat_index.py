"""Verify the transcript references and build the two indices for GSE273007."""
from rat_archive import *
from geo import grab
import subprocess, gzip, re, pandas as pd

spec={
 "rat":(110,"rattus_norvegicus","Rattus_norvegicus.mRatBN7.2","a563c46b61d546d837f76c42328a3b5323318919d2df86086a7d8d12abc21cfa"),
 "mouse":(102,"mus_musculus","Mus_musculus.GRCm38","2947b18c23ca387ca5509a298c8feaa09b719c0110852851892e973da60ff655")
}

def runs():
    path=grab("https://www.ebi.ac.uk/ena/portal/api/filereport?accession=PRJNA1139786&result=read_run&fields=run_accession,experiment_accession,read_count,library_layout,fastq_ftp,fastq_md5,fastq_bytes,sra_ftp,sra_md5,sra_bytes&format=tsv&limit=0","PRJNA1139786.tsv")
    r=pd.read_table(path).set_index("run_accession")
    assert set(r.index)==set(source) and (r.library_layout=="PAIRED").all()
    return r

def reference(key):
    rel,sp,file,digest=spec[key]
    p=grab(f'https://ftp.ensembl.org/pub/release-{rel}/fasta/{sp}/cdna/{file}.cdna.all.fa.gz')
    assert sha(p)==digest
    return p

def sha(path):
    with open(path,'rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()

def mapping(key,path=None):
    rows=[]
    with gzip.open(path if path else reference(key),'rb') as f:
        for line in f:
            if not line.startswith(b'>'):continue
            s=line[1:].decode()
            gene=re.search(r"\sgene:(\S+)",s)
            name=re.search(r"\sgene_symbol:(\S+)",s)
            rows.append((s.split()[0],gene.group(1),None if not name else name.group(1)))
    d=pd.DataFrame(rows,columns=['target_id','gene','symbol']).set_index('target_id')
    assert d.index.is_unique and d.groupby("gene")['symbol'].nunique().max()==1
    return d

def env():
    home=Path("tmp/engines").resolve()
    home.mkdir(exist_ok=True,parents=True)
    return dict(os.environ, HOME=str(home),TMPDIR=str(tmp.resolve()))

def exe(name):
    path=shutil.which(name)
    if not path:
        path=next(Path("tmp/engines").glob("**/"+name))
        if not path.is_file():path=next(q for q in Path("tmp/engines").glob("**/"+name) if q.is_file())
    return str(Path(path).absolute())

def version(name):
    args="version" if name=="kallisto" else "--version"
    s=subprocess.check_output([exe(name),args],stderr=subprocess.STDOUT,env=env()).decode()
    expected={"kallisto":"0.52.0","fastq-dump":"3.4.1"}[name]
    assert expected in s,(name,s[:80])
    return expected

def indices():
    setup()
    ver=version('kallisto')
    for key in spec:
        p=reference(key)
        index=tmp/(key+'.idx')
        mark=tmp/(key+'.index.sha256')
        if not index.exists() or not mark.exists() or mark.read_text()!=sha(index)+' '+spec[key][-1]+' '+ver:
            subprocess.run([exe("kallisto"),"index","-i",str(index),"-k","31","-t","2",str(p)],
                check=True,env=env())
            mark.write_text(sha(index)+' '+spec[key][-1]+' '+ver)
        print(key,ver,sha(index),time.strftime("%T"),flush=True)

if __name__=="__main__":
    indices()
