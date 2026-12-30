"""Compile the offline experiment as a single portable HTML file."""
from .config import *
from .metrics import _nodes,_weights

def build():
    from .surface import build as surface
    from .order_read import viewer
    d=surface()
    d['ordered']=viewer()
    from .interactive import cognitive,drift_input
    d['daily']=cognitive()
    d['drift']=drift_input()
    d['nodes']=_nodes.tolist();d['weights']=_weights.tolist()
    d['speeds']=list(HS)
    d['channels']=dict(rapid='Rapid · hypothetical',digital='Digital · paired visits',weekly='Digital · weekly',
              cdr='CDR-SB',p_tau217='Plasma p-tau217 · assumed',GFAP='Plasma GFAP · assumed',
              YWHAG_NPTX2='CSF YWHAG:NPTX2 · assumed',TMS_EEG_P30='TMS-EEG P30 · assumed')
    d['examples']={}
    for q in read_csv('example',ROOT/'charts'):
        z=d['examples'].setdefault(q['synthetic_id'],{}).setdefault(q['channel'],[])
        z.append([float(q['actual_time']),*[float(q[k]) if q[k] else None for k in CLASSES]])
    d['validation']={}
    for x in read_csv('holdout'):
        if x['N']!='256' or x['design']=='D4':continue
        d['validation'].setdefault(x['design'],{})[x['h_days']]=dict(abc=float(x['blind_three_accuracy']),low=float(x['blind_worst_recall']))
    for x in read_csv('between_speeds'):
        if x['h_days']=='365':d['far']=float(x['three_accuracy'])
        if x['on_grid']=='1':
            d['validation'].setdefault('D4',{})[x['h_days']]=dict(abc=float(x['three_accuracy']),low=float(x['worst_recall']))
    d['confirmed']={}
    for n,file in [(352,'confirmation'),(416,'confirmation_416')]:
        d['confirmed'][n]={x['h_days']:dict(abc=float(x['three_accuracy']),worst=float(x['three_power']),
             lower=float(x['simultaneous_min_lower'])) for x in read_csv(file) if x['rule']=='rank'}
    d['compact']={}
    for x in read_csv('compact_confirmation'):
        d['compact'].setdefault(x['N'],{})[x['h_days']]=dict(abc=float(x['three_accuracy']),
             low=float(x['simultaneous_min_lower']),groups=int(x['groups_per_class']))
    d['groups']=[]
    for row in read_csv('replay_full'):
        if row['show']=='1' or row['truth']!=row['declaration']:
            d['groups'].append(dict(block=int(row['block']),observations=[float(row[k]) for k in ('depth','rebound','pulse')],
                counts=[int(row[k+'_count']) for k in ('depth','rebound','pulse')],
                d2=[float(row['d2_'+k]) for k in CLASSES],declaration=row['declaration'],
                truth=row['truth'],show=int(row['show'])))
    d['simple']={}
    views={'reference':'Reference conditions','joint':'Combined challenge','two_speed':'Two speeds',
           'four_hill':'Four Hill components','informative':'Selective early pause','wide_windows':'Wide visit windows',
           'half_residual':'50% residual activity','noise_x2':'Double measurement noise',
           'sensor3':'Three-day sensor delay','sensor_trend':'Sensor drift','input_only':'Exposure-only sensor',
           'alias':'C imitates A','joint_brutal':'Combined severe attack'}
    rows=read_csv('readable_rules')
    for key,label in views.items():
        d['simple'][key]=dict(name=label,values=[min(float(z['three_accuracy']) for z in rows
              if z['N']=='256' and z['scenario']==key and z['method']==mode) for mode in ('full','four')])
    d['anchor']=[[0,0]]+[[int(x['month']),float(x['target'])] for x in read_csv('matched',ROOT/'anchors')
                 if x['six_month_grid']=='1' and x['analysis']=='FAS+' and x['endpoint']=='CDR-SB']
    d['arms']=[[0]+[float(x['target']) for x in read_csv('arms',ROOT/'anchors') if x['analysis']=='FAS+' and x['arm']==arm]
                for arm in ['placebo','lecanemab']]
    assert len(d['anchor'])==4 and all(len(a)==4 for a in d['arms'])
    def load(f):return (ROOT/'assets'/f).read_text(encoding='utf-8')
    data=json.dumps(d,separators=(',',':'),ensure_ascii=False,allow_nan=False,
                    default=lambda v:v.tolist() if isinstance(v,np.ndarray) else v.item()).replace('<',r'\u003c')
    app='\n'.join(load(f+'.js') for f in ('model','plots','extensions','app'))
    content=load('page.html').replace('/*STYLE*/',load('style.css')).replace('/*APP*/',app)
    html=content.replace('#LABEL#',LABEL).replace('#DATA#',data)
    publish(ROOT/'explore.html',html.encode('utf-8'))
    print('Offline explorer',len(html.encode()),'bytes,',len(d['entries']),'schedules.',flush=True)

if __name__=='__main__':build()
