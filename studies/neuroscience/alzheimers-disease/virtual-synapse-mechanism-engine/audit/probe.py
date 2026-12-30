"""Compare the browser integrator to an independently integrated stiff solve."""
import numpy as np
from src.view import kernel
from src.io import basic
from src.experiments import contact,controls,run,fast,F,S,probe_initial,probe_drive
from src.locked import selected
import json,subprocess

def points():
    p=selected()
    for radius,length,load,h in [(.05,.5,0.,0.),(.05,.5,50.,72.),(.019,.85,200.,72.),
                                 (.085,.5,0.,0.),(.085,.5,100.,120.)]:
        m=contact(radius=radius,length=length)
        s=run(m[None],controls(load),p,h)[0]
        if s[S['lost']]:raise ValueError('bad probe')
        for paired in [True,False]:
            yield s,m,p,paired

def check_wave(inputs,actual):
    worst={key:0. for key in ['v','c','nano','dend','pv','charge']}
    for (s,m,p,paired),data in zip(inputs,actual,strict=True):
        t,y=fast.trajectory(probe_drive(s,m,p),probe_initial(s,True),20.,14. if paired else 0.,
                            'Radau',1.e-9,sample=.05)
        for key,k in [('v','vh'),('c','bulk'),('nano','nano'),('dend','vd'),('pv','vp')]:
            worst[key]=max(worst[key],float(np.max(abs(np.array(data[key])-y[:,F[k]]))))
        worst['charge']=max(worst['charge'],data['charge'])
    return worst

def node_compare():
    inputs=list(points())
    params=json.dumps(inputs,default=basic)
    program=kernel()+'\nconst jobs='+params+';\nconsole.log(JSON.stringify(jobs.map(q=>electricalProbe(...q))))'
    r=subprocess.run(['node','-'],input=program,text=True,capture_output=True)
    if r.returncode:raise RuntimeError(r.stderr)
    return check_wave(inputs,json.loads(r.stdout))

if __name__=='__main__':print(node_compare())

