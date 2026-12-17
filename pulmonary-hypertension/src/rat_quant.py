"""Compare six pairs of aggregate transcript estimates with the same input fragments."""
from rat_index import *
import json, tempfile, contextlib, argparse, io

def compile_stream():
    setup()
    binary=tmp/'paired_stream'
    src=Path("src/paired_stream.cpp")
    subprocess.run([os.environ.get("CXX","c++"),"-std=c++17","-O3","-pthread",str(src),"-o",str(binary)],check=True)
    return (binary,sha(src))

def commands(file,limit):
    dump=[exe("fastq-dump"),"--split-spot","-Z","--skip-technical","--fasta","0","--defline-seq",">$si/$ri"]
    if limit:dump+=["-X",str(limit)]
    return dump+[str(file.resolve())]

def pair(path,limit,binary,out):
    base=env()
    expected=limit or int(runs().loc[path.stem,"read_count"])
    jobs=[]
    deadline=time.monotonic()+(140 if limit else 3600)
    pipes=[out/f"{k}{mate}.fa" for k in spec for mate in (1,2)]
    for p in pipes:os.mkfifo(p,mode=0o600)
    with contextlib.ExitStack() as cleanup:
        def start(args,name,**kwargs):
            err=cleanup.enter_context(open(out/(name+".log"),"wb"))
            job=subprocess.Popen([str(x) for x in args],stderr=err,env=base,**kwargs)
            jobs.append((job,name))
            return job
        try:
            for j,key in enumerate(spec):
                cmd=[exe("kallisto"),"quant","--plaintext","-i",tmp/(key+".idx"),"-o",out/key,"-t","2","--verbose",*pipes[j*2:j*2+2]]
                start(cmd,key)
            f=start(commands(path,limit),"sra",stdout=subprocess.PIPE)
            u=start([binary,*pipes],"pipe",stdin=f.stdout,stdout=subprocess.PIPE)
            f.stdout.close()
            while True:
                codes=[p.poll() for p,k in jobs]
                if all(t==0 for t in codes):break
                if any(t not in [None,0] for t in codes) or time.monotonic()>deadline:
                    for p,k in jobs:print(k,p.poll(),(out/(k+".log")).read_text(errors="replace")[-430:])
                    raise RuntimeError("The pair comparison failed or timed out")
                time.sleep(.25 if limit else 1)
            n,b1,b2=[int(s) for s in u.stdout.read().split()]
            assert n==expected,(n,expected)
        finally:
            for p,k in jobs:
                if p.poll() is None:p.kill()
                p.wait()
    summary={"pairs":n,"bases_1":b1,"bases_2":b2}
    for key in spec:
        info=json.loads((out/key/"run_info.json").read_text())
        assert info["n_processed"]==n,info["n_processed"]
        assert info["n_targets"]==len(mapping(key))
        s={k:info[k] for k in ['n_targets','n_processed','n_pseudoaligned','n_unique','p_pseudoaligned','p_unique','kallisto_version','index_version']}
        assert s['kallisto_version']=='0.52.0'
        target=out/key/"abundance.tsv"
        s.update(reference=spec[key][-1],index=sha(tmp/(key+".idx")),abundance=sha(target))
        summary[key]=s
        print(key,n,info["n_pseudoaligned"],info["p_pseudoaligned"],time.strftime("%T"),flush=True)
    return summary

def certificate(code,digest):
    f=root/(code+".json")
    if not f.exists():return None
    d=json.loads(f.read_text())
    assert d['run']==code and d['engine']==digest and d['plan']==plan and d['tag']==source[code][1]
    assert int(runs().loc[code,'read_count'])==d['pairs']
    for key in spec:
        assert d[key]["reference"]==spec[key][-1]
        assert d[key]["abundance"]==sha(root/(code+"_"+key+".tsv"))
        assert d[key]["n_processed"]==d["pairs"]
    return d

def quantify(code,stream,limit=None):
    binary,digest=stream
    if not limit and certificate(code,digest):return certificate(code,digest)
    path,file_sha=get(code)
    print(code,limit or "all","verified",file_sha,time.strftime("%T"),flush=True)
    with tempfile.TemporaryDirectory(dir=tmp) as t:
        out=Path(t)
        s=pair(path,limit,binary,out)
        if limit:return s
        s.update(run=code,sha256=file_sha,tag=source[code][1],bytes=source[code][0],plan=plan,
                 engine=digest,sra=version("fastq-dump"))
        for key in spec:
            a=out/key/"abundance.tsv"
            a.replace(root/(code+"_"+key+".tsv"))
        f=root/(code+".json")
        f.with_suffix(".tmp").write_text(json.dumps(s,sort_keys=True,indent=2))
        f.with_suffix(".tmp").replace(f)
        assert certificate(code,digest)==s
        path.unlink()
        return s

def validate(code,stream,limit=20000):
    """Compare the stream with independent two-file FASTQ input and one worker."""
    binary,digest=stream
    path,file_sha=get(code)
    with tempfile.TemporaryDirectory(dir=tmp) as t:
        out=Path(t)
        s=pair(path,limit,binary,out)
        subprocess.run([exe("fastq-dump"),"--split-files","--skip-technical","-X",str(limit),"-O",str(out),str(path.resolve())],env=env(),check=True)
        files=[out/(code+"_"+str(i)+".fastq") for i in [1,2]]
        assert all(p.exists() for p in files)
        checks=[]
        for key in spec:
            check=out/(key+"_file")
            cmd=[exe("kallisto"),"quant","--plaintext","-i",tmp/(key+".idx"),"-o",check,"-t","1",*files]
            subprocess.run([str(x) for x in cmd],check=True,env=env())
            info=json.loads((check/"run_info.json").read_text())
            n=s[key]
            assert all(info[k]==n[k] for k in ("n_processed","n_pseudoaligned","n_unique"))
            a=pd.read_table(check/"abundance.tsv",index_col=0)
            b=pd.read_table(out/key/"abundance.tsv",index_col=0)
            assert a.index.equals(b.index)
            diff=(a-b).abs().max()
            checks.append(dict(reference=key,run=code,pairs=limit,assigned=n["n_pseudoaligned"],unique=n["n_unique"],
                               transcript_count=len(a),max_abs_counts=diff.est_counts,max_abs_tpm=diff.tpm,
                               stream_sha=n["abundance"],regular_sha=sha(check/"abundance.tsv"),
                               sra_sha=file_sha,engine=digest))
        print("Independent FASTQ checks",[(c["max_abs_counts"],c["max_abs_tpm"]) for c in checks],flush=True)
        assert all(c["max_abs_counts"]<.0001 and c["max_abs_tpm"]<.001 for c in checks)
        (root/"check.json").write_text(json.dumps(checks,indent=2,sort_keys=True))
    return checks


def run(rebuild=False):
    setup()
    order=sorted(source,key=lambda x:source[x][0])
    digest=sha("src/paired_stream.cpp")
    need=[k for k in order if not certificate(k,digest)]
    if not need:return [certificate(k,digest) for k in order]
    indices()
    version("fastq-dump")
    stream=compile_stream()
    if not (root/"check.json").exists():validate(order[0],stream)
    for code in need:quantify(code,stream)
    return [certificate(k,digest) for k in order]

if __name__=="__main__":
    args=argparse.ArgumentParser()
    args.add_argument("--probe",type=int)
    a=args.parse_args()
    if a.probe:
        indices()
        quantify("SRR29979669",compile_stream(),a.probe)
    else:run()
