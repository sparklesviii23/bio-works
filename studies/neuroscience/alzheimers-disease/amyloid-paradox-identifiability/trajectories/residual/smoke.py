"""Verify offline charts, both scales and narrow displays with local Chrome."""

from pathlib import Path

from playwright.sync_api import sync_playwright

here = Path(__file__).resolve().parent
cache = here.parent / "private"
cache.mkdir(exist_ok=True, mode=0o700)
with sync_playwright() as pw:
    chrome = pw.chromium.launch(channel="chrome", headless=True)
    for width in [1280, 375]:
        page = chrome.new_page(viewport={"width": width, "height": 920}, offline=True)
        errors = []
        page.on("pageerror", lambda e, errors=errors: errors.append(str(e)))
        page.goto((here / "lab.html").as_uri())

        def check(page=page, errors=errors):
            assert not errors, errors
            assert page.evaluate("document.body.scrollWidth <= window.innerWidth")
            assert page.evaluate(
                "!(/NaN|undefined|Infinity/.test(document.querySelector('section:not([hidden])').innerHTML))"
            )

        for tab in ["mix", "timing", "screen", "pause"]:
            page.click(f'[data-page="{tab}"]')
            check()
            page.screenshot(
                path=str(cache / f"residual_{tab}_{width}.png"), full_page=True
            )
            if tab == "mix":
                assert page.inner_text("#rho") == "0.0%"
                page.click("#maximum")
                assert page.inner_text("#rho") == "34.6%"
                page.select_option("#shape", "2")
                assert page.inner_text("#rho") == "58.8%"
                page.click("#minimum")
                assert page.inner_text("#rho") == "0.0%"
            if tab == "timing":
                assert "9.2" in page.inner_text("#times")
                page.select_option("#cut", "no_synaptic_drive")
                assert "0.000 in B" in page.inner_text("#cutNote")
                page.select_option("#duration", "pulse")
                assert "7.3" in page.inner_text("#times")
                page.fill("#dose", "0")
                assert "no incremental" in page.inner_text("#timeFoot")
                page.fill("#dose", "100")
            if tab == "screen":
                assert "11" in page.inner_text("#fitStats")
                page.fill("#level", "7")
                assert "34.6%" in page.inner_text("#levelVal")
                page.select_option("#filter", "relaxed")
                assert "84" in page.inner_text("#fitStats")
            if tab == "pause":
                assert "0.446" in page.inner_text("#gapStats")
                page.select_option("#scale", "raw")
                assert "0.178" in page.inner_text("#gapStats")
                for a in ("6", "18", "36", "72", "158", "923"):
                    page.select_option("#wash", a)
                    check()
            check()
        page.close()
    chrome.close()
    print("Offline Chrome checks passed at 1280 and 375 pixels")
