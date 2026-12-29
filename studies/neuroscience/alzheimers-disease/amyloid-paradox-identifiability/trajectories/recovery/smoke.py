"""Offline behavior and layout checks for the four interactive experiments."""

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

    for mode in ["time", "memory", "blind", "human"]:
        page.click(f'[data-page="{mode}"]')
        check()
        page.screenshot(
            path=str(cache / f"recovery_{mode}_{width}.png"), full_page=True
        )
        if mode == "time":
            assert "59.5%" in page.inner_text("#levels")
            assert "119.2%" in page.inner_text("#levels")
            page.select_option("#tauMode", "repair")
            assert "75.4%" in page.inner_text("#levels")
            for ep in ["short", "two", "single"]:
                page.select_option("#pulse", ep)
                page.fill("#visit", "60")
                for n in ("3", "inf", "24"):
                    page.select_option("#half", n)
                    check()
                page.check("#delay")
                page.select_option("#tauMode", "previous_B")
                check()
        if mode == "memory":
            assert "-1.8 pp" in page.inner_text("#recallNumbers")
            page.select_option("#encodingMode", "ongoing")
            assert "14.5 pp" in page.inner_text("#recallNumbers")
            page.select_option("#contact", "silent")
            assert "Silent links" in page.inner_text("#recallNumbers")
        if mode == "blind":
            assert "81.6%" in page.inner_text("#accuracy")
            for key in [
                "late",
                "two",
                "recovery",
                "extended",
                "later_five",
                "early_three",
            ]:
                page.select_option("#schedule", key)
                page.select_option("#noise", "3.0")
                check()
        if mode == "human":
            assert "-3.88" in page.inner_text("#washout")
        check()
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
        print("All four experiments verified offline at 1280 and 375 pixels")
