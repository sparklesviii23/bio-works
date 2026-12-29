"""Local browser QA. Exercise all controls offline and cross-check JS against the Python solver."""

from pathlib import Path
import numpy as np
from playwright.sync_api import sync_playwright
from shared import ROOT, read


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
        assert page.locator("svg").count() == 5
        assert page.evaluate(
            'new Set([...document.querySelectorAll("[id]")].map(n=>n.id)).size == document.querySelectorAll("[id]").length'
        )
        assert page.evaluate("document.querySelector('#trialTable').innerText.includes('0.830')")
        for k, r in read("energy/results/capacity").iterrows():
            rows = read("energy/results/curves")
            sub = rows[rows.protein == r.protein]
            calculated = page.evaluate(
                "a=>a.map(t=>lipid(...t))",
                [[r.km_mM, t.atp_fraction, t.t_min] for t in sub.itertuples()],
            )
            np.testing.assert_allclose(calculated, 100 * sub[["slow_out", "fast_in"]], atol=2e-7)
        for width in [1360, 390, 340, 740, 960]:
            page.set_viewport_size(dict(width=width, height=890))
            for i in range(4):
                page.locator("[data-i]").nth(i).click()
                assert page.evaluate("document.documentElement.scrollWidth <= innerWidth"), (
                    width,
                    i,
                )
                if width in [1360, 390]:
                    page.screenshot(path=str(tmp / f"screen{width}_{i}.png"), full_page=True)
                if width != 1360:
                    continue
                for field in page.locator("article:visible select").all():
                    for j in range(field.locator("option").count()):
                        field.select_option(index=j)
                for field in page.locator("article:visible input").all():
                    field.press("End")
                    field.press("Home")
                assert "NaN" not in page.inner_text("article:visible")
                page.click("#reset")
        assert "0.754" in page.inner_text("#classification")
        page.select_option("#probe", "PCI")
        assert "0.637" in page.inner_text("#classification")
        for r in (
            read("circuits/results/roc")
            .query("probe=='PCI' and target=='volume' and repeats==1 and noise==2")
            .itertuples()
        ):
            value = page.evaluate(
                """f=>{show(3);$('noise').value=3;$('target').value='volume';$('fraction').value=[-.25,0,.1,.25,.5,1].indexOf(f);probes();return +$('classification').querySelectorAll('b')[1].innerText}""",
                r.fraction,
            )
            assert abs(value - r.auc) < 0.00051
        assert not errors and not web, (errors, web)
        b.close()
        print(
            "All four panels rendered offline, five viewport sizes, no remote requests. Lipid and ROC values match Python."
        )


if __name__ == "__main__":
    check()
