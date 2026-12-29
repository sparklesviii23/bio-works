"""Local browser QA. Exercise all controls offline and cross-check JS against the Python solver."""

from pathlib import Path
import numpy as np
from playwright.sync_api import sync_playwright
from common import ROOT
from mechanism import Case, compare
from dataclasses import asdict
from experiments import conditions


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
        assert page.locator("svg").count() == 7
        assert page.evaluate(
            'new Set([...document.querySelectorAll("[id]")].map(n=>n.id)).size == document.querySelectorAll("[id]").length'
        )
        page.screenshot(path=str(tmp / "desktop.png"), full_page=True)
        cases = list(conditions().values()) + [
            dict(
                iso=0.3,
                loss=0.56,
                archive=0.03,
                apo="Ch",
                r47=1,
                overlap=0.5,
                ambient=1200,
                gate=0.27,
                brake=0.3,
                psen="N141I",
                ano=0.3,
                route="calcium",
                ip=1.2,
                c3=1.7,
                tax=0.25,
                template=0.81,
                neural=0.01,
                release=0.06,
            )
        ]
        for vals in cases:
            p = Case(**vals)
            got = page.evaluate("p=>compare(p,D.default)", asdict(p))
            want = compare(p, Case())
            for key in want:
                np.testing.assert_allclose(
                    got[key], want[key], rtol=1.0e-9, atol=1.0e-9, err_msg=key
                )
        page.select_option("#apo", value="Ch")
        for tag in page.locator("select").all():
            for opt in tag.locator("option").all():
                tag.select_option(value=opt.get_attribute("value"))
        for field in page.locator("input[type=range]").all():
            field.press("End")
            field.press("Home")
        for bt in page.locator("button").all():
            bt.click()
        page.get_by_role("button", name="Combine").click()
        assert np.isclose(
            page.evaluate("window.labState.slow"), compare(Case(brake=0.2, clearance=0.4))["slow"]
        )
        page.set_viewport_size(dict(width=390, height=844))
        page.screenshot(path=str(tmp / "mobile.png"), full_page=True)
        assert page.evaluate("document.documentElement.scrollWidth <= innerWidth")
        assert not errors and not web, (errors, web)
        b.close()
        print(
            "All controls exercised. Seven line charts. Zero external requests. Python parity for",
            len(cases),
            "settings.",
        )


if __name__ == "__main__":
    check()
