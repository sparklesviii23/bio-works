"""Verify interactive behavior, offline rendering, and wide/narrow layouts."""

from pathlib import Path

from playwright.sync_api import sync_playwright

root = Path(__file__).resolve().parent
cache = root.parent / "private"


def verify(page, width):
    errors = []
    page.on("pageerror", lambda e: errors.append(str(e)))
    page.goto((root / "lab.html").as_uri())

    def check():
        assert not errors, errors
        assert page.evaluate("document.body.scrollWidth <= window.innerWidth")
        assert page.evaluate(
            "!(/NaN|undefined|Infinity/.test(document.querySelector('section:not([hidden])').innerHTML))"
        )

    for mode in ["repair", "item", "limits", "evidence"]:
        page.click(f'[data-page="{mode}"]')
        check()
        page.screenshot(
            path=str(cache / f"restoration_{mode}_{width}.png"), full_page=True
        )
        if mode == "repair":
            assert "95.8%" in page.inner_text("#bars")
            for loss in ["100", "90", "75", "60", "50", "25"]:
                page.select_option("#loss", loss)
                for place in ["same", "different", "random"]:
                    page.select_option("#partners", place)
                    check()
            for m in ["success", "exact", "after", "new", "accuracy"]:
                page.select_option("#metric", m)
                check()
        if mode == "item":
            assert "956" in page.inner_text("#rescue")
            assert "255 of 306" in page.inner_text("#itemsRead")
            page.select_option("#itemLoss", "75")
            assert "64 of 1,917" in page.inner_text("#itemsRead")
            page.select_option("#itemLoss", "100")
            assert "0 of 2,103" in page.inner_text("#itemsRead")
            assert page.locator("#examples rect").count() == 384
            page.click("#prev")
            page.click("#nextCue")
            assert page.input_value("#trial") == "2"
            for place in ["different", "same", "random"]:
                page.select_option("#place", place)
                for rule in ["blind", "template", "silent", "infer", "shuffle"]:
                    page.select_option("#rule", rule)
                    check()
            for i in [0, 10, 15, 32]:
                page.select_option("#trial", str(i))
                check()
        if mode == "limits":
            assert "-2.49" in page.inner_text("#gainRead")
            page.select_option("#gainLevel", "0.125")
            assert "+0.39" in page.inner_text("#gainRead")
            page.select_option("#gridLoss", "75")
            for num in ["50", "60", "90", "75", "25"]:
                page.select_option("#gLoss", num)
                check()
        if mode == "evidence":
            assert "99.6%" in page.inner_text("#topo")
    page.close()


if __name__ == "__main__":
    cache.mkdir(mode=0o700, exist_ok=True)
    with sync_playwright() as pw:
        browser = pw.chromium.launch(channel="chrome", headless=True)
        for width in [1280, 375]:
            verify(
                browser.new_page(
                    viewport={"width": width, "height": 920}, offline=True
                ),
                width,
            )
        browser.close()
        print("All four panels verified offline at 1280 and 375 pixels")
