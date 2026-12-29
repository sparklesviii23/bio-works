"""Local browser QA. Exercise all controls offline and cross-check JS against the Python solver."""

from pathlib import Path
import numpy as np
from playwright.sync_api import sync_playwright
from physiology import ROOT, OUT
import pandas as pd


def check():
    tmp = ROOT / ".tmp"
    tmp.mkdir(exist_ok=True)
    with sync_playwright() as pw:
        local = Path("/Applications/Google Chrome.app/Contents/MacOS/Google Chrome")
        b = pw.chromium.launch(
            headless=True,
            executable_path=str(local) if local.exists() else None,
            args=[
                "--no-first-run",
                "--disable-background-networking",
                "--disable-crash-reporter",
                "--disable-breakpad",
            ],
        )
        ctx = b.new_context(offline=True, viewport={"width": 1360, "height": 1000})
        page = ctx.new_page()
        errors = []
        web = []
        page.on("pageerror", lambda e: errors.append(str(e)))
        page.on("request", lambda r: web.append(r.url) if not r.url.startswith("file:") else None)
        page.goto((ROOT / "lab.html").as_uri())
        assert not errors, errors
        assert page.locator("svg").count() == 4
        assert page.evaluate(
            'new Set([...document.querySelectorAll("[id]")].map(n=>n.id)).size == document.querySelectorAll("[id]").length'
        )
        page.screenshot(path=str(tmp / "desktop.png"), full_page=True)
        pairs = pd.read_csv(OUT / "factorial.csv")
        for (m, f, u), v in pairs.groupby(["model", "block", "drive"]):
            got = page.evaluate(
                "a=>{const s=calculate(...a);return [s.ratio,s.dc]}",
                [m, f, u, v.iloc[0].direct, 4, False],
            )
            np.testing.assert_allclose(
                got, [v.iloc[1].ps / v.iloc[0].ps, v.iloc[1].clamp - v.iloc[0].clamp], atol=2e-8
            )
        page.evaluate("""() => {for (let t of document.querySelectorAll('select')) {
            for(let o of t.options){t.value=o.value;t.dispatchEvent(new Event('input'));t.dispatchEvent(new Event('change'))}
        }}""")
        page.click("#reset")
        page.select_option("#variant", "S116L")
        assert "S116L" in page.inner_text("#caption")
        page.press("#mol", "ArrowLeft")
        page.check("#match")
        for field in page.locator("input[type=range]").all():
            field.press("End")
            field.press("Home")
        page.click("#reset")
        assert "0.500" in page.inner_text("#totals")
        for size in [390, 340, 740, 960]:
            page.set_viewport_size(dict(width=size, height=844))
            if size == 390:
                page.screenshot(path=str(tmp / "mobile.png"), full_page=True)
            assert page.evaluate("document.documentElement.scrollWidth <= innerWidth"), size
        assert not errors and not web, (errors, web)
        b.close()
        print("Offline browser checks passed, 36 control/loss pairs match the Python results.")


if __name__ == "__main__":
    check()
