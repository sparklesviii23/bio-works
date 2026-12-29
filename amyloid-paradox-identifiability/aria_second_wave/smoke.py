"""Offline integration checks in Chrome. Run python smoke.py with playwright."""
import csv
from pathlib import Path
from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parent


def check_page(browser, width):
    p = browser.new_page(viewport={"width":width, "height":920}, offline=True,
                         reduced_motion="reduce", accept_downloads=True)
    errors = []
    p.on("pageerror", lambda e: errors.append(str(e)))
    p.goto((ROOT/"lab.html").as_uri())
    p.set_default_timeout(5000)

    def verify():
        assert not errors, errors
        assert p.evaluate("document.body.scrollWidth <= innerWidth")
        assert p.evaluate("""() => {
            const panel=document.querySelector('section:not([hidden])')
            return !/undefined|NaN|Infinity/.test(panel.innerHTML)
                && [...panel.querySelectorAll('.card')].every(el=>el.scrollWidth<=el.clientWidth+1)
        }"""), (width, p.locator("section:visible").inner_text()[:100])

    def download(button, size):
        with p.expect_download() as info:
            p.locator(button).click()
        with info.value.path().open() as f:
            data=list(csv.DictReader(f))
            assert len(data)==size
            assert not any(None in row or None in row.values() for row in data)

    verify()
    assert p.locator('#vessel canvas').count() == 1
    assert "1.43" in p.inner_text("#localdata")
    for cam in ['tissue','lumen','cutaway']:
        p.click('[data-view='+cam+']')
        p.click('#orient')
        verify()
    p.click('[data-view=slice]')
    p.fill('#depth','39')
    assert '197.5' in p.inner_text('#depthLabel')
    p.click('#fieldmap')
    assert '2.5' in p.inner_text('#depthLabel')
    verify()
    p.click('[data-view=cutaway]')
    p.click('#play')
    p.click('#play')
    p.click('#timelinePlay')
    p.wait_for_function("document.getElementById('week').value !== '7'")
    p.click('#timelinePlay')
    p.select_option('#repair','no')
    p.select_option('#profile','ramp')
    for name in ['caa','pressure','drainage','gap']:
        for limit in ['max','min']:
            p.fill('#'+name,p.get_attribute('#'+name,limit))
            verify()
    p.click('#moreLocal summary')
    p.fill('#plaque','0')
    p.fill('#regrowth','0')
    assert "No modeled fluid" in p.inner_text('#insightTitle')
    p.check('#paired')
    assert 'Same peaks' in p.inner_text('#insightTitle')
    for t in ['again','0','peak','52','restart']:
        p.click('[data-time="'+t+'"]')
    assert 'RESTART' in p.inner_text('#phase').upper()
    download('#localExport',233)
    p.click('[data-page=cohort]')
    assert '36.43%' in p.inner_text('#compare')
    for name in ['marker','copies','history','bridge']:
        for choice in p.locator('#'+name+' option').all():
            p.select_option('#'+name,choice.get_attribute('value'))
            verify()
    for toggle in p.locator('#cohort summary').all():
        toggle.click()
    for name in ['gap2','second_regrowth','second_caaReturn','second_halfLife','clock','fraction','tilt','scar']:
        for limit in ['max','min']:
            p.fill('#'+name,p.get_attribute('#'+name,limit))
            verify()
    download('#waveExport',41)
    p.click('[data-page=human]')
    verify()
    assert '81 of 444' in p.inner_text('#benchmark')
    p.click('[data-page=local]')
    assert not p.is_checked('#paired') and p.input_value('#regrowth')=='0'
    p.click('#reset')
    assert p.input_value('#regrowth')=='2.4'
    verify()
    p.close()
    print('Offline browser checks passed at', width)


if __name__ == '__main__':
    with sync_playwright() as pw:
        browser=pw.chromium.launch(channel='chrome',headless=True,args=['--enable-unsafe-swiftshader'])
        for width in [1380,980,390,320]:
            check_page(browser,width)
        browser.close()
