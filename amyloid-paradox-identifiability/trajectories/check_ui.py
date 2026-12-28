"""Optional browser test. Run in this directory with Playwright and local Google Chrome."""

import json
from pathlib import Path

from playwright.sync_api import sync_playwright

Path("private").mkdir(exist_ok=True, mode=0o700)
with sync_playwright() as pw:
    browser = pw.chromium.launch(channel="chrome", headless=True)
    p = browser.new_page(viewport={"width": 1280, "height": 920})
    errors = []
    p.on("pageerror", lambda e: errors.append(str(e)))
    p.goto(Path("lab.html").resolve().as_uri())
    p.screenshot(path="private/time.png", full_page=True)
    kinetics = json.loads(Path("results/simulated.json").read_text())["kinetics"]
    for sel in ["pure", "extra"]:
        p.click("#" + sel)
        for i in [3, 6, 12, 18]:
            gap = p.evaluate(f"model({i}/12).gap")
            exp = kinetics["cascade" if sel == "pure" else "direct_plus_cascade"][
                "months"
            ][str(i)]["absolute"]
            assert abs(exp - gap) < 1e-10
    for name in ["lam", "half", "D", "direct", "background"]:
        p.locator("#" + name).fill("0")
    assert p.locator("#pct").inner_text() == "100.0%"
    for w in [1280, 380]:
        p.set_viewport_size({"width": w, "height": 870})
        for tab in ["time", "pet", "mix"]:
            p.click(f'button[data-page="{tab}"]')
            if tab == "time":
                p.click("#pure")
            if tab == "pet":
                for i in range(7):
                    p.select_option("#roi", index=i)
                    assert p.locator("#petPlot circle").count() == 93
                p.select_option("#roi", index=0)
            if tab == "mix":
                p.click("#split")
                assert p.locator("#who").inner_text() == "17 of 45"
            assert p.evaluate("document.body.scrollWidth <= window.innerWidth"), (
                tab,
                w,
            )
            assert "NaN" not in p.locator(f"#{tab} svg").inner_html()
            p.screenshot(path=f"private/{tab}{w}.png", full_page=True)
        p.click('button[data-page="cases"]')
        for idx in range(9):
            p.select_option("#person", index=idx)
            assert p.locator("#history div").count() > 0
            assert p.evaluate("document.body.scrollWidth <= window.innerWidth")
        p.select_option("#person", index=0)
        p.screenshot(path=f"private/cases{w}.png", full_page=True)
    assert not errors, errors
    browser.close()
    print("UI passed")
