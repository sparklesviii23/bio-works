"""Optional local Chrome regression checks for the self-contained experiment."""

from pathlib import Path

from playwright.sync_api import sync_playwright

base = Path(__file__).resolve().parent
with sync_playwright() as pw:
    browser = pw.chromium.launch(channel="chrome", headless=True)
    for width in (1310, 390):
        page = browser.new_page(viewport={"width": width, "height": 940}, offline=True)
        errors = []
        page.on("pageerror", lambda err, errors=errors: errors.append(str(err)))
        page.goto((base / "lab.html").as_uri())
        assert not errors, errors

        def cells(page=page):
            return [page.locator("#" + s).inner_text() for s in ("a", "b")]

        assert cells() == ["0.339", "0.020"], cells()
        assert page.evaluate("document.documentElement.scrollWidth <= innerWidth")
        page.screenshot(
            full_page=True, path=base.parent / "private" / f"bio_{width}.png"
        )
        page.locator("summary").click()
        for key in [
            "target",
            "source",
            "access",
            "kinetic",
            "mode",
            "growth",
            "drive",
            "delay",
            "micro",
            "aria",
        ]:
            for option in page.locator("#" + key + " option").all():
                page.select_option("#" + key, option.evaluate("o=>o.value"))
                assert not errors, errors
                assert "NaN" not in page.locator("body").inner_text()
            page.click("#reset")
        page.select_option("#target", "large")
        page.locator("#rho").press("End")
        assert cells()[0] == "−0.052"
        page.select_option("#mode", "events")
        assert cells()[1] == "0.626"
        page.select_option("#delay", "195")
        assert float(cells()[1]) == 0
        page.select_option("#target", "spine8.2")
        assert cells()[0] == "0.086"
        page.select_option("#aria", "1")
        assert cells()[0] == "0.057"
        page.locator("#share").press("Home")
        assert cells() == ["−0.029", "−0.029"]
        page.click("#reset")
        assert cells() == ["0.339", "0.020"]
        assert not errors, errors
        page.close()
        print(f"Offline lab at {width}px passed")
    browser.close()
