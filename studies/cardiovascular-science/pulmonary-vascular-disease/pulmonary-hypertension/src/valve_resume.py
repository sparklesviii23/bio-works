"""Alternative acquisition client for a serial batch of large files, with the same checks."""
import time,shutil,subprocess
from pathlib import Path
import valve_files as script

def resume(row,dst):
    assert "https://"+row.fastq_ftp==row.url and row.md5_full==row.fastq_md5
    def size():return dst.stat().st_size if dst.is_file()else 0
    fails=0
    while size()<row.fastq_bytes:
        assert row.fastq_bytes-size()+700*2**20<shutil.disk_usage(script.work).free
        before=size()
        proc=subprocess.run(["curl","--fail","--silent","--show-error","--continue-at","-",
                 "--connect-timeout","40","--max-time","1200","--speed-limit","1024",
                 "--speed-time","50","--user-agent","PH-reanalysis/1.0","--output",str(dst),row.url],
                 timeout=1250,capture_output=True)
        print(row.run_accession,size(),row.fastq_bytes,proc.returncode,time.strftime("%H:%M:%S"),flush=True)
        if size()<=before:
            fails+=1
            if fails>=32:raise IOError(proc.stderr[:130].decode())
            time.sleep(min(2**fails,60))
        else:
            fails=0
            if size()<row.fastq_bytes:time.sleep(3)
    return script.checksum(dst,row)

def run(last=30):
    script.work=Path('tmp/serial')
    engine=script.build()
    q=script.acquire()
    q["checks"]=q.to_dict("records")
    q=q.sort_values("fastq_bytes")
    for row in q.tail(last).iloc[::-1].itertuples(index=False):
        # If a second client made progress, leave its part of the list alone.
        ahead=sum(not (script.root/(a+".json")).exists() for a in q.loc[q.fastq_bytes<row.fastq_bytes,"run_accession"])
        if ahead<12:break
        print("Verify",row.run_accession,ahead,time.strftime("%H:%M:%S"),flush=True)
        script.process(row,engine,resume)

if __name__=="__main__":
    run()
