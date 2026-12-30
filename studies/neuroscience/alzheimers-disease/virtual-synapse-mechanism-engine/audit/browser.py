"""Strictly offline browser and electrical checks. No external page requests."""
from pathlib import Path
import contextlib,os,shutil
import json
from playwright.sync_api import sync_playwright
from src.io import ROOT,read,basic
from src.schema import S
from src.view import render

APP=ROOT/'interactive/virtual_brain_slice.html'

@contextlib.contextmanager
def local_browser():
    chrome=os.environ.get('CHROME') or next((p for p in [
        '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
        shutil.which('chromium'),shutil.which('google-chrome'),shutil.which('chromium-browser')]
        if p and Path(p).exists()),None)
    with sync_playwright() as pw:
        browser=pw.chromium.launch(headless=True,executable_path=chrome,args=[
            '--disable-background-networking','--disable-sync','--disable-component-update',
            '--disable-breakpad','--disable-extensions','--disable-gpu-shader-disk-cache',
            '--disk-cache-size=1','--media-cache-size=1','--no-default-browser-check'])
        try:yield browser
        finally:browser.close()

def load(browser,w=1400,h=1024,still=True):
    context=browser.new_context(viewport=dict(width=w,height=h),device_scale_factor=1,offline=True,
                      reduced_motion='reduce' if still else 'no-preference')
    page=context.new_page()
    errors=[]
    page.on('pageerror',lambda e: errors.append(str(e)))
    page.on('request',lambda r: errors.append(r.url) if not r.url.startswith('file:') else None)
    page.goto(APP.as_uri())
    page.wait_for_timeout(175)
    assert not errors,errors[:2]
    page.locator('#loading').wait_for(state='hidden',timeout=8000)
    assert page.evaluate('!!window.sliceLab && !!sliceLab.current()')
    return page,errors

def crosscheck(page):
    import numpy as np
    from src.engine import run,controls,neighbors,contact,defaults
    from src.pause import schedule
    from src.locked import selected
    from src.experiments import stage_states,ACTIONS
    from src.neptune_discovery import OPS
    p=selected()
    # Independent host-side protocol definitions. Compare the complete
    # native state at each endpoint to the arrays in the offline document.
    m=contact()[None]
    base=run(m,p=p,hours=0)
    def single(load,h,dt=.05,init=base,**kwargs):return run(m,controls(load,**kwargs),p,h,dt,init)
    ref={}
    ref['wash']=single(0,336,.025,single(50.,24.,.01))
    ref['dual']=single(50.,72.)
    ref['fast']=single(0,.60,.001,single(50.,.10,.0005))
    ref['health']=single(0.,12.,.05,single(0.,.5,.005,
          single(0.,1/12,.0005,single(0.,1/3,.002),induce=20.)))
    slim=contact(radius=.019,length=.85)[None]
    ref['energy']=run(slim,controls(),p,336.,.05,run(slim,controls(200.),p,240.))
    pair=np.stack([contact(radius=r,length=.85) for r in (.019,.075)])
    ref['pair']=run(pair,controls(7.),p,1080.)
    ref['pause']=schedule(p,5.)['s'][-1]
    ref['loss']=schedule(p,10.,neighbors(),grid=np.arange(-28.,146.1,.5))['s'][-1]
    state=stage_states(p)[1]['late']
    for order,label in [([7,4],'rescue'),([4,7],'reverse')]:
        y=state.copy()
        for event in order:y=single(50.,24.,init=y,action=ACTIONS[event])
        ref[label]=single(0.,672.,init=y)
    for k in OPS:
        from src.engine import P
        q=p.copy()
        q[P[k]]=1.
        ref[k]=run(m,controls(50.),q,72.)
    ref['original']=run(m,controls(50.),defaults(),72.)
    alt_mob=p.copy()
    alt_mob[P['diff']]=read('coherence')['chosen']
    ref['mobility']=run(m,controls(50.),alt_mob,72.)
    from src.structural_challenge import setup
    context,alt=setup(read('structural_fine')['selected']['coeff'])
    with context:
        ref['alternate']=run(m,controls(50.),alt,72.)
        ref['alt_pause']=schedule(alt,5.)['s'][-1]
    values=page.evaluate("""(ops)=>{
      const result={}
      for(const id of ['wash','health','fast','dual','pair','energy','pause','loss','rescue']){
        const m=sliceLab.solveNow(sliceLab.baseConfig(id)),v=m.rows.at(-1)
        result[id]=Array.from(v.x)
        if(id==='rescue')result.reverse=Array.from(v.other)
      }
      for(const k of ops){
        const r=sliceLab.solveNow({...sliceLab.baseConfig('dual'),toggles:[k]})
        result[k]=Array.from(r.rows.at(-1).x)
      }
      result.mobility=Array.from(sliceLab.solveNow({...sliceLab.baseConfig('dual'),mobility:true}).rows.at(-1).x)
      result.original=Array.from(sliceLab.solveNow({...sliceLab.baseConfig('dual'),baseline:true}).rows.at(-1).x)
      result.alternate=Array.from(sliceLab.solveNow({...sliceLab.baseConfig('dual'),scaffold:true}).rows.at(-1).x)
      result.alt_pause=Array.from(sliceLab.solveNow({...sliceLab.baseConfig('pause'),scaffold:true}).rows.at(-1).x)
      return result
    }""",list(OPS))
    worst={}
    for k,data in ref.items():
        error=abs(data.ravel()-np.asarray(values[k]))
        worst[k]=float(error.max())
        assert worst[k]<2.e-8,(k,worst[k],int(error.argmax()))
    from .probe import points,check_wave
    forced=list(points())
    arr=json.loads(json.dumps(forced,default=basic))
    test=page.evaluate('a=>a.map(x=>sliceLab.electricalProbe(...x))',arr)
    errors=check_wave(forced,test)
    for k,limit in dict(v=.025,dend=.025,pv=.025,c=.00005,nano=.003,charge=1.e-10).items():
        assert errors[k]<limit,(k,errors[k])
    return dict(max_endpoint_error=max(worst.values()),cases=len(worst),
            probes=len(forced),electrical=errors)

def interact(page,issues):
    from playwright.sync_api import expect
    def choose(key):
        page.locator('[data-id="'+key+'"]').click()
        page.locator('#loading').wait_for(state='hidden')
        page.wait_for_timeout(90)
        assert page.evaluate('sliceLab.current().cfg.id')==key
    for key in ['health','fast','pause','loss','dual','energy','pair','wash','rescue']:
        choose(key)
        page.locator('#jump').click()
        page.wait_for_timeout(90)
        assert page.evaluate('sliceLab.index()')>0
        if key in ['loss','pair']:
            page.locator('#focus').select_option('1')
            assert page.evaluate('sliceLab.current().idx')==1
        if key=='rescue':
            expect(page.locator('#ro')).to_have_text('Lost')
            page.locator('#otherArm').click()
            expect(page.locator('#vProgress')).to_have_text('Lost')
            page.locator('#mainArm').click()
            expect(page.locator('#vProgress')).not_to_have_text('Lost')
    page.locator('#probe').select_option('single')
    page.locator('#labels').click()
    page.locator('#openGuide').click()
    assert page.locator('#guide').is_visible()
    page.keyboard.press('Escape')
    page.locator('#regime').select_option('structure')
    page.locator('#loading').wait_for(state='hidden')
    assert page.evaluate('sliceLab.current().cfg.scaffold')
    page.locator('#regime').select_option('initial')
    page.locator('#loading').wait_for(state='hidden')
    assert page.evaluate('sliceLab.current().cfg.baseline')
    page.locator('#reset').click()
    page.locator('#loading').wait_for(state='hidden')
    page.locator('#speed').select_option('4')
    page.locator('#again').click()
    page.wait_for_timeout(350)
    assert page.evaluate('sliceLab.index()')>0
    page.locator('#play').click()
    for k in ['level','radius','reserve','gaba']:
        page.locator('#'+k).focus()
        page.keyboard.press('ArrowRight')
        page.wait_for_timeout(135)
        page.locator('#loading').wait_for(state='hidden')
        assert page.evaluate('k=>sliceLab.current().cfg[k]!==sliceLab.baseConfig("rescue")[k]',k)
    for b in page.locator('#toggles button').all():
        b.click()
        page.locator('#loading').wait_for(state='hidden')
    assert page.evaluate('sliceLab.current().cfg.toggles.length')==6
    choose('wash')
    for w in [1536,1280,1024,920,768,390,360,320]:
        page.set_viewport_size(dict(width=w,height=880))
        page.wait_for_timeout(60)
        assert page.evaluate('document.documentElement.scrollWidth<=innerWidth'),w
        assert page.evaluate('[...document.querySelectorAll("canvas")].every(c=>c.width>1&&c.height>1)')
    assert not issues,issues[:3]

def paired_experiment(page):
    import numpy as np
    from src.matched_readings import configuration,AXES
    from src.engine import run,controls,S
    from playwright.sync_api import expect
    cases=read('matched_readings')['cases']['same_rates']
    protocols=[(50,24,False),(10,120,True),(10,168,True),(10,240,True),(2,336,True),
               (24,125,False),(60,336,False),(0,72,True),(15,96,True)]
    screen=page.evaluate('q=>q.map(v=>sliceLab.compareInputs(...v))',protocols)
    worst=0.
    for i,k in enumerate(['tau','scaffold']):
        context,p=configuration(np.array([cases[k]['axes'][key] for key in AXES]))
        with context:
            ref=run(p=p,hours=0.)
            for (load,h,timed),arms in zip(protocols,screen):
                row=arms[i]
                y=run(p=p,u=controls(load),hours=h,dt=.025,initial=ref)[0]
                b=(run(p=p,hours=h,dt=.025,initial=ref) if timed else ref)[0]
                assert row['lost']==bool(y[S['lost']])
                if row['lost']:
                    worst=max(worst,abs(row['when']-y[S['death']]))
                    continue
                q=[y[S[l]]/b[S[l]] for l in ['tauBound','psd','syn','viability']]
                q.extend([y[S['outer']],y[S['comp']],q[0]-q[1]])
                worst=max(worst,float(np.max(abs(np.asarray(q)-row['values']))))
    assert worst<2.e-8
    for j in (2,1,3,0):
        page.locator('#trialButtons button').nth(j).click()
        for i,k in enumerate(('a','b')):
            for m in range(7):
                expect(page.locator('#'+k+'Val'+str(m))).to_have_text(format(screen[j][i]['values'][m],'.4f'))
        assert page.locator('#timed').is_checked()==protocols[j][2]
    for width in [1380,920,768,390,320]:
        page.set_viewport_size(dict(width=width,height=870))
        assert page.evaluate('document.documentElement.scrollWidth<=innerWidth')
        assert page.evaluate("""['identify','cutTable','separation'].every(id=>{const el=document.getElementById(id);return el.scrollWidth<=el.clientWidth+1})""")
    return dict(paired_inputs=len(protocols),paired_cases=len(protocols)*2,paired_max_error=worst)

def drive_experiment(page):
    from playwright.sync_api import expect
    import numpy as np
    d=read('spiking')
    scheme=d['protocol']
    labels=['healthy','exposed','PV_both','PV_sodium','PV_inhibition']
    inputs=[(7,16),(0,0),(7,0),(4,9),(16,24),(12,4),(9,17),(8,20),(6,15),(10,22)]
    cases=[(e,pv,'none') for e,pv in inputs]+[(7,16,k) for k in ('sodium','gaba','both')]
    tests=page.evaluate("""q=>q.map(item=>sliceLab.evokedInputs(...item).map(x=>[x.e,x.pv]))""",cases)
    error=0.
    for i,((e,pv,name),val) in enumerate(zip(cases,tests)):
        loc=scheme['e'].index(e)*len(scheme['pv'])+scheme['pv'].index(pv)
        j={'none':1,'both':2,'sodium':3,'gaba':4}[name]
        for branch,k in zip(val,[0,j]):
            for spikes,field in zip(branch,['e','pv']):
                count=d['grid'][loc][field][k]
                assert len(spikes)==count,(e,pv,name,k,spikes,count)
                if (e,pv)==(7,16):
                    target=d['focal'][labels[k]]['exc' if field=='e' else 'pv']
                    error=max(error,max(abs(np.array(spikes)-target),default=0.))
    assert error<.002,error
    page.set_viewport_size(dict(width=1240,height=860))
    page.locator('[data-id="dual"]').click()
    page.locator('#testDrive').click()
    expect(page.locator('#n_e1')).to_have_text('5')
    page.locator('#fixPV').select_option('sodium')
    expect(page.locator('#n_e1')).to_have_text('1')
    page.locator('#fixPV').select_option('gaba')
    expect(page.locator('#n_e1')).to_have_text('5')
    page.locator('#drivePV').fill('0')
    expect(page.locator('#n_e0')).to_have_text('5')
    page.locator('#driveReset').click()
    expect(page.locator('#n_pv0')).to_have_text('16')
    for w in [1536,940,530,390,360,320]:
        page.set_viewport_size(dict(width=w,height=880))
        assert page.evaluate('document.documentElement.scrollWidth<=innerWidth'),w
        assert page.evaluate("""['evoked','driveStatus'].every(k=>{const el=document.getElementById(k);return el.scrollWidth<=el.clientWidth+1})"""),w
    return dict(evoked_forcings=len(cases),evoked_arm_comparisons=len(cases)*2,
                max_interpolated_crossing_mismatch_ms=error)

def return_experiment(page):
    from playwright.sync_api import expect
    import numpy as np
    from src.engine import P,S,run,controls
    from src.locked import selected
    from src.residual_bounds import experiment
    page.set_viewport_size(dict(width=1260,height=900))
    page.locator('#regime').select_option('locked')
    page.locator('#loading').wait_for(state='hidden')
    page.locator('[data-id="pause"]').click()
    page.locator('#loading').wait_for(state='hidden')
    page.locator('#jump').click()
    expect(page.locator('#comparison')).to_contain_text('continued pause')
    target=experiment(selected(),5.,.08)[2]
    pause=page.evaluate("""days=>days.map(t=>{
      const v=sliceLab.current(),r=v.rows.find(r=>Math.abs(r.clock/24-90-t)<1.e-6)
      const b=r.b||r.a
      return [b[S_direct],b[S_syn]/v.base[S_syn],b[S_viability]/r.pre,b[S_occ]]
    })""",read('residual_bounds')['protocol']['days'])
    pause_diff=np.max(abs(np.asarray(pause)-target[:,:4]))
    assert pause_diff<1.e-8
    page.locator('#testReturn').click()
    expect(page.locator('#gB')).to_have_text('95.88%')
    worst=0.;charge=0.
    for source,minutes,match in [('crossing',10,None),('ordinal_challenge',120,360)]:
        datum=read(source)['selected']
        res=page.evaluate('q=>sliceLab.returnReadings(...q)',[minutes,14,match])
        assert res['exact']==(match is None)
        for label,key,i in [('first','early',1),('second','matched' if match is None else 'late',3)]:
            gap=np.max(abs(np.array([res[label][k] for k in ['o','g','direct']])-datum[key][:3]))
            worst=max(gap,worst)
            charge=max(charge,abs(res[label]['q']-datum['electrical']['Radau_carry']['relative'][i][0]))
        if match is None:assert abs(res['t']-60*datum['crossing_min'])<1e-7
    assert worst<2.e-8 and charge<.00005,(worst,charge)
    page.locator('#repeatSix').click()
    expect(page.locator('#returnVerdict')).to_contain_text('both rose')
    page.locator('#returnError').fill('10')
    expect(page.locator('#returnVerdict')).to_contain_text('do not rule out')
    page.locator('#earlyMinute').fill('10')
    page.locator('#lateDay').fill('5')
    page.locator('#matchBinding').click()
    expect(page.locator('#oDelta')).to_have_text('0.00 pp')
    page.locator('#repeatSec').fill('0')
    expect(page.locator('#pulseTxt')).to_have_text('0.0 s')
    page.locator('#returnReset').click()
    expect(page.locator('#qDelta')).to_have_text('+19.60 pp')
    page.locator('#regime').select_option('mobility')
    page.locator('#loading').wait_for(state='hidden')
    assert page.evaluate('sliceLab.current().cfg.mobility')
    for w in [1400,940,768,530,390,360,320]:
        page.set_viewport_size(dict(width=w,height=880))
        assert page.evaluate('document.documentElement.scrollWidth<=innerWidth'),w
        assert page.evaluate("""['returnTest','returnVerdict','returnTable'].every(k=>{
             const el=document.getElementById(k);return el.scrollWidth<=el.clientWidth+1})"""),w
    return dict(continued_pause_error=pause_diff,return_max_error=worst,
                charge_fraction_max_error=charge,return_conditions=2)

def pulse_experiment(page):
    from playwright.sync_api import expect
    import numpy as np
    page.set_viewport_size(dict(width=1360,height=920))
    page.locator('#pulseTest summary').click()
    expect(page.locator('#pgD')).to_have_text('+8.74 pp')
    a=read('pulse_order')['variants']
    b=read('optical_bridge')['variants']
    worst=0.;charge=0.;samples=0
    for model in ['reference','off_only','single','within','outside','adjusted']:
        for control,small in [('compact',False),('compact',True)]+(
                    [('reverse',False),('repeat',False)] if model in ['reference','off_only'] else []):
            z=page.evaluate('q=>sliceLab.pulses(...q)',[model,control,small,3])
            if model in ['reference','off_only']:
                target=a['reference' if model=='reference' else 'optical']
                record=target['small' if small else 'main' if control=='compact' else control]
                answer=[record[k][2][:3] for k in ('first','second')]
            else:
                record=b[model]['eight' if small else 'main']
                answer=[[record[k][field] for field in ('gain','bound','relative_syn')]
                    for k in ('first','second')]
            ref=record['electrical']['Radau_carry']['relative']
            for j,arm in enumerate(z['arms']):
                worst=max(worst,max(abs(val-arm[key]) for val,key in zip(answer[j],'gor')))
                charge=max(charge,abs(arm['q']-ref[j+1][0]))
                samples+=1
    assert worst<1.e-7 and charge<.00005,(worst,charge)
    page.locator('#pulseModel').select_option('single')
    expect(page.locator('#pgD')).to_have_text('+15.24 pp')
    page.locator('#pulseModel').select_option('outside')
    expect(page.locator('#pgD')).to_have_text('-11.80 pp')
    expect(page.locator('#pulseVerdict')).to_contain_text('leaves the binding')
    page.locator('#pulseSmall').click()
    expect(page.locator('#pgD')).to_have_text('-24.70 pp')
    page.locator('#pulseOrder').select_option('reverse')
    expect(page.locator('#pulseVerdict')).to_contain_text('control')
    page.locator('#pulseWash').fill('30')
    expect(page.locator('#pwDisplay')).to_have_text('30.0 min')
    page.locator('#pulseReset').click()
    expect(page.locator('#pgD')).to_have_text('+8.74 pp')
    page.locator('#pulseError').fill('10')
    expect(page.locator('#pulseVerdict')).to_contain_text('leaves the binding')
    for w in [1400,940,768,530,390,360,320]:
        page.set_viewport_size(dict(width=w,height=880))
        assert page.evaluate("""['pulseTest','pulseVerdict','pulseTable','pulsePlot'].every(k=>{
            const el=document.getElementById(k);return el.scrollWidth<=el.clientWidth+1})"""),w
        assert page.evaluate('document.documentElement.scrollWidth<=innerWidth'),w
    return dict(pulse_endpoints=samples,pulse_state_difference=worst,pulse_charge_fraction_difference=charge)

def verify():
    assert APP.read_text()==render()
    with local_browser() as browser:
        page,errors=load(browser)
        assert not page.evaluate('navigator.onLine')
        results=crosscheck(page)
        interact(page,errors)
        results.update(paired_experiment(page))
        results.update(drive_experiment(page))
        results.update(return_experiment(page))
        results.update(pulse_experiment(page))
        assert not errors,errors[:4]
        page.context.close()
    return dict(offline=True,scenario_count=9,widths=8,**results)

if __name__=='__main__':
    from src.io import write
    result=verify()
    print(result)
    write('browser',dict(tier=2,**result))

