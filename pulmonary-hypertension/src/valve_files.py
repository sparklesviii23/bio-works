"""Verify complete public GSE325416 files. Discard read content after the checks."""
from common import *
from valve import read_valve
from mi_annotation import reference
from mirna_reads import acquire, probes, size
from concurrent.futures import ThreadPoolExecutor,as_completed
import hashlib, json, os, re, shutil, subprocess, time, urllib.request

work=Path("tmp/reads")
root=Path("cache/whole")
plan="0b181cffcc27bc982db1a87755df75dfa9b70d62c8c0c210f4a9e8f197aca570"

def panel():
    assert hashlib.sha256(Path("paper/plans/mirna_full.tex").read_bytes()).hexdigest()==plan
    _,b,_,c=read_valve()
    labels=c.loc[:,(1e6*c.div(c.sum(axis=1),axis=0)).ge(1).mean()>=.25].columns
    m=reference("22","mature")
    members={}
    for s in labels:
        members.setdefault(m[s].replace("U","T"),[]).append(s)
    assert len(labels)==240 and len(members)==236
    rows=[(g[0],bases,"panel") for bases,g in members.items()]
    other=probes()
    for k,t in other.items():
        v=t.decode()
        rows.append((k+"_start",v,"extra"))
        if k in ["A22","B22","Anew","Bnew"]:
            rows.append((k+"_window",v,"window"))
        if k in ["A22","B22"]:
            for j in range(18,22):
                rows.append((k+"_"+str(j),v[:j],"short"))
    return b,c,dict((g[0],g) for g in members.values()),rows

def build():
    work.mkdir(exist_ok=True,parents=True)
    root.mkdir(exist_ok=True,parents=True)
    *_,rows=panel()
    s="".join(" ".join(t)+"\n" for t in rows)
    spec=work/"panel.tsv"
    spec.write_text(s)
    cpp=Path("src/valve_starts.cpp")
    exe=work/"valve_starts"
    compiler=os.environ.get("CXX","c++")
    subprocess.run([compiler,"-std=c++17","-O3","-o",str(exe),str(cpp),"-lz"],check=True)
    return exe,spec,hashlib.sha256(cpp.read_bytes()+s.encode()).hexdigest()

def checksum(path,record):
    md=hashlib.md5()
    sha=hashlib.sha256()
    assert path.stat().st_size==record.fastq_bytes
    with path.open("rb") as f:
        prefix=f.read(size)
        assert hashlib.sha256(prefix).hexdigest()==record.sha256
        md.update(prefix)
        sha.update(prefix)
        while chunk:=f.read(4*2**20):
            md.update(chunk)
            sha.update(chunk)
    if md.hexdigest()!=record.fastq_md5:
        raise ValueError("MD5 mismatch")
    return sha.hexdigest()

def download(row,dst):
    url="https://"+row.fastq_ftp
    assert row.url==url and row.fastq_md5==row.md5_full
    for i in range(36):
        try:
            offset=dst.stat().st_size if dst.is_file() else 0
            extra=row.fastq_bytes-offset
            if shutil.disk_usage(work).free<extra+600*2**20:
                raise RuntimeError("Low space")
            if extra>0:
                headers={"User-Agent":"PH-reanalysis/1.0"}
                while offset<row.fastq_bytes:
                    last=min(row.fastq_bytes-1,offset+12*2**20-1)
                    headers["Range"]=f"bytes={offset}-{last}"
                    with urllib.request.urlopen(urllib.request.Request(url,headers=headers),timeout=100) as f:
                        if f.status==206:
                            assert f.headers["Content-Range"]==f"bytes {offset}-{last}/{row.fastq_bytes}"
                        else:
                            assert f.status==200
                            offset=0
                            last=row.fastq_bytes-1
                        with dst.open("ab" if offset else "wb") as w:
                            shutil.copyfileobj(f,w,length=512*1024)
                    offset=dst.stat().st_size
                    if offset<last+1:
                        print(row.run_accession,"Range ended early. Resume at",offset,flush=True)
                        if offset<=int(headers["Range"].split("=")[1].split("-")[0]):
                            raise IOError("No forward progress")
                        time.sleep(2)
                    assert offset<=last+1
            if dst.stat().st_size!=row.fastq_bytes:raise IOError("Short transfer")
            return checksum(dst,row)
        except Exception as e:
            if i>=35: raise
            if dst.is_file() and dst.stat().st_size>=row.fastq_bytes:dst.unlink()
            print(row.run_accession,"retry",type(e).__name__,str(e)[:80],flush=True)
            time.sleep(min(2**i,60))

def process(row,engine,fetch=download):
    key=row.run_accession
    assert re.fullmatch("SRR[0-9]+",key)
    file=root/(key+".json")
    exe,spec,digest=engine
    if not file.exists():
        dst=work/(key+".part")
        sha=fetch(row,dst)
        out=subprocess.check_output([str(exe),str(spec),str(dst),str(row.n)],text=True)
        a,b={},{}
        for line in out.strip().splitlines():
            k,x,y=line.split()
            assert k not in a
            a[k],b[k]=int(x),int(y)
        r=dict(run_accession=key,sha256=sha,md5=row.fastq_md5,bytes=row.fastq_bytes,
               prefix_digest=row.sha256,first=a,later=b,plan=plan,engine=digest)
    else:
        dst=None
        r=json.loads(file.read_text())
    assert r['md5']==row.fastq_md5 and r['engine']==digest and r['plan']==plan
    assert r['prefix_digest']==row.sha256 and r['run_accession']==key and r['bytes']==row.fastq_bytes
    assert r['first']['n']==row.n and r['first']['n']+r['later']['n']==row.read_count
    for period in ('first','later'):
        v=r[period]
        assert v["A22_start"]==v["hsa-miR-550a-3p"] and v["B22_start"]==v["hsa-miR-550b-2-5p"]
        assert 0<v["denominator"]<=v["n"]
        for p in ("A22","B22"):
            assert v[p+"_18"]>=v[p+"_19"]>=v[p+"_20"]>=v[p+"_21"]>=v[p+"_start"]
        assert all(0<=q<=v["n"] for q in v.values())
    for k in ['A22_start','B22_start','A22_window','B22_window','Anew_window','Bnew_window',
              '16-5p_sense_start','16-5p_antisense_start','451a_sense_start','451a_antisense_start']:
        assert r['first'][k]==row.checks[k]
    if dst:
        tmp=file.with_suffix(".tmp")
        tmp.write_text(json.dumps(r))
        tmp.replace(file)
        dst.unlink()
    return r

def files():
    engine=build()
    q=acquire()
    q["checks"]=q.to_dict("records")
    q=q.sort_values("fastq_bytes")
    assert len(q)==142
    output=[]
    failures=[]
    with ThreadPoolExecutor(max_workers=2) as pool:
        jobs={pool.submit(process,row,engine):row.run_accession for row in q.itertuples(index=False)}
        for j in as_completed(jobs):
            try:
                output.append(j.result())
                if len(output)%4==0 or len(output)==1:print("Full files checked",len(output),time.strftime("%H:%M:%S"),flush=True)
            except Exception as e:
                failures.append(jobs[j])
                print("Error",jobs[j],type(e).__name__,str(e)[:230],flush=True)
                if len(failures)>=3:
                    for other in jobs:other.cancel()
                    raise
    assert not failures,failures
    rows=[]
    for entry in sorted(output,key=lambda t:t["run_accession"]):
        r={k:v for k,v in entry.items() if k not in ("first","later")}
        r["read_count"]=entry["first"]["n"]+entry["later"]["n"]
        r["prefix_count"]=entry["first"]["n"]
        r["prefix_agreements"]=10
        rows.append(r)
    save(rows,"mirna_files")
    v=q.set_index("run_accession").alias
    return [pd.DataFrame({v.loc[e['run_accession']]:e[tag] for e in output}).T.sort_index() for tag in ('first','later')]

if __name__=="__main__":
    a,b=files()
    print(a.n.sum(),b.n.sum())
