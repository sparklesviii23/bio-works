"""One-device queue for the saved matched study. No scheduler or login hooks."""
import argparse
import datetime
import fcntl
import os
import signal
import subprocess
import sys
import time

from src.common import ROOT, read_json
from src.full_train import DATASETS, OUT, STOP, atomic
from src.full_inputs import OUTPUT

STATE = OUT/"queue.json"
LOCK = OUT/"queue.lock"
LOG = OUT/"queue.log"
stopping = False


def request_stop(*_):
    global stopping
    stopping = True


def on_ac():
    if sys.platform!="darwin":
        return True
    p = subprocess.run(["/usr/bin/pmset","-g","batt"],capture_output=True,text=True)
    return p.returncode==0 and "'AC Power'" in p.stdout


def record(phase, **detail):
    info = dict(phase=phase,pid=os.getpid(),updated=datetime.datetime.now().astimezone().isoformat(),
                **detail)
    atomic(STATE,info)
    print(info,flush=True)


def schedule():
    # Complete each pair of fits before moving to the next screen.
    yield ["src.full_query"], "Frozen inference, 150 controls"
    for fold in range(1,6):
        for dataset in DATASETS:
            yield ["src.full_train","--datasets",dataset,"--folds",str(fold)],f"{dataset} fold {fold}"
    yield ["src.scale_summary","--completed"],"Aggregate completed fits"


def run():
    signal.signal(signal.SIGINT,request_stop)
    signal.signal(signal.SIGTERM,request_stop)
    with LOCK.open("a") as lock:
        fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
        for args,desc in schedule():
            while True:
                if stopping or STOP.exists():
                    record("paused",job=desc)
                    return
                if not on_ac():
                    record("waiting_for_ac",job=desc)
                    while not stopping and not STOP.exists() and not on_ac():
                        time.sleep(30)
                    continue
                child = subprocess.Popen([sys.executable,"-u","-m",*args],cwd=ROOT)
                record("running",job=desc,child=child.pid)
                pause = False
                while child.poll() is None:
                    if not pause and (stopping or STOP.exists() or not on_ac()):
                        pause = True
                        child.terminate()
                    try:
                        child.wait(timeout=10)
                    except subprocess.TimeoutExpired:
                        pass
                if child.returncode and not (pause and child.returncode==-signal.SIGTERM):
                    record("error",job=desc,code=child.returncode)
                    raise SystemExit(child.returncode)
                if not pause and not stopping and not STOP.exists():
                    break
        record("complete")


def active():
    with LOCK.open("a") as f:
        try:
            fcntl.flock(f,fcntl.LOCK_EX|fcntl.LOCK_NB)
        except BlockingIOError:
            return True
    return False


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("command",choices=("start","status","pause","worker"))
    args = parser.parse_args()
    OUT.mkdir(exist_ok=True,parents=True)
    if args.command=="pause":
        STOP.touch()
        print("Pause requested. The current optimizer update may finish first.")
    elif args.command=="status":
        print("Worker active",active(),"AC connected",on_ac(),"pause requested",STOP.exists())
        if STATE.exists():
            print("Last event",read_json(STATE))
        for path in sorted(OUT.glob("tuned-*/status.json")):
            d = read_json(path)
            print(path.parent.name,d["phase"],d["step"],"/",d["spec"]["steps"])
    elif args.command=="worker":
        run()
    elif not active():
        required = [OUTPUT,*[OUT/(k+"_full.npz") for k in DATASETS[1:]]]
        if not all(p.is_file() for p in required):
            raise FileNotFoundError("Prepare inputs first with src.full_inputs and src.full_external")
        STOP.unlink(missing_ok=True)
        with LOG.open("a") as log:
            proc = subprocess.Popen([sys.executable,"-u","-m","src.full_queue","worker"],
                                    cwd=ROOT,stdin=subprocess.DEVNULL,stdout=log,
                                    stderr=subprocess.STDOUT,start_new_session=True)
        print("Started",proc.pid,LOG)
    else:
        print("Queue already running")


if __name__=="__main__":
    main()
