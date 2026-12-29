"""Check the self-contained page offline in a local browser."""

import tempfile
from pathlib import Path

from playwright.sync_api import sync_playwright

from model import Brain, Design, four, sample

HERE = Path(__file__).resolve().parent
(HERE.parent / "private").mkdir(exist_ok=True)
b = Brain()
with sync_playwright() as pw, tempfile.TemporaryDirectory() as tmp:
    browser = pw.chromium.launch(channel="chrome", headless=True)
    for width in (1310, 390):
        page = browser.new_page(viewport={"width": width, "height": 920}, offline=True)
        errors = []
        page.on("pageerror", lambda e, errors=errors: errors.append(str(e)))
        page.goto((HERE / "lab.html").as_uri())
        assert not errors, errors
        assert page.inner_text("#kept") == "20.1%"
        assert page.inner_text("#sep") == "128"
        assert page.evaluate("document.documentElement.scrollWidth <= innerWidth")
        page.screenshot(
            full_page=True, path=HERE.parent / "private" / f"fact_{width}.png"
        )
        page.click("#pulse")
        assert page.inner_text("#kept") == "20.1%"
        page.click('[data-day="189"]')
        assert page.inner_text("#kept") == "97.7%"
        page.select_option("#access", "50")
        page.select_option("#half", "42")
        page.select_option("#path", "soluble")
        page.locator("#wt").fill("65")
        page.locator("#eff").fill("70")
        r = b.run(
            Design(
                efficacy=0.70, schedule="pulse", pathway="soluble", access=0.5, half=42
            ),
            0.65,
        )
        for key in ["cdr", "sv2a", "injury", "ng"]:
            page.select_option("#out", key)
            x, y, _ = four(sample(r, key, b.steps * 189))
            actual = float(page.inner_text("#kept").rstrip("%"))
            assert abs(actual - 100 * y / x) < 0.051, (key, actual, y / x)
        with page.expect_download() as e:
            page.click("#save")
        out = Path(tmp) / "arms.csv"
        e.value.save_as(out)
        assert len(out.read_text().splitlines()) == 555
        page.select_option("#capAcc", "0.25")
        assert "100.0%" in page.inner_text("#capText")
        page.click("#reset")
        page.locator("#eff").fill("0")
        assert page.inner_text("#kept") == "100.0%"
        assert not errors, errors
        page.close()
    browser.close()
    print("Both viewports, tau switches, four readouts and CSV export passed.")
