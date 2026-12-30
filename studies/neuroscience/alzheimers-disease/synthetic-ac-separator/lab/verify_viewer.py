"""Launch a network-disabled, disposable browser. Compare every exported test point."""
from .config import *
import os
from playwright.sync_api import sync_playwright
from pathlib import Path
import shutil

def verify():
    filename=ROOT/'explore.html'
    text=filename.read_text(encoding='utf-8')
    assert text.count(LABEL)>=5
    assert 'https://' not in text and 'http://' not in text
    local='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
    chrome=os.environ.get('SEPARATOR_BROWSER',local if Path(local).is_file() else shutil.which('chromium'))
    with sync_playwright() as pw:
        browser=pw.chromium.launch(headless=True,executable_path=chrome,
            args=['--no-first-run','--disable-background-networking','--disk-cache-size=1','--disable-component-update'])
        errors=[];requests=[]
        page=browser.new_page(viewport={'width':1360,'height':1000},offline=True)
        page.on('pageerror',lambda e: errors.append(str(e)))
        page.on('request',lambda r: requests.append(r.url))
        page.on('console',lambda msg:errors.append(msg.text) if msg.type=='error' else None)
        page.goto(filename.as_uri())
        assert not errors,errors
        assert page.locator('#abc').text_content()=='>99.9%'
        assert page.locator('svg[role=img]').count()==5
        previews=os.environ.get('SEPARATOR_PROOFS')=='1'
        if previews:page.screenshot(path=ROOT/'.tmp/desktop.png')
        keys=['config','scenario','h_days','N','multiplier','residual','ac_accuracy','ac_auc','three_accuracy','hand_till_auc','worst_recall']
        rows=[[r[k] if k=='scenario' else float(r[k]) for k in keys] for r in read_csv('viewer_checks')]
        err=page.evaluate("""rows=>{
          let worst=0;
          for(const [id,key,h,n,f,r,...a] of rows){
            const s=predict(id,key,h,n,f,r);
            const residuals=[s.ac,s.auc,s.abc,s.auc3,s.weak].map((v,i)=>Math.abs(a[i]-v));
            worst=Math.max(worst,...residuals);
          }
          return worst;
        }""",rows)
        assert err is not None and err<1.e-6,err
        page.locator('[data-guess=B]').click()
        assert 'Correct.' in page.locator('#reveal').inner_text()
        page.locator('#wrong').click()
        assert 'rule chose A' in page.locator('#reveal').inner_text()
        assert 'was B' in page.locator('#reveal').inner_text()
        if previews:page.locator('#replay').screenshot(path=ROOT/'.tmp/blind.png')
        ordered=read_csv('order_replay')
        for r in ordered:
            values=page.evaluate("([key,b])=>orderedCount(key,b)",[r['channel'],float(r['band'])])
            assert all(str(y)==r[k] for k,y in values.items()),(r,values)
        assert 'Enough readings fell' in page.locator('#orderCall').inner_text()
        if previews:page.locator('#orderPanel').screenshot(path=ROOT/'.tmp/order.png')
        page.locator('#orderedBand').fill('75')
        assert 'Neither direction' in page.locator('#orderCall').inner_text()
        page.locator('#orderedCase').select_option('C')
        assert 'Enough readings rose' in page.locator('#orderCall').inner_text()
        page.locator('#orderedCase').select_option('B')
        page.locator('#orderedBand').fill('0')
        assert 'Neither direction' in page.locator('#orderCall').inner_text()
        page.locator('#orderedCase').select_option('A3.5')
        drifts=read_csv('drift_replay')
        for r in drifts:
            data=page.evaluate("([key,b])=>driftResult(key,b)",[r['channel'],float(r['shift'])])
            val=data[int(r['mode']=='three')]
            assert val['positive']==int(r['positive']) and val['negative']==int(r['negative'])
            assert abs(val['mean']-float(r['mean']))<1.e-10
        assert 'Drop' in page.locator('#driftCounts').inner_text()
        assert 'false alarm' in page.locator('#driftContext').inner_text()
        if previews:page.locator('#driftPanel').screenshot(path=ROOT/'.tmp/drift.png')
        page.locator('#zeroDrift').click()
        assert page.locator('#driftCounts').inner_text().count('Inconclusive')==2
        page.locator('#driftSlope').fill('60')
        assert 'Rise' in page.locator('#driftCounts').inner_text()
        page.locator('#driftCase').select_option('A3.5')
        assert 'Drop' in page.locator('#driftCounts').inner_text()
        page.locator('#driftCase').select_option('B')
        page.locator('#driftSlope').fill('-60')
        if previews:page.locator('#dailyPanel').screenshot(path=ROOT/'.tmp/daily.png')
        count_daily=page.evaluate("""()=>{
          let total=0;
          for(let index=0;index<6;index++){
            document.getElementById("dailySize").value=index;
            for(const h of D.speeds){
              document.getElementById("dailySpeed").value=String(h);
              updateDaily();
              let n=Object.keys(D.daily.metrics)[index];
              let rate=D.daily.metrics[n][h].ac_accuracy;
              if(!document.getElementById("dailyRates").innerText.includes(pct(rate)))throw Error("cognitive rate");
              if(document.getElementById("dailyN").textContent.replaceAll(",","")!==n)throw Error("cognitive group size");
              for(const key of Object.keys(D.daily.challenges)){
                document.getElementById("dailyChallenge").value=key;
                updateDaily();
                const val=D.daily.challenges[key].data[h][1];
                if(!document.getElementById("dailyAttacked").textContent.includes(pct(val)))throw Error("cognitive stress");
                total++;
              }
            }
          }
          return total;
        }""")
        assert count_daily==300
        page.locator('#dailySpeed').select_option('3.5')
        page.locator('#dailySize').fill('0')
        assert '128' in page.locator('#dailyN').text_content()
        page.locator('#dailySize').fill('5')
        assert '20,000' in page.locator('#dailyN').text_content()
        page.locator('#dailyStress summary').click()
        page.locator('#dailyChallenge').select_option('no_signal')
        assert '33.3%' in page.locator('#dailyAttacked').inner_text()
        page.locator('#dailyChallenge').select_option('joint')
        page.locator('#dailyStress summary').click()
        page.locator('#calendarEffect summary').click()
        assert '80.2%' in page.locator('#sharedBars').inner_text()
        assert '96.0%' in page.locator('#sharedBars').inner_text()
        if previews:page.locator('#calendarEffect').screenshot(path=ROOT/'.tmp/shared.png')
        page.locator('#sharedDecay').select_option('0')
        assert '91.1%' in page.locator('#sharedBars').inner_text()
        page.locator('#sharedLevel').fill('0')
        assert page.locator('#sharedBars').inner_text().count('98.6%')==4
        page.locator('#sharedLevel').fill('2')
        page.locator('#sharedDecay').select_option('16')
        page.locator('#calendarEffect summary').click()
        page.locator('#nextGroup').click()
        assert 'Group 2 ' in page.locator('#blockNumber').text_content()
        page.locator('#cadence').fill('0')
        assert page.locator('#size').text_content().endswith('8 visits')
        page.locator('#cadence').fill('5')
        assert page.locator('#size').text_content().endswith('25 visits')
        page.locator('#reset').click()
        assert 'four rapid readings' in page.locator('#truth').inner_text()
        page.get_by_role('button',name='128',exact=True).click()
        assert '99.4%' in page.locator('#truth').inner_text()
        assert 'Three comparisons' in page.locator('#truth').inner_text()
        page.get_by_role('button',name='416',exact=True).click()
        assert 'fresh confirmation' in page.locator('#truth').inner_text()
        page.locator('#challenge').select_option('input_only')
        assert page.locator('#simple').inner_text().count('33.3%')==2
        page.locator('#challenge').select_option('reference')
        page.locator('#coarse').click()
        assert 'coarse' in page.locator('#pathTitle').inner_text().lower()
        assert 32<=float(page.locator('#abc').inner_text()[:-1])<=35
        page.locator('#break').click()
        assert abs(float(page.locator('#ac').inner_text()[:-1])-50)<1.
        page.locator('#best').click()
        page.locator('#hd').fill('90')
        page.locator('#hd').press('Enter')
        assert page.locator('#abc').inner_text()=='97.6%'
        page.locator('#nd').fill('1')
        page.locator('#nd').press('Enter')
        assert '1 person' in page.locator('#size').text_content()
        page.locator('#floor').fill('100')
        assert page.locator('#ac').inner_text()=='50.0%'
        assert page.locator('#abc').inner_text()=='33.3%'
        page.locator('#reset').click()
        for k in ('fast','slow','step','ramp'):
            page.locator('[data-shape='+k+']').click()
        page.locator('#play').click()
        page.evaluate("()=>new Promise(done=>requestAnimationFrame(()=>requestAnimationFrame(()=>done(1))))")
        assert int(page.locator('#clock').input_value())<100
        page.locator('#play').click()
        page.locator('#channel').select_option('TMS_EEG_P30')
        page.locator('#patient').select_option('7')
        if previews:page.locator('#recordPlot').screenshot(path=ROOT/'.tmp/reading.png')
        total=page.evaluate("""()=>{
          let count=0;
          for(const [id,entry] of D.entries.entries()){
            chooseGroup(entry.group,"reference");
            document.querySelector('#freq').value=id;
            document.querySelector('#freq').dispatchEvent(new Event('change'));
            if(state.id!==id)throw Error('wrong id');
            for(const a of Object.keys(D.data[id])){
              const el=document.querySelector('#attack');el.value=a;
              el.dispatchEvent(new Event('change'));
              if(state.attack!==a||document.querySelectorAll('svg[role=img]').length!==5||/NaN|undefined/.test(document.body.innerText))throw Error(a);
              count++;
            }
          }
          for(const id of Object.keys(D.examples)){
            for(const k of Object.keys(D.channels)){
              document.querySelector('#patient').value=id;document.querySelector('#channel').value=k;
              records();
              if(/NaN|undefined/.test(document.querySelector('#recordPlot').innerHTML))throw Error(k);
            }
          }
          return count;
        }""")
        page.locator('#reset').click()
        page.locator('#channel').select_option('rapid')
        page.evaluate('window.scrollTo(0,0)')
        for width in [1024,840,600,390,320]:
            page.set_viewport_size({'width':width,'height':870})
            page.evaluate("()=>{anchorPlot();records();refresh()}")
            assert page.evaluate('document.documentElement.scrollWidth <= window.innerWidth+1'),width
            if previews and width==390:
                page.screenshot(path=ROOT/'.tmp/mobile.png',full_page=True)
        browser.close()
        assert not errors,errors[:5]
        assert requests==[filename.as_uri()],requests[:5]
    stat=dict(schedules=len(set(a[0] for a in rows)),scenario_combinations=total,
              numeric_comparisons=len(rows)*5,max_abs_error=err,non_file_requests=0,
              viewport_widths=[1360,1024,840,600,390,320],synthetic_example_panels=80,ordered_replays=len(ordered),
              drift_replays=len(drifts),digital_controls=count_daily)
    write_json('browser_verification',stat)
    print('Offline browser verification',stat,flush=True)
if __name__=='__main__':verify()
