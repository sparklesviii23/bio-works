"""Exercise the real offline page, including its inputs and transfer functions."""
import json
import os
from pathlib import Path
import shutil
import tempfile

from playwright.sync_api import sync_playwright
from build import ROOT, LABEL, render, publish


JS_CHECK = r"""
fixtures => {
 let n=0, maximum=0;
 function compare(expected, actual){
  if(Object.keys(actual).length!==Object.keys(expected).length) throw Error("Row shape");
  for(const [key,value] of Object.entries(expected)){
   if(!Number.isFinite(actual[key])||!Number.isFinite(value)) throw Error('Not finite: '+key);
   maximum=Math.max(maximum,Math.abs(actual[key]-value));
   n++;
  }
 }
 for(const {options,rows,window:result} of fixtures){
  const sim=simulate(options);
  if(sim.length!==rows.length) throw Error("Trajectory length");
  rows.forEach((point,j)=>compare(point,sim[j]));
  compare(result,stability(options.a,options.c,options.s));
 }
 return {comparisons:n,max_abs_error:maximum};
}
"""
JS_SWEEP = r"""
() => {
 const $=id=>document.getElementById(id);
 function check(){
  if(/NaN|undefined|Infinity/.test(document.querySelector("main").innerHTML))
     throw Error('Invalid display');
 }
 const pick=(id,value,event='input')=>{
  $(id).value=value;
  $(id).dispatchEvent(new Event(event));
  check();
 };
 const n=$('record').options.length;
 for(let j=0;j<n;j++){
  pick('record',j,'change');
  if($('truth').textContent!=='')throw Error('Label visible');
  $('reveal').click();
  if(!$('truth').textContent.startsWith('Assigned type '+RECORDS[j].fate))throw Error('Record ID');
  if($('visits').children.length!==RECORDS[j].rows.length)throw Error('Record length');
 }
 for(const id of ['a','c','s'])for(const x of [0,100,23])pick(id,x);
 for(const id of ['amyloid','b','slow','noisy']){
  $(id).click();check();
 }
 $('reset').click();
 return n;
}
"""


def verify():
    filename = ROOT / 'explore.html'
    assert filename.read_text() == render(), 'Viewer needs rebuilding'
    fixtures = json.loads((ROOT / 'parity.json').read_text())
    assert len(fixtures) >= 6
    assert {f['options'].get('start',8) for f in fixtures} == {5, 8}
    records = json.loads((ROOT/'example.json').read_text())
    assert len(records) == 48
    assert len({(r['fate'],r['rows'][-1]['visible'],r['slow'],r['twin'],r['noisy'])
                for r in records}) == 48
    assert {f['options']['fate'] for f in fixtures} == {1, 2, 3}
    chrome = Path('/Applications/Google Chrome.app/Contents/MacOS/Google Chrome')
    browser_path = os.environ.get('RESCUE_BROWSER', str(chrome) if chrome.is_file()
                                   else shutil.which('chromium') or shutil.which('google-chrome'))
    sizes = [1360, 1100, 1024, 840, 600, 390, 320]
    errors, requests = [], []
    tmp = ROOT / '.tmp'
    tmp.mkdir(exist_ok=True)
    os.environ['TMPDIR'] = os.environ['TMP'] = os.environ['TEMP'] = str(tmp)
    with tempfile.TemporaryDirectory(dir=tmp) as local, sync_playwright() as pw:
        browser = pw.chromium.launch(
            headless=True,
            executable_path=browser_path,
            env=dict(os.environ, HOME=local, XDG_CACHE_HOME=local, XDG_CONFIG_HOME=local),
            args=['--no-first-run', '--disable-background-networking', '--disable-component-update',
                  '--disable-breakpad', '--disable-sync', '--disk-cache-size=1',
                  '--disable-gpu-shader-disk-cache', '--disable-client-side-phishing-detection'])
        page = browser.new_page(viewport={'width': sizes[0], 'height': 980}, offline=True)
        page.on('pageerror', lambda e: errors.append(str(e)))
        page.on('request', lambda r: requests.append(r.url))
        page.on('console', lambda m: errors.append(m.text) if m.type == 'error' else None)
        page.goto(filename.as_uri())
        assert not errors, errors[:2]
        stat = page.evaluate(JS_CHECK, fixtures)
        assert 0 <= stat['max_abs_error'] < 1e-6 and stat['comparisons'] > 0, stat
        assert page.locator('#hour').text_content() == '24 h'
        snap = page.locator('#flag').inner_text()
        assert 'tagged' in snap
        assert 'Inside' in page.locator('#verdict').inner_text()
        assert page.locator('#start').input_value() == '8'
        assert '0.6785 at 9 h' in page.locator('#peak').inner_text()
        assert page.locator('#peak').get_attribute('class') == 'fail'
        assert page.locator('#post2').get_attribute('data-hour') == '56'
        page.locator('#start').select_option('5')
        assert page.locator('#peak').get_attribute('class') == 'pass'
        assert '0.5533 at 6 h' in page.locator('#peak').inner_text()
        assert page.locator('#post1').get_attribute('data-hour') == '40'
        assert page.locator('#post2').get_attribute('data-hour') == '48'
        assert '5–32 h' in page.locator('#electric').inner_text()
        assert 'Inside' in page.locator('#verdict').inner_text()
        page.locator('#intervene').click()
        assert page.locator('#hour').inner_text() == '5 h'
        assert page.locator('#stage').inner_text() == 'Controls on'
        page.locator('#timingResults button').click()
        assert page.locator('#start').input_value() == '8'
        assert page.locator('#stage').inner_text() == 'Exposure'
        page.locator('#reset').click()
        for fate in [1, 2, 3]:
            page.locator('#fate').select_option(str(fate))
            page.locator('[data-hour="24"]').click()
            assert page.locator('#flag').inner_text() == snap
            page.locator('[data-hour="72"]').click()
            e, h = [float(page.locator('#'+k+'Num').inner_text()) for k in ('e', 'h')]
            assert (e > .6) == (fate == 1) and (h > .6) == (fate == 2)
        page.locator('#reset').click()
        page.locator('#s').fill('100')
        assert 'Outside' in page.locator('#verdict').inner_text()
        page.locator('#reset').click()
        before = page.locator('#lipid').inner_text()
        page.locator('#slow').click()
        assert before != page.locator('#lipid').inner_text()
        page.locator('#reset').click()
        page.locator('#clock').fill('48')
        page.locator('#noisy').click()
        before = page.locator('#electric').inner_text()
        page.locator('#reroll').click()
        assert before != page.locator('#electric').inner_text()
        page.locator('#play').click()
        page.evaluate("""()=>new Promise((resolve,reject)=>{
          const start=performance.now();
          function ready(now) {
           if(document.querySelector('#clock').valueAsNumber>48)resolve(true);
           else if(now-start>5000)reject(Error('Clock halted'));
           else requestAnimationFrame(ready);
          }
          requestAnimationFrame(ready);
        })""")
        page.locator('#play').click()
        page.locator('#electric svg').click()
        assert page.locator('#hour').inner_text() != '48 h'
        page.locator('#next').click()
        assert page.locator('#record').input_value() == '1'
        stat['individual_records_checked'] = page.evaluate(JS_SWEEP)
        page.locator('#record').select_option('0')
        page.evaluate('window.scrollTo(0,0)')
        for width in sizes:
            page.locator('#start').select_option('5' if width in [390,840,1024] else '8')
            page.evaluate('window.scrollTo(0,0)')
            page.set_viewport_size({'width':width, 'height':980})
            page.evaluate("()=>new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(()=>resolve(1))))")
            assert page.evaluate('document.documentElement.scrollWidth <= window.innerWidth+1'), width
            assert page.evaluate("""()=>[...document.querySelectorAll("svg[role=img]")].every(el=>
                  el.clientWidth>180&&el.clientHeight>120)"""), width
            if os.environ.get('RESCUE_SCREENSHOTS') and width in [1360,840,390]:
                page.screenshot(path=tmp / f'viewer-{width}.png', full_page=True)
        browser.close()
        assert not errors, errors[:3]
        assert requests == [filename.as_uri()], requests[:5]
    stat.update(tag=LABEL, start_hours=[5,8], configurations=len(fixtures), viewport_widths=sizes, external_requests=0)
    publish(ROOT/'results'/'browser.json',json.dumps(stat, indent=2,ensure_ascii=False)+'\n')
    print('Offline browser verification', stat)


if __name__ == '__main__':
    verify()
