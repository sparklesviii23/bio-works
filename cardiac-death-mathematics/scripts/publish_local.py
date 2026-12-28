"""Generate local manuscript sources, talk, and numeric provenance. No network activity."""
from pathlib import Path
import json,csv,re,hashlib
R=Path(__file__).resolve().parents[1]
def js(p):return json.loads((R/p).read_text())
def table(p):return list(csv.DictReader((R/p).open()))
def out(p,rows):
    with (R/p).open('w',newline='') as f:
        w=csv.DictWriter(f,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
def pct(v,d=1):return f'{100*v:.{d}f}'+r'\%'
def num(v,d=3):return f'{v:.{d}f}'
def span(x,f=num):return ' to '.join(f(t) for t in x)
def ci(x,f=num):return f(x[0])+' ('+span(x[1:],f)+')'
def boot(x,d=3):return ci([x['estimate'],*x['percentile95']],lambda y:num(y,d))
def both(x):return f"{x['k']}/{x['n']}"
def pp(x):return num(100*x,2)
values={};sources={}
def add(src,**kw):
    assert not (set(kw)&set(values))
    values.update({k:str(v) for k,v in kw.items()});sources.update(dict.fromkeys(kw,src))
m=js('statistical_analysis/music.json'); a=js('statistical_analysis/aggregates.json')
i=js('results/independent.json'); x=js('epidemiology/inputs.json');p=x['PROFID']
flow=m['flow']; mb=m['36m']['bootstrap']
rows=[]
for g,title in zip(['H','L','36_49','ge50'],[r'$\le35\%$',r'$>35\%$',r'\quad 36--49\%',r'\quad $\ge50\%$']):
    line=m['full_followup'][g]
    rows.append(' & '.join([title,str(line['n']),str(line['scd'])]+[pct(m[t]['groups'][g]['CIF_scd'],2) for t in ['12m','36m']])+r'\\')
add('statistical_analysis/music.json',mrows='\n'.join(rows),mpeople=flow['people'],mscd=flow['scd'],mmiss=flow['missing_EF'],mdays=int(flow['days_median']),
    m12=ci(m['12m']['bootstrap']['share_L'],pct),m36=ci(mb['share_L'],pct),boots=m['bootstrap']['B'],equal=ci(mb['share_equal'],pct),comp=ci(mb['composition_delta'],pp),
    cf=pp(m['decomposition']['composition_first'][0]),cl=pp(m['decomposition']['composition_second'][0]),ca=pp(m['decomposition']['composition_average'][0]),ra=pp(m['decomposition']['risk_average'][0]),
    nd=flow['no_prior_device'],ndknown=flow['no_device_with_ef'],nds=pct(m['36m']['no_prior_device']['share_L']),mknown=flow['analysed'])
for t in ('12','36'):
    audit=js('results/zenodo_music_audit.json')[t+'m'];c=audit['counts']
    L,H,U=c['L'],c['H'],c['U']
    from fractions import Fraction
    ext=list(map(Fraction,audit['full_992_unrestricted_completion']))
    add('results/zenodo_music_audit.json',**{'tup'+t:str((L['S'],H['S'],L['C'],H['C'],U['C'])),'exact'+t:span(ext,lambda v:pct(float(v),2)),'max'+t:pct(float(ext[1]))})
    z=i['profid'][t]
    add('results/independent.json',**{'p'+t:pct(z['standardized']),'rr'+t:num(z['ratio'],2),'box'+t:span(z['marginal_box'],pct)})
    for g in 'HL':
        add('epidemiology/inputs.json',**{g.lower()+t:ci(p['cif_percent_with_CI']['phase1'][t][g],lambda y:num(y,2))+r'\%'})
for key,j in [('aric','ARIC'),('chs','CHS')]:
    v=x['community_echo'][j]
    add('epidemiology/inputs.json',**{key:f'{v[2]}/{v[1]}',key[:2]+'y':v[-1]})
for key,j in [('or','Oregon'),('fi','Fingesture')]:
    d=x['cases'][j];u=d['bins'][0]/d['measured'];q=d['measured']/d['n']
    w=i['oregon' if key=='or' else 'finland']
    def joint(v,r):return 1-q*v-(1-q)*r*v/(1-v+r*v)
    add('epidemiology/inputs.json',**{key+'flow':f"{d['measured']}/{d['n']}",key+'bin':' and '.join(map(str,d['bins'][1:])),
        key+'joint':span([joint(min(1,u/.95),2),joint(max(0,(u-.05)/.95),.5)],pct)})
    add('results/independent.json',**{key+'need':f"{w['missing_above_min']}/{w['missing']}",key+'5':w['robust_if_five_errors'],key+'bounds':span(w['above'],pct)})
    add('statistical_analysis/aggregates.json',**{key+'odds':num(a['cases'][j]['odds_tipping'],2)})
H,L=(p['phase1'][k] for k in 'HL')
add('epidemiology/inputs.json',ordate=x['cases']['Oregon']['date_known'],orrecent=x['cases']['Oregon']['within_2y'],
 hraw=f'{H[1]}/{H[0]}',lraw=f'{L[1]}/{L[0]}',hf=H[2],lf=L[2],pfrac=f'{L[1]}/{H[1]+L[1]}',
 ch=ci(p['c36_summary_and_PI']['H'][0]),clow=ci(p['c36_summary_and_PI']['L'][0]),rfh=ci(p['c36_summary_and_PI']['H'][2]),rfl=ci(p['c36_summary_and_PI']['L'][2]),oe=ci(p['OE36_summary_and_PI']['L'][2]))
add('results/independent.json',crudeRR=num(i['profid']['crude']['rr'],4),pcrude=pct(i['profid']['crude']['share'],2),retain=num(i['profid']['36']['low_risk_stratum_relative_retention_at_tie']),
 dl=ci([i['dl']['estimate'],*i['dl']['interval']],pct),i2=pct(i['dl']['I2']),ppv=pct(i['PPV'],3),ppv99=pct(.9*54/(.9*54+.01*99946),3))
def render():
    ledger=[];scan=[]
    for short,target in [('A','manuscripts/paper_A_lvef_mathematics.tex'),('B','manuscripts/paper_B_brugada_identifiability.tex'),('talk','presentation/ten_minutes.tex')]:
        path=R/'scripts/templates'/f'{short}.tex'
        if not path.exists():continue
        txt=((path.parent/'common.tex').read_text() if short!='talk' else '')+path.read_text()
        def replace(m):
            key=m[1];loc=txt[:m.start()].count('\n')+1
            assert (R/sources[key]).is_file()
            ledger.append(dict(id=short+'-'+key,template=str(path.relative_to(R)),combined_line=loc,slot=key,value=values[key],source=sources[key],render='scripts/publish_local.py',source_sha256=hashlib.sha256((R/sources[key]).read_bytes()).hexdigest()))
            return values[key]
        body=re.sub(r'@(\w+)@',replace,txt)
        assert not re.search(r'@\w+@',body)
        (R/target).write_text(body)
        for ln,line in enumerate(body.splitlines(),1):
            for idx,token in enumerate(re.findall(r'(?<![A-Za-z])[-+]?\d+(?:\.\d+)?(?:/\d+)?(?:\\%)?|\$[^$]+\$|\\(?:frac|le|ge|sum|int|tag|includegraphics|pmid|doi)\b',line)):
                scan.append(dict(id=f'{short}-{ln}-{idx}',file=target,line=ln,token=token,scope='text/equation/source inventory',text=line[:220]))
    out('results/numerical_claims_audit.csv',ledger);out('results/token_inventory.csv',scan)
f='literature/brs/intervals.csv'
vv={r['claim']:r for r in table(f)}
for k,v in vv.items():
    add(f,**{k:both(v)})
    if v['wilson95_low']:add(f,**{k+'ci':span(map(float,[v['wilson95_low'],v['wilson95_high']]),pct)})
n0,k0,n1,k1=(int(vv[i][col]) for i in ('M1','M2') for col in ('n','k'))
assert n0==n1
add(f,gains=f'{max(0,k1-k0)} or {min(k1,n0-k0)}')
add(f,episodes=vv['V6']['n'],spont=vv['V7']['k'])
f='literature/brs/evidence.psv'
ev={r['id']:r['endpoint_and_result'] for r in csv.DictReader((R/f).open(),delimiter='|')}
add(f,brave=re.search(r'Cox HR ([\d.]+ \([^)]+\))',ev['B25'])[1].replace('–','--'),collagen=re.search(r'OR ([\d.]+)',ev['H15'])[1])
f='literature/brs/flow.json';add(f,studies=js(f)['matrix'])
f='literature/brs/paired_moments.csv'; row=next(r for r in table(f) if r['group']=='change' and r['source']=='Table 2 total')
add(f,pairedn=row['n'],at=row['AT'],rt=row['RT'],rar=num(float(row['r_AT_ARI'])),rat=num(float(row['r_AT_RT'])),rbox=span([float(row['rounding_min']),float(row['rounding_max'])],lambda y:num(y,5)))
f='literature/brs/paired_intervals.csv'; z=next(r for r in table(f) if r['measure']=='ARI' and r['source']=='Table 2 total')
add(f,ari=ci([float(z[k]) for k in ['mean_change_ms','lower','upper']],lambda x:num(x,1)))
f='results/zenodo_counts.json';z=js(f)
add(f,zn=z['upper_rows'],hidden=z['upper_hidden'],lower=z['lower_rr'],disagree=z['id_mismatch'],train=z['train_n'],test=z['test_n'])
f='results/zenodo_analysis.json';z=js(f);e=z['heldout_ST_V1_minus_V3_workbook_units']
add(f,bn=z['bootstrap_n'],cells=z['checks']['QT']['cells'],delta=boot(e['QTogether_minus_Q'],5),
    **{k:num(e[label]['mae']['estimate'],5) for k,label in zip(['meanerr','qerr','botherr'],['mean','Q','QTogether'])})
f='results/zenodo_serial.json';z=js(f);wf=z['flow'];st=z['results'];test=st['heldout_st80']
add(f,records=wf['rows'],people=wf['nominal_people'],days=wf['distinct_person_days'],single=wf['one_day_people'],pairs=wf['paired_people'],lag=int(st['lag_days_quartiles'][1]),badq=wf['nonpositive_qrs'],qpairs=st['qrs']['n'],stcorr=boot(st['st80']['r']),qcorr=boot(st['qrs']['r']),change=boot(st['change_association']['r']),stest=test['test'],strain=test['train'],carry=num(test['persistence']['estimate'],5),base=num(test['mean_baseline']['estimate'],5),sdiff=boot(test['delta'],5))
f='results/zenodo_huca.json';h=js(f);u=h['primary_80ms'];j=h['decomposition']
add(f,hn=h['paired_people'],unique=h['unique_dat_files'],deaths=h['untimed_sudden_death_flags'],code=h['v1_code_counts'][2],assign=h['code2_binary_completions']['count'],hfirst=boot(u['v1']),hlast=boot(u['v2']),hdiff=boot(u['v2_minus_v1']),hzero=boot(h['diagnosis_in_current_zero']),dedup=boot(h['one_per_signal']['v2_minus_v1']),sizes=', '.join(map(str,j['sizes'].values())),aucs=', '.join(num(j[key]['estimate']) for key in ['AB','AC','BC']),range=span(h['code2_binary_completions']['v2_minus_v1_range']),moved=h['diagnosis_v1_v2']['n01'])
f='results/simulation.json';s=js(f);tr=s['trials']
add(f,mesh=num(max(v['train_test'] for v in s['errors'].values())),acc=pct(tr['local']['accuracy'],2),weak=pct(tr['strength']['accuracy'],2),conf=pct(tr['strength']['wrong_confident'],2),cover=pct(tr['strength']['coverage95'],2))
f='results/adequacy.json';o=js(f)['variable']['omitted'];add(f,omit=f"{o['wrong_accepted']}/{o['n']}")
f='results/challenge.json';s=js(f);add(f,gap=num(s['total']['distance_ms']),totalerr=pct(s['total']['coarse_rule_error']),localerr=pct(s['local']['coarse_rule_error'],3))
f='results/brugada_panel_analysis.json';bp=js(f)
bp11={r['feature']:r for r in bp['b11_variance_decomposition']}
bp12={r['feature']:r for r in bp['b12_four_day_delta4']}
bp13={(r['fA'],r['fR']):r for r in bp['b13_bivariate_cross_visit']}
def bci(x,d=3):return ci([x['estimate'],*x['ci95']],lambda y:num(y,d))
add(f,pn4=bp['counts']['people_ge4_days'],
    pqrsicc=bci(bp11['qrs_mean']['icc']),psticc=bci(bp11['st80_v1v3']['icc']),
    pqrsd4=bci(bp12['qrs_mean']['norm_delta4']),pqrswin=num(bp12['qrs_mean']['winsor5_norm_delta4']),
    ptampd4=bci(bp12['tamp_v1v3']['norm_delta4']),pjtd4=bci(bp12['jt_mean']['norm_delta4']),
    pstd4=bci(bp12['st80_v1v3']['norm_delta4']),
    pqjrlat=bci(bp13[('qrs_mean','jt_mean')]['r_lat']),
    pqjorth=bci(bp13[('qrs_mean','jt_mean')]['orth']),
    pqjhr=num(bp13[('qrs_mean','jt_mean')]['hr_adjusted']['orth']),
    pqsrlat=bci(bp13[('qrs_mean','st80_v1v3')]['r_lat']),
    pqsorth=bci(bp13[('qrs_mean','st80_v1v3')]['orth']),
    pqscar=bci(bp13[('qrs_mean','st80_v1v3')]['cAR_cross']),
    pqqrlat=bci(bp13[('qrs_mean','qtc')]['r_lat']),
    pqtrorth=bci(bp13[('qrs_mean','tamp_v1v3')]['orth']))
f='results/brugada_mixing_analysis.json';bm=js(f)
bmh={r['feature']:r for r in bm['human_b16a_hr_perturbation']['features']}
bm6={(r['fA'],r['fR']):r for r in bm['human_b15_h6']}
bmp={r['n']:r for r in bm['synthetic_benchmark']['power_curve']}
bms={r['n']:r for r in bm['synthetic_benchmark']['b16b_slope_recovery']}
add(f,hrjt=bci(bmh['jt_mean']['slope_per_bpm']),hrjtr=bci(bmh['jt_mean']['within_r']),
    hrqrs=bci(bmh['qrs_mean']['slope_per_bpm']),hrratio=num(bm['human_b16a_hr_perturbation']['implied_qrs_to_jt_crosstalk_ratio']),
    h6qj=bci(bm6[('qrs_mean','jt_mean')]['lambda_min']),h6qjp=num(bm6[('qrs_mean','jt_mean')]['p_boot_pos'],2),
    h6qt=bci(bm6[('qrs_mean','tamp_v1v3')]['lambda_min']),h6qtp=num(bm6[('qrs_mean','tamp_v1v3')]['p_boot_pos'],2),
    h6qs=bci(bm6[('qrs_mean','st80_v1v3')]['lambda_min']),
    spow60=pct(bmp[60]['coex_power_alpha05'],0),spow150=pct(bmp[150]['coex_power_alpha05'],0),
    serr60=num(bms[60]['median_crosstalk_abs_err']),serr1200=num(bms[1200]['median_crosstalk_abs_err']))
if __name__=='__main__':render()
