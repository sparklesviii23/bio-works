"""Partial public human read audit. Only counts and file digests are cached."""
from common import *
from geo import geo, grab, meta
from mi_annotation import reference,rc
import hashlib,urllib.request,json,time,zlib,re,os
from concurrent.futures import ThreadPoolExecutor,as_completed

size=8*2**20
api="https://www.ebi.ac.uk/ena/portal/api/filereport?accession=PRJNA1439884&result=read_run&fields=run_accession,experiment_accession,read_count,library_layout,fastq_ftp,fastq_md5,fastq_bytes&format=tsv&limit=0"
root=Path("cache/mirna")
plan="b2361af0abf49db5a722eae75264727eb4475da31d877bc42b2c7a43800e2d82"

def metadata():
    assert hashlib.sha256(Path('paper/plans/mirna.tex').read_bytes()).hexdigest()==plan
    f=pd.read_table(grab(api,'PRJNA1439884.tsv'))
    m=meta(geo(325416))
    exp=[k for k in m if k.startswith('relation') and m[k].str.contains('SRX').all()]
    assert len(exp)==1
    m['experiment_accession']=m[exp[0]].str.extract(r'(SRX\d+)',expand=False)
    m['alias']=m.description.str.split(': ').str[1]
    d=m.merge(f,on="experiment_accession",validate="1:1")
    assert len(d)==len(f)==len(m)==142 and (d.library_layout=='SINGLE').all()
    assert d.run_accession.is_unique and d.fastq_ftp.str.startswith('ftp.sra.ebi.ac.uk/vol1/fastq/').all()
    return d

def probes():
    m=reference('22','mature')
    k=reference('current','mature')
    a,b="hsa-miR-550a-3p","hsa-miR-550b-2-5p"
    assert m[a]==rc(m[b])
    look={'A22':m[a],'B22':m[b],'Anew':k[a],'Bnew':k[b]}
    for j in ('16-5p','451a'):
        u=m['hsa-miR-'+j]
        look[j+'_sense']=u
        look[j+'_antisense']=rc(u)
    return {i:x.replace('U','T').encode() for i,x in look.items()}

def scan(blob,markers):
    raw=bytearray()
    b=blob
    while b:
        stream=zlib.decompressobj(wbits=31)
        raw.extend(stream.decompress(b))
        b=stream.unused_data
        assert len(raw)<220*2**20
    # The last record is used only if its quality line has a line terminator.
    lines=raw.split(b'\n')
    n=(len(lines)-1)//4
    assert n>10000
    prefix=bytearray()
    for i in range(0,n*4,4):
        r=lines[i+1]
        assert lines[i].startswith(b'@') and lines[i+2].startswith(b'+') and len(r)==len(lines[i+3])
        prefix+=b'\n'+r[:30]
    out={'n':n,'sha256':hashlib.sha256(blob).hexdigest(),'bytes':len(blob),'plan':plan}
    for k,m in markers.items():
        out[k+'_start']=prefix.count(b'\n'+m)
        if k in ['A22','B22','Anew','Bnew']:
            assert len(m)>15
            out[k+'_window']=prefix.count(m)
    return out

def process(row,markers):
    key=row.run_accession
    assert re.fullmatch('SRR[0-9]+',key)
    dst=root/(key+'.json')
    if dst.exists():
        r=json.loads(dst.read_text())
        assert r['plan']==plan and r['bytes']==size and r['md5_full']==row.fastq_md5
        return r
    url='https://'+row.fastq_ftp
    for i in range(5):
        try:
            request=urllib.request.Request(url,headers={'Range':f'bytes=0-{size-1}','User-Agent':'PH-reanalysis/1.0'})
            with urllib.request.urlopen(request,timeout=140) as f:
                if f.status==206:
                    assert f.headers['Content-Range']==f'bytes 0-{size-1}/{row.fastq_bytes}'
                else: assert f.status==200 and int(f.headers['Content-Length'])==row.fastq_bytes
                data=f.read(size)
                assert len(data)==size
            break
        except Exception:
            if i==4:raise
            time.sleep(2**i)
    r=dict(run_accession=key,md5_full=row.fastq_md5,url=url,**scan(data,markers))
    tmp=dst.with_suffix('.tmp')
    tmp.write_text(json.dumps(r))
    tmp.replace(dst)
    return r

def acquire():
    meta=metadata()
    markers=probes()
    root.mkdir(exist_ok=True,parents=True)
    records=[]
    with ThreadPoolExecutor(max_workers=2) as pool:
        jobs={pool.submit(process,row,markers):row.run_accession for row in meta.itertuples(index=False)}
        failures=[]
        for j in as_completed(jobs):
            try:records.append(j.result())
            except Exception as e:
                failures.append((jobs[j],repr(e)))
                print(failures[-1],flush=True)
            if len(records)%10==0:print("Run prefixes checked",len(records),flush=True)
        assert not failures,failures
    q=pd.DataFrame(records).sort_values("run_accession")
    save(q[['run_accession','url','md5_full','bytes','sha256','plan']],"mirna_read_ranges")
    return meta.merge(q,on="run_accession",validate="1:1")

if __name__=="__main__":
    d=acquire()
    print(len(d),d.n.sum())
