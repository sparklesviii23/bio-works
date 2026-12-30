"""Paper inputs and binding of every reported estimate to a JSON pointer."""
from __future__ import annotations
from collections import defaultdict
from functools import lru_cache
from hashlib import sha256
from pathlib import Path
import math,re, json
from .io import ROOT,read,write,budget,publish,basic
from .schema import SCHEMAS,as_dict
from .engine import defaults,contact,controls,fast,neighbors,fresh
from .biological_sources import PUBLIC_SPINE_CHECK
from .locked import selected
from .units import geometry
from .native import files

LABELS={
 'early_AMPA_fC':'AMPA charge through «report/protocol/start_ms» ms (fC)',
 'peak_EPSP_mV':'Peak dendritic depolarization (mV)',
 'extra_Ca_uM_um3':'Integrated extrasynaptic Ca²⁺ (µM µm³)',
 'paired_Ca_uM':'Peak paired Ca²⁺ increment (µM)',
 'peak_spike_mV':'Peak paired head voltage (mV)',
 'paired_increment':'Induction increment relative to pre-train gain'}
ACTIONS=['Clear Aβ','Energy support','Reduce scrambling','Boost inward transport',
          'Restore PV brake','Block extrasynaptic input','Uncouple tau and Fyn','Immune brake']
UNITS={'1':'dimensionless','uM.um3':'µM µm³','uM':'µM','um':'µm','um3':'µm³','um2/s':'µm²/s',
       'nS/um2':'nS/µm²','ohm.m':'Ω m','uM.ms':'µM ms'}
ORDER=('early','late','removed')
META={
    'figures':list(range(17)),'spike_sample_ms':.05,'warm_h':240,'step_h':.05,'probe_end_ms':60,'pulse_pA_pF':14,'start_ms':3,'end_ms':6,
    'glutamate_count':3000,'train_Hz':20,'pre_min':20,'train_min':5,'test_min':30,
    'low_Hz':1,'health_tolerance':.05,'nominal_nM':50,'high_nM':200,
    'wash_days':14,'later_days':28,'early_h':12,'warm_step_h':.1,'spatial_nM':7,'spatial_h':1080,
    'induction_fraction':.25,'min_E':1.5,'removal':1,'trigger':.85,'tag':.25,'PS':.10,
    'PS_pass':.06,'min_gain':.9,'max_gain':1.1,'gate_hours':.25,'event_h':.1,'ps_hours':2,
    'delta_h':.025,'reference_days':[17.5,25.5],'return_days':[1.5,2.5,3.5,4.5,5.5],
    'exposed_h':72,'eye':.0001,'mid_nM':5,'circuits':12,
    'late_h':240,'bath_doses':[2,4,5,6,8],'half_days':[5,6,7,9],'clearances':[9,19,39],
    'tier_ids':[1,2,3],'memory_MB':25,'plot_KB':400,'spread':.25,'alpha':.05,'interval':.95,
    'max_drift':1e-10,'pore_pS':250,'observation_h':24,'pulse_train_end_ms':90,
    'duty_for_baseline':.03,'early_count':36,'grid_count':18,'activation_steps':4,
    'clock_control_h':30,'on_days':28,'display_step':.08,'small_radius_nm':19,'wide_radius_nm':75,
    'energy_radii_nm':[19,24,50,55],'sample_h':.125,'cutoff_h':48,'lipid_load':20,
    'packing':[.7,1,1.3],'handling_bound':.005,'drift_limit':.002,'energy_gain':2.5,
    'energy_recovery':.4,'slow_check_days':90,'end_healthy_h':96,'short_load':25,'short_h':12,
    'glia_h':1.5,'glia_min':.1,'glia_max':1,'uptake_step':.15,'wMax':1.42,'PV_h':9,
    'probe_browser_ms':20,'score_cap':10,'hours_per_day':24,'limits':[.1,.05,.025,.01],
    'volume_mM':3,'pc_mM':5,'shaft_ATP_mM':2,'control':'activated', 'front_axes':2
}

def report_data():
    m=contact()
    par=selected()
    layout={k:as_dict(k,v) for k,v in {'F':fast.initial(),'D':fast.drive(),'M':m,
              'C':controls(),'S':fresh(m[None])[0],'P':par}.items()}
    public=PUBLIC_SPINE_CHECK
    orders=read('selected_orders')['stages'];strict=read('strict_orders')
    pause=read('selected_pause')
    order_rows=[]
    for s in ORDER:
        for i,k in enumerate(['1','2','3']):
            v=orders[s]['lengths'][k]
            d=strict['stages'][s][k]['days']
            order_rows.append(dict(stage=s,length=i+1,total=v['total'],alive=v['alive'],
                unique=v['unique'],unique_pass=v['unique_passed'],proxy=v['passed'],
                reversals=len(v['reversed_pairs']),proxy_sham='yes' if v['sham'][0] else 'no',
                strict_sham_14='yes' if d['14']['sham'] else 'no',strict14=d['14']['strict'],
                strict28=d['28']['strict'],strict_sham_28='yes' if d['28']['sham'] else 'no'))
    q=read('selected_contact')
    r=read('candidate')
    e=read('obstructions')
    ns=read('neptune')
    w=read('order_window')['main']
    d=read('selected_landscape')
    ap=read('rechallenge')
    coupled=w['bands']['74']
    aux=dict(tag_gain=q['tag']['viability']/q['initial']['viability'],
        wash_gain=q['wash']['336']['viability']/q['initial']['viability'],
        order_span=coupled[1]-coupled[0],
        order_margin=coupled[1]-w['initial'],whole_grid=len(ns['pareto']['points']),
        proxy_recovered=sum(v['proxy'] for v in order_rows if v['stage']=='late'),
        all_schedules=sum(v['total'] for v in order_rows if v['stage']=='late'),
        sequence_total=sum(v['total'] for v in order_rows),
        strict_at_14=sum(v['strict14'] for v in order_rows if v['stage']=='late'),
        strict_at_28=sum(v['strict28'] for v in order_rows if v['stage']=='late'),
        responses=len(LABELS),operators=len(ns['grammar']['operations']),
        de_trials=ns['population']*ns['generations'],fine=ns['fine_confirmations'],
        factorial=len(ns['grammar']['factorial']),
        min_structure_cost=min(t['cost'] for t in ns['grammar']['factorial']),
        protocol_total=len(e['held_out']['conditions']),first_pair_days=d['pair']['loss'][0]/24.,
        first_switch_lag=d['boundary'][2]['absorption_h']-d['boundary'][2]['last_safe_h'],
        retained_rate=public['+']['signal_rise']['1'][0]/public['+']['signal_rise']['1'][1],
        lost=public['+']['retained_total'][1]-public['+']['retained_total'][0],
        control_lost=public['-']['retained_total'][1]-public['-']['retained_total'][0],
        implied_recovered_low=0,expected_open_percent=e['energy']['expected_open'],
        matched_gap_points=100*ap['matched']['occ']['rows']['function']['maximum_abs'],
        bound_points=100*ap['matched']['occ']['rows']['function']['minimax_error_min'],
        matched_bath_points=100*ap['matched']['free_nM']['rows']['direct']['maximum_abs'],
        rank_axes=len(ap['matched']['occ']['x']),accepted=len(read('theoretical_atlas')['accepted_tier3']),
        receptors_opposite=sum(x['receptor_all'] for x in e['held_out']['conditions']),
        E_percentage_increase=r['rows'][2]['metrics']['E_ratio']-1.,
        draws_at_full_probe=read('sensitivity')['full_probe_draws'])
    for k in ['14','28']:
        aux['immune_'+k]=max(map(abs,strict['stages']['late']['2']['trials'][k]['74'][2:]))
    for arm in ['protected','pause','unprotected']:
        aux[arm]={str(day):pause['ensemble'][arm]['surviving'][pause['ensemble']['day'].index(day)] for day in [0,45,90,146]}
    for k in ['direct','receptors','function','bound_tau','ps_in','psd']:
        aux[k+'_contrasts']=[100*a for a in pause['loads']['5.0']['readouts'][k]['daily']]
    alt=read('structural_fine')
    disc=read('discriminator')
    primary=read('memory')
    alternate=read('separate')
    aux['nominal_levels']=sorted(float(v) for v in pause['loads'])
    panels=read("matched_readings")
    aux.update(panel_coordinates=len(panels['features'])*len(panels['wash_h']),
        screened_structures=len(read('structural_screen')['values']),
        primary_lag=primary['selected']['control'][0][2],struct_lag=alt['memory']['control'][0][2],
        training_eligible=len(alt['confirmed']),test_labeled=disc['winner']['tau']+disc['winner']['scaffold'],
        labeled_success=disc['winner']['tau_correct']+disc['winner']['scaffold_correct'],
        test_blind=(disc['winner']['tau_correct']+disc['winner']['scaffold_correct'])/disc['retained'],
        split_cases=len(alternate['all']),
        parameter_axes=len(disc['axes']),day_42=primary['recovery']['daily'][-1]['days'],
        three_min=primary['recovery']['cutoffs']['0.05']['first_pass']['h']-
             primary['recovery']['cutoffs']['0.05']['last_failed']['h'])
    # A directly auditable unit dictionary, coefficient source and input protocol.
    return dict(tier=2,protocol=META,vectors=layout,units=SCHEMAS,reference=as_dict('P',defaults()),
                geometry=geometry(diffusion_um2_s=par[list(SCHEMAS['P']).index('diff')]),
                neighbors=neighbors(),public=public,derived=aux,order_rows=order_rows,
                spike_code=(ROOT/'src/spike.inc').read_text(),laws={p.stem:p.read_text() for p in files()})

@lru_cache(maxsize=None)
def get(name):return read(name)
def fetch(path):
    head,*parts=path.split('/')
    obj=get(head)
    for k in parts:obj=obj[int(k)] if isinstance(obj,list) else obj[k]
    return obj

def tag(key,fmt=''):
    return '«'+key+('|'+fmt if fmt else '')+'»'

def table(header,rows,align=None):
    if align is None:align='l'+'r'*(len(header)-1)
    def row(values):return '| '+' | '.join(str(v) for v in values)+' |'
    return '\n'.join([row(header),row([{'l':':---','r':'---:','c':':---:'}[i] for i in align])]+[row(r) for r in rows])

def criteria():
    items=[]
    for j,row in enumerate(get('candidate')['rows']):
        def status(where):return 'Pass' if get(where)['rows'][j]['pass_model'] else '**Miss**'
        def show(where):
            return ' · '.join(tag(f'{where}/rows/{j}/checks/{k}/value','.4g') for k in range(len(row['checks'])))
        items.append(['C'+str(j+1),row['name'],status('constraints'),status('candidate'),show('candidate')])
    return table(['Test','Question','Reference','Selected','Selected measurements in rule order'],items,'llccl')

def thresholds():
    items=[]
    for j,row in enumerate(get('candidate')['rows']):
        limits=[]
        for k,r in enumerate(row['checks']):
            key=f'candidate/rows/{j}/checks/{k}/'
            sign={'<=':'≤','>=':'≥'}[r['direction']]
            limits.append('`'+r['name']+'` '+sign+' '+tag(key+'threshold','.6g')+' ('+tag(key+'scale','.6g')+')')
        src=', '.join(row['sources'])
        items.append(['C'+str(j+1),'<br>'.join(limits),tag(f'candidate/rows/{j}/observed')+' '+src])
    return table(['Test','Limits (penalty scales)','Evidence context and ledger keys'],items,'lll')

def probe():
    rows=[]
    for k,label in LABELS.items():
        rows.append([label]+[tag(f'selected_contact/probe/{q}/{k}','.6g') for q in ['control','tagged','after']]+
          [tag('selected_contact/relative_change/'+k,'+.3%')])
    return table(['Rechallenge','Reference','Tagged','After washout','Change vs reference'],rows)

def sequence_table():
    keys=['total','alive','proxy','strict14','strict28','unique_pass','unique','reversals','strict_sham_14','strict_sham_28']
    return table(['Stage','Actions','Tested','Retained','Proxy','Strict at «report/protocol/wash_days» d','Strict at «report/protocol/later_days» d',
             'Distinct pass','Distinct tried','Order flips','Sham at «report/protocol/wash_days» d','Sham at «report/protocol/later_days» d'],
             [[q['stage'].capitalize(),tag(f'report/order_rows/{i}/length')]+
              [tag(f'report/order_rows/{i}/{k}') for k in keys] for i,q in enumerate(get('report')['order_rows'])])
def order_text():
    out=[]
    stages=get('selected_orders')['stages']['late']
    for k in stages['lengths']['2']['reversed_pairs']:
        j='order_window/main/bands/'+k
        out.append([k,ACTIONS[int(k[0])],ACTIONS[int(k[1])],tag(j+'/0','.6f'),tag(j+'/1','.6f'),
                    tag('order_window/pair_success/'+k)])
    return table(['Code','First','Second','Lower inclusive','Upper exclusive','Proxy reversals in '+tag('sensitivity/draws')+' draws'],out,'lllrrr')
def phases():
    s=[]
    for i,k in enumerate(['direct','receptors','function','bound_tau','ps_in','psd']):
        s.append([['Direct factor','Synaptic receptors','Total gain','Bound tau','Inner PS','Condensate'][i]]+
                 [tag(f'report/derived/{k}_contrasts/{j}','+.4f') for j in range(5)]+
                 [tag(f'selected_pause/loads/5.0/readouts/{k}/signed_area','.6g')])
    return table(['Readout']+['Day '+tag('memory/days/'+str(i)) for i in range(5)]+['Area'],s)

def robustness():
    obj=get('sensitivity')['tests']
    labels={**{f'C{q["id"]}':q["name"] for q in get('candidate')['rows']},
        'all_12':'All twelve jointly','late_reachable':'Late trigger reached','tag_and_recovery':'Both tag and washout criteria',
        'radius_only':'Radius-only divergence at '+tag('report/protocol/spatial_nM')+' nM','geometry_dual':'Weak contact and high E with geometry variation',
        'available_90d':'Survival through the pause readout','paired_receptor':'Opposite paired-day receptor contrast',
        'opposite_function':'Opposite gain on all sampled restart days','geometry_signature':'Receptor sign with input and geometry variation',
        'passive_deadline_before_loss':'Earlier passive commitment in the bisection scan',
        'clock_reversal':'Immune-first order at exactly '+tag('selected_orders/stages/late/hour','.1f')+' h','clock_both_failed':'Both orders fail at that time',
        'clock_both_saved':'Both pass at that time','clock_inverse':'Reverse direction at that time',
        'strict_reversal_14':'Immune first and strict recovery at «report/protocol/wash_days» d','strict_reversal_28':'Immune first and strict recovery at «report/protocol/later_days» d',
        'all_six':'All six post-washout tests','tag_and_six':'Tagged and all six post-washout tests'}
    rows=[]
    assert set(obj)==set(labels)
    for k,v in labels.items():
        head='sensitivity/tests/'+k+'/'
        rows.append([k if re.fullmatch('C[0-9]+',k) else '',v,tag(head+'pass_count'),tag(head+'n'),
            tag(head+'fraction','.1%'),tag(head+'interval/0','.1%')+' to '+tag(head+'interval/1','.1%')])
    return table(['ID','Outcome','Count','Runs','Fraction','Exact «report/protocol/interval|.0%» MC interval'],rows,'llrrrr')

def atlas():
    cards=[]
    for i,op in enumerate(get('theoretical_atlas')['tested']):
        q=lambda field,fmt='':tag(f'theoretical_atlas/tested/{i}/'+field,fmt)
        g=lambda field:tag(f'neptune/grammar/operations/{i}/'+field)
        rows=[]
        for j,t in enumerate(op['tests']):
            c='tests/'+str(j)+'/'
            rows.append([q(c+'assay'),q(c+'hour'),'`'+q(c+'observable')+'` ('+q(c+'unit')+')',
                  q(c+'off','.6g'),q(c+'on','.6g'),q(c+'difference','+.6g')])
        parts=['### '+q('name')+' · Tier 2','**'+q('classification')+'.** '+q('equation'),
          '**Physical interpretation.** '+q('chemistry')+' '+q('energy'),
          '**Location and possible organization.** '+q('locality')+' '+q('structure'),
          '**Known machinery to investigate first.** '+q('triage'),
          '**Necessity test.** '+g('screen_passes')+' of '+g('tested')+' coarse settings passed. At the selected extension setting, '+
          g('fitted/passed')+' of twelve tests passed. Removing only this term left '+q('after_removal')+' passing.',
          table(['Independent contrast','Hour','Readout (unit)','Off','On','On − off'],rows,'lrlrrr')]
        cards.append('\n\n'.join(parts))
    return '\n\n'.join(cards)

def parameters():
    definitions={'diff':'Effective cytosolic ATP diffusion','kd':'Half occupancy of nominal preparation',
      'poreG':'Excess cation leak per unit area','scramble':'Bidirectional lipid flux multiplier','flip':'Inward pump capacity multiplier',
      'shield':'Inhibitory recognition weight','tauGain':'Tau enhancement of extrasynaptic current','pvLoss':'PV vulnerability',
      'bioGain':'Stress multiplier','isoformA':'ATP11A weight in the two-component surrogate',
      'tauHours':'Tau transfer scale','tagHours':'Tag filtering scale','eatHours':'Time per unit drive'}
    rows=[]
    for name in get('neptune')['bounds']:
        values=[tag(f'report/reference/{name}','.6g'),tag(f'candidate/parameters/{name}','.6g')]
        bounds=[tag(f'neptune/bounds/{name}/{k}','.6g') for k in (0,1)]
        unit=SCHEMAS['P'][name]
        rows.append(['`'+name+'`',definitions[name],UNITS.get(unit,unit),*values,'–'.join(bounds)])
    return table(['Key','Meaning','Units','Reference','Selected','Search'],rows,'lllrrr')

def vectors():
    titles={'M':'Spine geometry','C':'External controls','S':'Slow states before warm-up',
            'D':'Fast drive before projection','F':'Fast initial state','L':'Integrated electrical transfer to the slow model'}
    parts=[]
    for key,label in titles.items():
        byunit=defaultdict(list)
        for k,unit in SCHEMAS[key].items():byunit[unit].append(k)
        rows=[]
        for unit,fields in byunit.items():
            entry=lambda k:'`'+k+'`'+(' = '+tag('report/vectors/'+key+'/'+k,'.8g') if key!='L' else '')
            for i in range(0,len(fields),5):rows.append([UNITS.get(unit,unit),', '.join(map(entry,fields[i:i+5]))])
        parts.append('### '+label+'\n\n'+table(['Unit','Field'+(' and initial value' if key!='L' else '')],rows,'ll'))
    return '\n\n'.join(parts)

def ledger():
    groups={
       'Balances.lean':'Transfers, reservoirs, pump and cable signs at an accounting step.',
       'Barrier.lean':'Signed walks with reflection and absorption, both threshold directions and the endpoint formula.',
       'Discrimination.lean':'Observation intervals, necessary and sufficient separation, postprocessing limits and sign margins.',
       'Limits.lean':'Retraced loops, monotone responses, passive lipid exchange, E/I and energy restrictions.',
       'Readout.lean':'Equal-input error bound, ordered interval, functional cutoff and partial identification of recovery.',
       'PulseOrder.lean':'Removing gaps orders residual burdens for any number of pools. Exact observation bounds, a common wash and the role of initial order.',
       'Residual.lean':'Exact feasibility of constant and declining capacity through interval observations, algebraic error margins and comparator sign.',
       'Return.lean':'Ordered, bracketed and equal-input returns with measurement error, plus failures when the acute input is underspecified.',
       'Rescue.lean':'Fixed basins, sustained retreat and a robust noncommuting witness on scaled progress.',
       'Transport.lean':'Passive flow signs, equivalent channel splits, source–sink ambiguity and logical necessity.'}
    blocks=[]
    for k,data in get('lean')['files'].items():
        blocks.append('**['+k+'](../formal/'+k+')** · '+tag(f'lean/files/{k}/count')+
           ' theorems. '+groups[k]+'\n\n'+', '.join('`'+v.split('.')[1]+'`' for v in data['names'])+'.')
    return '\n\n'.join(blocks)

def sweeps():
    return table(['Clock (h)','Aβ (nM)','Removed of '+tag('obstructions/timing/n'),'Maximum progress'],
        [[tag(f'obstructions/timing/sweeps/{j}/{k}','.6g') for k in ('hours','level_nM','loss','max_progress')]
         for j,m in enumerate(get('obstructions')['timing']['sweeps']) if m['level_nM']==50.])

def bath_tests():
    rows=[]
    for i,level in enumerate(get('report')['derived']['nominal_levels']):
        x=str(level)
        s=get('selected_pause')['loads'][x]
        base=f'selected_pause/loads/{x}/'
        vals=[tag('report/derived/nominal_levels/'+str(i),'.1f'),'Retained' if s['alive'] else 'Lost']
        if s['alive']:
            vals+=['—']+[tag(base+'readouts/'+key+'/difference','+.5f') for key in ['direct','receptors','function']]
        else:vals+=[tag(base+'death_day','.3f'),'—','—','—']
        rows.append(vals)
    return table(['Load (nM)','Fate','Loss day','Direct Δ','Receptors Δ','Gain Δ'],rows,'rlrrrr')

def swaps():
    rows=[]
    for group,title in [('tau','Tau distribution'),('scaffold','Scaffold only'),('actin','Actin only'),
                  ('receptors','Receptors and plasticity'),('metabolism','Metabolism'),('uptake_PV','Uptake and PV'),('recognition','Recognition')]:
        vals=[tag('separate/'+name+'/'+kind+'/'+group+'/0/2','+.5f')
            for name in ['selected','variant'] for kind in ['one_reset','attribution']]
        rows.append([title,*vals])
    return table(['Replaced at restart','Selected Δ','Contribution','Variant Δ','Contribution'],rows)

def crossings():
    rows=[]
    for i,k in enumerate(['0.1','0.05','0.025','0.01']):
        row=[tag('report/protocol/limits/'+str(i),'.1%')]
        for kind in ['memory','structural_fine']:
            q=kind+'/recovery/cutoffs/'+k+'/'
            row.append(tag(q+'last_failed/days','.5f')+' to '+tag(q+'first_pass/days','.5f'))
            row.append(LABELS[fetch(q+'first_pass/worst')])
        rows.append(row)
    return table(['Tolerance','Selected bracket (d)','Last limiting measure','Variant bracket (d)','Last limiting measure'],rows,'rllll')

def code():
    return '\n\n'.join('### '+heading+'\n\n```c\n'+tag('report/laws/'+name)+'```'
        for name,heading in [('common','Constitutive functions'),('fast','Electrical and chemical derivatives'),
                             ('slow','Slow contact map'),('step','Shared rates and soluble bath')])

def matched_contrasts():
    rows=[]
    for group,title in [('same_clock','One clock'),('same_rates','Same tau kinetics'),('slope_only','Only scaffold slope changed')]:
        for name,label in [('tau','Tau'),('scaffold','Scaffold')]:
            key=f'matched_readings/cases/{group}/{name}/restart_fine/scaffold/'
            rows.append([title,label]+[tag(key+v,'+.6f') for v in ['control','one_reset/tau','one_reset/scaffold']])
    return table(['Comparison','Exclusive reset','Unchanged','Tau restored','Scaffold restored'],rows,'llrrr')

def score_table():
    names={'tau':'Immediate tau','same_time':'Immediate pair','single':'Flexible single','pair':'Flexible pair'}
    rows=[]
    for n in ('2','3'):
        for code,title in names.items():
            key='two_readings/plans/'+n+'_'+code+'/'
            add=lambda k,f='':tag(key+k,f)
            labels=['weight_tau','weight_other']
            row=[n,title,'—' if code=='tau' else add('other'),
               ', '.join(add(r,'.4f') for r in labels),
               ', '.join(add('thresholds/'+str(i),'.6f') for i in range(int(n)-1))]
            row+=[add(k,'0.2%') for k in ['training/balanced','holdout/balanced','holdout/robust']]
            rows.append(row)
    return table(['Classes','Design','Other reading','Weights','Cuts','Train','New design','Under error'],rows,'clllllrr')

def protocol_table():
    rows=[]
    for k,label in [('pulse','Original exposure'),('short','Lower, same time'),('equal_nominal','Equal nM × h'),
                ('equal_occupancy','Equal occupied hours'),('psd','Scaffold design'),('viability','Gain design')]:
        def metric(name,g='tau',fmt='.4f'):
            return tag('redesign/challenge/same_rates/'+g+'/'+k+'/refined/'+name,fmt)
        rows.append([label,metric('level',fmt='.1f'),metric('h',fmt='.2f'),metric('occupied_h',fmt='.3f')]+
            [metric(n,g) for n in ['psd','viability'] for g in ['tau','scaffold']])
    return table(['Exposure','nM','Hours','Occupancy integral (h)','PSD · T','PSD · S','Gain · T','Gain · S'],rows)

TABLES=dict(matched_contrasts=matched_contrasts,score_table=score_table,protocol_table=protocol_table,swaps=swaps,crossings=crossings,benchmarks=criteria,thresholds=thresholds,probe=probe,orders=sequence_table,order_bands=order_text,
    restart_values=phases,sensitivity=robustness,atlas=atlas,parameters=parameters,vectors=vectors,
    ledger=ledger,clock=sweeps,loads=bath_tests,program=code)
DOCS=['MANUSCRIPT','PLAIN_ENGLISH_GUIDE','MODEL_EQUATIONS','ACTIVITY_LINKAGE','RETURN_TESTS','ENERGY_AUDIT','PULSE_ORDER']
def article(name):
    template=(ROOT/'src/text'/(name+'.in')).read_text()
    template=re.sub(r'^@@([a-z_]+)@@$',lambda m:TABLES[m[1]](),template,flags=re.M)
    refs=[]
    # Absolute character offsets make exact re-checking independent of line breaks.
    parts=[];pos=0;offset=0
    for hit in re.finditer(r'«([^«»\n]+)»',template):
        gap=template[pos:hit.start()]
        parts.append(gap);offset+=len(gap)
        path,_,fmt=hit[1].partition('|')
        val=fetch(path)
        assert not isinstance(val,(dict,list)),(name,path)
        rendered=format(val,fmt)
        refs.append([offset,offset+len(rendered),path,fmt])
        parts.append(rendered);offset+=len(rendered);pos=hit.end()
    parts.append(template[pos:])
    result=''.join(parts)
    assert '«' not in result and '»' not in result and '@@' not in result
    return result,refs

def main():
    report=report_data()
    write('report',report)
    get.cache_clear()
    ledger={}
    for name in DOCS:
        content,refs=article(name)
        publish(ROOT/'paper'/(name+'.md'),content)
        ledger[name]=dict(count=len(refs),spans=refs,sha256=sha256(content.encode()).hexdigest())
        print(name,len(content),'characters',len(refs),'bound values')
    write('claims',dict(tier=2,offsets='Unicode characters, end exclusive, JSON path, format',papers=ledger))
    budget()

if __name__=='__main__':main()
