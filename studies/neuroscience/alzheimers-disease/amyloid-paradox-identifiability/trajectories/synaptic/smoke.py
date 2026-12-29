"""Offline checks for both display sizes and the four experiments."""

from playwright.sync_api import sync_playwright

from common_study import CACHE, ROOT


def check_page(page, width):
    errors = []
    page.on("pageerror", lambda e: errors.append(str(e)))
    page.goto((ROOT / "lab.html").as_uri())

    def check():
        assert not errors, errors
        assert page.evaluate("document.body.scrollWidth <= window.innerWidth")
        assert page.evaluate(
            "!(/NaN|undefined|Infinity/.test(document.querySelector('section:not([hidden])').innerHTML))"
        )

    for mode in ["human", "recovery", "snap", "forecast"]:
        page.click(f'[data-page="{mode}"]')
        check()
        page.screenshot(
            path=str(CACHE / f"synaptic_{mode}_{width}.png"), full_page=True
        )
        if mode == "human":
            assert "12 of 13" in page.inner_text("#pairCount")
            for n in range(3):
                page.select_option("#match", str(n))
                for i in ("0", "3"):
                    page.select_option("#control", i)
                    check()
        if mode == "recovery":
            assert "0.0340" in page.inner_text("#costs")
            assert "overlap" in page.inner_text("#memoryText")
            page.select_option("#decay", "2")
            assert "No paired" in page.inner_text("#memoryText")
            page.select_option("#decay", "8")
            assert "0.03403" in page.inner_text("#memoryStats")
            for s in ("pulse", "persistent", "late"):
                page.select_option("#shape", s)
                for m in ("natural", "tau_fixed", "fully_fixed"):
                    page.select_option("#controlMode", m)
                    check()
            page.fill("#amp", "0")
            assert "0.0000" in page.inner_text("#costs")
            page.fill("#amp", "40")
            page.fill("#month", "36")
        if mode == "snap":
            for value in ("0", "3", "7", "9", "11", "13"):
                page.select_option("#idx", value)
                for n in ("1", "6", "36"):
                    page.select_option("#frequency", n)
                    check()
            page.select_option("#view", "clinical")
        if mode == "forecast":
            assert "0.000 pp" in page.inner_text("#forecastStats")
            page.select_option("#noise", "3")
            assert "0.698 pp" in page.inner_text("#forecastStats")
            for n in ("natural", "tau_fixed", "fully_fixed"):
                page.select_option("#forwardMode", n)
                check()
        check()
    page.close()


if __name__ == "__main__":
    CACHE.mkdir(mode=0o700, exist_ok=True)
    with sync_playwright() as pw:
        browser = pw.chromium.launch(channel="chrome", headless=True)
        for w in [1280, 375]:
            check_page(
                browser.new_page(viewport={"width": w, "height": 920}, offline=True), w
            )
        browser.close()
        print("Offline Chrome checks passed at both widths")
