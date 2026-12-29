"""Optional regression tests for the offline UI against the independent Python integration."""

import json
from pathlib import Path

import numpy as np
from playwright.sync_api import sync_playwright

from model import single

here = Path(__file__).resolve().parent
cache = here.parent / "private"
examples = json.loads((here / "results" / "examples.json").read_text())
cache.mkdir(exist_ok=True, mode=0o700)
with sync_playwright() as pw:
    browser = pw.chromium.launch(channel="chrome", headless=True)
    page = browser.new_page(viewport={"width": 1280, "height": 920})
    errors = []
    page.on("pageerror", lambda e: errors.append(str(e)))
    page.goto((here / "lab.html").as_uri())
    assert not errors, errors

    def verify():
        assert not errors, errors
        assert page.evaluate("document.body.scrollWidth <= window.innerWidth")
        assert page.evaluate(
            "(!/NaN|undefined|Infinity/.test(document.querySelector('svg').innerHTML))"
        )

    def compare():
        p = page.evaluate("p")
        for js, scenario in [
            ("early", {}),
            ("late", {"start": 18}),
            ("off", {"stop": 18}),
        ]:
            ref = single(p, **scenario)
            actual = page.evaluate("state." + js)
            for key, vals in ref.items():
                if key == "time":
                    continue
                np.testing.assert_allclose(vals, [v[key] for v in actual], atol=2e-10)

    for case in ["reference", "matched"]:
        page.select_option("#case", case)
        compare()
        for name in ["stress_tau", "primary"]:
            observed = page.evaluate(f"state.early[36].{name}-state.late[36].{name}")
            assert abs(observed - examples[case]["models"][name]["ole"][-1]) < 1e-10
    ab = json.loads((here / "results" / "ablations.json").read_text())
    for key in [
        "no_tau_entry",
        "no_soluble_signal",
        "no_direct_plaque_signal",
        "no_tau_feedback",
        "no_synapse_drive_to_R",
        "no_spread",
        "both_inputs_off",
        "intact",
    ]:
        page.select_option("#cut", key)
        for name in ["primary", "stress_tau"]:
            value = page.evaluate(f"state.early[36].{name}-state.late[36].{name}")
            assert abs(value - ab[key][name]["fixed_ole"][-1]) < 1e-10
    for w in [1280, 375]:
        page.set_viewport_size({"width": w, "height": 920})
        for tab in ["pools", "tau", "gap", "arms", "stop"]:
            page.click(f'[data-tab="{tab}"]')
            verify()
            page.screenshot(path=str(cache / f"dual_{tab}_{w}.png"), full_page=True)
            if tab == "arms":
                for choice in ["primary", "stress_tau"]:
                    page.select_option("#arm", choice)
                    for key in ["core_linear", "smooth", "switch"]:
                        page.select_option("#base", key)
                        v = examples["matched"]["models"][choice]["arms"][key]["early"][
                            -1
                        ]
                        assert f"{v:.2f}" in page.inner_text("#numbers")
                        verify()
            if tab == "stop":
                for k, v in [
                    ("wash", "6"),
                    ("capture", "3"),
                    ("rho", "0.25"),
                    ("growth", "0.5"),
                    ("feedback", "0.4"),
                    ("ht", "2"),
                    ("hs", "0.25"),
                ]:
                    page.locator("#" + k).fill(v)
                    verify()
                compare()
                page.click("#reset")
        for k in ["same", "inactive", "weak", "reset"]:
            page.click("#" + k)
            verify()
    browser.close()
    print("Both desktop and mobile layouts passed, including JS/Python path parity.")
