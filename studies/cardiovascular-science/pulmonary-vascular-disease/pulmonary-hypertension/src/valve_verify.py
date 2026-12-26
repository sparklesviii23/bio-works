"""Independent prefix counts by length. Check all panel columns without storing reads."""
from collections import Counter,defaultdict
from hashlib import sha256
from pathlib import Path
import json
import sys
import time
import subprocess
import zlib
from valve_files import panel
from mirna_reads import acquire,size
from common import save

STORE=Path("cache/first_check")


def recipe():
    *_,entries=panel()
    k=defaultdict(dict)
    for name,value,kind in entries:
        if kind=="panel":
            k[len(value)][value.encode()]=name
    return entries,k


def independent(data,entries,k):
    blocks=[]
    while data:
        reader=zlib.decompressobj(31)
        blocks.append(reader.decompress(data))
        data=reader.unused_data
        if data:assert reader.eof
    content=b"".join(blocks)
    lines=content.split(b"\n")
    n=(len(lines)-1)//4
    assert n and lines[0].startswith(b"@") and lines[4*n-2].startswith(b"+")
    # Compact the first 30 bases. A newline cannot occur between bases in a read.
    parts=lines[1:4*n:4]
    del lines
    assert len(parts)==n
    matrix=Counter()
    denom=0
    for v in parts:
        d=0
        for ell,index in k.items():
            if len(v)<ell:continue
            u=index.get(v[:ell])
            if u is not None:
                matrix[u]+=1
                d=1
        denom+=d
    allbytes=b"\n"+b"\n".join(x[:30] for x in parts)
    output={"n":n,"denominator":denom}
    for t,b,g in entries:
        if g=="panel":output[t]=matrix[t]
        elif g=="window":
            assert len(b)>15
            output[t]=allbytes.count(b.encode())
        else:output[t]=allbytes.count(b"\n"+b.encode())
    return output


def part(row,offline):
    key=row.run_accession
    for folder in ("tmp/reads","tmp/serial"):
        p=Path(folder)/(key+".part")
        try:
            if p.stat().st_size>=size:
                with p.open("rb") as f:return f.read(size)
        except FileNotFoundError:pass
    if offline:return None
    assert row.url.startswith("https://ftp.sra.ebi.ac.uk/") and row.url.endswith(".fastq.gz")
    try:
        p=subprocess.run(["curl","--fail","--silent","--show-error","--range",f"0-{size-1}",
                          "--max-filesize",str(size),"--connect-timeout","40","--max-time","240",
                          "--user-agent","PH-reanalysis/1.0",row.url],capture_output=True,timeout=265)
        if p.returncode==0 and len(p.stdout)==size:return p.stdout
        print("Retry",key,p.returncode,len(p.stdout),flush=True)
    except subprocess.TimeoutExpired:pass
    return None


def build(offline=False,follow=False):
    STORE.mkdir(exist_ok=True,parents=True)
    entries,k=recipe()
    q=acquire().sort_values("fastq_bytes")
    for round in range(1000 if follow else 12):
        missing=0;added=0
        active={f.stem for folder in ("tmp/reads","tmp/serial") for f in Path(folder).glob("*.part")}
        for r in q.assign(active=q.run_accession.isin(active)).sort_values(["active","fastq_bytes"],ascending=[False,True]).itertuples(index=False):
            dst=STORE/(r.run_accession+".json")
            if dst.exists():continue
            output=Path("cache/whole")/dst.name
            remote=(output.is_file() and (not follow or added<2))
            raw=part(r,offline or not remote)
            if raw is None:
                missing+=1
                continue
            assert sha256(raw).hexdigest()==r.sha256
            z=independent(raw,entries,k)
            assert z["n"]==r.n
            if output.exists():
                assert z==json.loads(output.read_text())["first"]
            t=dst.with_suffix(".tmp")
            t.write_text(json.dumps(dict(prefix_digest=r.sha256,counts=z)))
            t.replace(dst)
            added+=1
            print("Ready",r.run_accession,len(list(STORE.glob("*.json"))),time.strftime("%T"),flush=True)
        if not missing or (offline and not follow):return
        if not added:time.sleep(min(35,3+3*round))
    raise RuntimeError("Not all prefixes are available")


def check():
    build()
    rows=[]
    for f in sorted(STORE.glob("*.json")):
        v=json.loads(f.read_text())
        ref=json.loads((Path("cache/whole")/f.name).read_text())
        assert ref["prefix_digest"]==v["prefix_digest"] and ref["first"]==v["counts"]
        rows.append(dict(file=f.stem,agreement=len(v["counts"]),records=v["counts"]["n"],
                         prefix_sha256=v["prefix_digest"]))
    assert len(rows)==142
    save(rows,"mirna_file_checks")


if __name__=="__main__":
    if "--follow" in sys.argv:build("--local" in sys.argv,True)
    elif "--local" in sys.argv:build(True)
    else:check()
