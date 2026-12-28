"""Append-only audit. The prior summary is invalidated before a new attempt."""
import json,subprocess,hashlib,uuid,datetime,traceback
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
def event(**data):
    with (ROOT/'execution_logs/solver_history.jsonl').open('a') as f:
        print(json.dumps(dict(id=run_id,utc=datetime.datetime.now(datetime.timezone.utc).isoformat(),**data)),file=f)
def execute(args,**kw):
    p=subprocess.run(args,**kw)
    event(argv=[str(x) for x in args[1:]],exit=p.returncode,stderr=p.stderr,output=p.stdout)
    return p
def audited(main,target):
    global run_id
    run_id=uuid.uuid4().hex
    target=ROOT/'results'/target
    event(stage='begin',target=target.name,sources={p.name:hashlib.sha256(p.read_bytes()).hexdigest() for p in (ROOT/'simulations').glob('*') if p.suffix in ('.cpp','.py')})
    target.unlink(missing_ok=True)
    try:
        main()
        assert target.is_file()
        event(stage='success',sha256=hashlib.sha256(target.read_bytes()).hexdigest())
    except BaseException:
        target.unlink(missing_ok=True)
        event(stage='failure',traceback=traceback.format_exc())
        raise
