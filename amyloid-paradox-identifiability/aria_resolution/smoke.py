"""[IN-SILICO SIMULATION] Headless offline execution of the single-file lab."""

from pathlib import Path

from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parent


def check(browser, width):
    pg = browser.new_page(viewport={"width": width, "height": 945}, offline=True)
    errors = []
    web = []
    pg.on("pageerror", lambda e: errors.append(str(e)))
    pg.on("request", lambda r: web.append(r.url) if not r.url.startswith("file:") else None)
    pg.set_default_timeout(4500)
    pg.goto((ROOT / "lab.html").as_uri())
    assert not errors, errors

    def audit(i):
        assert not errors and not web, (errors, web)
        assert pg.evaluate(
            """()=>document.body.scrollWidth <= innerWidth && !/undefined|NaN|Infinity/.test(document.querySelector('section:not([hidden])').innerHTML)"""
        ), (width, i)
        pg.screenshot(path=str(ROOT / "tmp" / f"lab{width}_{i}.png"), full_page=True)

    audit(1)
    assert float(pg.inner_text("#gap")) > 0
    pg.check("#linear")
    assert float(pg.inner_text("#gap")) == 0
    for j in range(4):
        pg.select_option("#arm", index=j)
    pg.click("#reset")
    pg.click("[data-page=drugs]")
    audit(2)
    assert pg.inner_text("#pred2") == "24.55%"
    pg.click("#local")
    assert pg.inner_text("#pred2") == "0.85%"
    pg.select_option("#cohort", "3")
    assert "4.92%" in pg.inner_text("#limit")
    pg.click("[data-page=atlas]")
    audit(3)
    assert "30.47%" in pg.inner_text("#cellRows")
    for region in ("SFC", "HPC"):
        pg.select_option("#region", region)
        for i in range(14):
            pg.select_option("#gene", index=i)
            assert pg.locator("#cellRows tr").count() >= 5
    pg.click("[data-page=repeat]")
    audit(4)
    assert pg.inner_text("#floor") == "30.96%"
    pg.locator("#share").press("End")
    assert pg.inner_text("#floor") == "38.17%"
    for i in range(5):
        pg.select_option("#group", index=i)
    pg.select_option("#clock", "scheduled_mass")
    assert not errors and not web, (errors, web)
    pg.close()


if __name__ == "__main__":
    with sync_playwright() as pw:
        opts = {}
        local = Path("/Applications/Google Chrome.app/Contents/MacOS/Google Chrome")
        if local.exists():
            opts["executable_path"] = str(local)
        b = pw.chromium.launch(headless=True, **opts)
        for width in [1280, 390]:
            check(b, width)
        b.close()
    print("[IN-SILICO SIMULATION] Offline explorer checks passed at 1280 and 390 pixels")
