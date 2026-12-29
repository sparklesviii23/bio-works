"""Optional local browser QA. Exercise all controls offline and cross-check JS against the Python solver."""
from pathlib import Path
import pandas as pd
import numpy as np
from playwright.sync_api import sync_playwright
from circuit import simulate,Gear,policy
from bridge import spread
from observations import ROOT

def check():
    tmp=ROOT/'.tmp';tmp.mkdir(exist_ok=True)
    with sync_playwright() as pw:
        local=Path('/Applications/Google Chrome.app/Contents/MacOS/Google Chrome')
        b=pw.chromium.launch(headless=True,executable_path=str(local) if local.exists() else None,
            args=['--no-first-run','--disable-background-networking','--disable-crash-reporter','--disable-breakpad'])
        ctx=b.new_context(offline=True,viewport={'width':1360,'height':1000})
        page=ctx.new_page()
        errors=[];web=[]
        page.on('pageerror',lambda e: errors.append(str(e)))
        page.on('request',lambda r:web.append(r.url) if not r.url.startswith('file:') else None)
        page.goto((ROOT/'lab.html').as_uri())
        assert not errors,errors
        assert page.locator('svg').count()==6
        page.screenshot(path=str(tmp/'desktop.png'),full_page=True)
        for arm in ['untreated','block','clear','combo','gate','select','tau','bace']:
            page.select_option('#arm',value=arm)
            model=page.evaluate('window.labState')
            r=simulate(policy(Gear(),{'tau':'untreated','bace':'clear'}.get(arm,arm)))
            for key,py in [('h','healthy'),('area','mean_excess'),('q','quiet'),('x','hyper'),('e','excess')]:
                assert np.isclose(model[key],r[py],atol=1.e-9),(key,arm,model[key],r[py])
            assert np.isclose(model['spread'],spread('human',r,months=120)[-1,1])
            k={'bace':'bace_stop53','tau':'anti_tau'}.get(arm,arm)
            obs=pd.read_csv(ROOT/'results/linked_trials.csv')
            expected=obs[(obs.week==79)&(obs.arm==k)].gap.item()
            assert np.isclose(model['gap'],expected,atol=1.e-9),(k,model['gap'],expected)
        page.select_option('#arm',value='combo')
        page.locator('#loss').evaluate("(x)=>{x.value=.7;x.dispatchEvent(new Event('input',{bubbles:true}))}")
        assert np.isclose(page.evaluate('window.labState.limited'),.2770271738)
        
        for tag in page.locator('select').all():
            for opt in tag.locator('option').all():
                tag.select_option(value=opt.get_attribute('value'))
        page.uncheck('#feed')
        for field in page.locator('input[type=range]').all():
            field.press('End');field.press('Home')
        assert page.evaluate('Object.values(window.labState).every(Number.isFinite)')
        page.click('#reset')
        page.set_viewport_size(dict(width=390,height=844))
        page.screenshot(path=str(tmp/'mobile.png'),full_page=True)
        assert page.evaluate('document.documentElement.scrollWidth <= innerWidth')
        assert not errors and not web,(errors,web)
        b.close()
        print('Every control exercised. Six charts. No external requests or script errors. Eight scenarios match Python.')
if __name__=='__main__':check()
