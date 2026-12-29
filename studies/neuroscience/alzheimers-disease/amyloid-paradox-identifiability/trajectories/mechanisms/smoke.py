"""Optional local UI regression test with Playwright and installed Chrome."""

from pathlib import Path

from playwright.sync_api import sync_playwright

here = Path(__file__).resolve().parent
cache = here.parent / "private"
cache.mkdir(exist_ok=True, mode=0o700)
with sync_playwright() as pw:
    browser = pw.chromium.launch(channel="chrome", headless=True)
    p = browser.new_page(viewport={"width": 1260, "height": 920})
    errors = []
    p.on("pageerror", lambda e: errors.append(str(e)))
    p.goto((here / "compare.html").as_uri())
    assert not errors, errors
    assert "0.203" in p.inner_text("#readout")
    assert "0.303" in p.inner_text("#readout")
    p.screenshot(path=str(cache / "timingLab.png"), full_page=True)

    def check():
        assert p.evaluate("document.body.scrollWidth<=window.innerWidth")
        assert p.evaluate(
            "![...document.querySelectorAll('svg')].some(s=>/NaN|undefined|Infinity/.test(s.innerHTML))"
        )
        assert not errors, errors

    for width in [1260, 375]:
        p.set_viewport_size({"width": width, "height": 900})
        for tab in ["timing", "arms", "off", "marker", "noise"]:
            p.click(f'button[data-tab="{tab}"]')
            if tab == "timing":
                for id in ["reset", "free", "open", "p1", "p2", "reset", "open"]:
                    p.click("#" + id)
                    check()
                for j in range(p.locator("#a option").count()):
                    p.select_option("#a", index=j)
                    check()
                p.click("#p1")
                assert "0.326" in p.inner_text("#readout")
            if tab == "arms":
                for j in range(p.locator("#armmodel option").count()):
                    p.select_option("#armmodel", index=j)
                    check()
                p.select_option("#armmodel", "rate")
                for name, val in [("smooth", "6.69"), ("slope_change", "5.50")]:
                    p.select_option("#base", name)
                    assert val in p.inner_text("#armout")
            if tab == "marker":
                for i in range(8):
                    p.select_option("#bio", index=i)
                    for onset in ["0.1", "0.5", "1.0"]:
                        p.select_option("#rise", onset)
                        check()
                p.select_option("#bio", index=1)
                assert "0.235" in p.inner_text("#markerout")
            if tab == "off":
                for value in ["0", "15", "11"]:
                    p.locator("#half").fill(value)
                    check()
                assert p.inner_text("#months") == "36 months"
            check()
            p.screenshot(path=str(cache / f"timing_{tab}{width}.png"), full_page=True)
        p.click("#leader summary")
        check()
        p.click("#leader summary")
    browser.close()
    print("All tabs, models and sensitivity controls passed.")
