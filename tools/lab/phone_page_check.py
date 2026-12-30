#!/usr/bin/env python3
"""Decendant: drive the phone page (/phone) in Chrome against a running app, as a phone would.

usage: phone_page_check.py URL OUTPUT_DIR
Prints PHONE OK, or PHONE FAILED with the reason, and leaves pictures.
"""
import sys

from playwright.sync_api import sync_playwright

url, out = sys.argv[1], sys.argv[2]


def tap(page, x, y):
    """A finger tap at a fraction of the mirrored screen."""
    box = page.locator("#screen").bounding_box()
    page.touchscreen.tap(box["x"] + box["width"] * x, box["y"] + box["height"] * y)


def picture(page):
    return page.evaluate("""async () => {
        const r = await fetch('/api/phone/screen?width=800');
        const b = await r.arrayBuffer();
        return [r.status, b.byteLength, Array.from(new Uint8Array(b.slice(0, 3))),
                Array.from(new Uint8Array(await crypto_free(b)))];
        function crypto_free(x) { let h = 0; for (const v of new Uint8Array(x)) h = (h * 31 + v) >>> 0;
                                  return new Uint32Array([h]).buffer; }
    }""")


with sync_playwright() as p:
    browser = None
    try:
        try:
            browser = p.chromium.launch(channel="chrome")
        except Exception:
            browser = p.chromium.launch()
        phone = browser.new_context(viewport={"width": 384, "height": 780}, device_scale_factor=2,
                                    is_mobile=True, has_touch=True)
        page = phone.new_page()
        errors = []
        page.on("pageerror", lambda e: errors.append(str(e)))
        page.goto(url + "/phone")
        page.wait_for_selector("#dot.ok", timeout=20000)
        page.screenshot(path=f"{out}/40-phone-first.png")
        for wanted in ("Turn off", "Turn on", "Turn off"):
            if page.locator("#powerText").inner_text() == wanted:
                continue
            page.locator("#power").tap()
            page.wait_for_function("t => document.getElementById('powerText').textContent === t", arg=wanted,
                                   timeout=19000)
            page.screenshot(path=f"{out}/41-phone-{wanted.replace(' ', '-').lower()}.png")
        page.locator("#remote").tap()
        page.wait_for_function("document.getElementById('screen').naturalWidth > 300", timeout=10000)
        page.wait_for_timeout(600)
        page.screenshot(path=f"{out}/42-phone-mirror.png")
        page.set_viewport_size({"width": 780, "height": 360})
        page.wait_for_timeout(800)
        page.screenshot(path=f"{out}/43-phone-mirror-sideways.png")
        before = picture(page)
        assert before[0] == 200 and before[1] > 5000 and before[2] == [255, 216, 255], before[:3]
        for spot in sys.argv[3:]:
            tap(page, *(float(v) for v in spot.split(",")))
            page.wait_for_timeout(2500)
            page.screenshot(path=f"{out}/44-phone-tap-{spot}.png")
        if sys.argv[3:]:
            assert picture(page)[3] != before[3], "the tap changed nothing on the tablet"
        count = page.evaluate("""async () => { const t = performance.now(); let n = 0;
            while (performance.now() - t < 3000) { await (await fetch('/api/phone/screen?width=1560')).blob(); n++; }
            return n / 3; }""")
        print(f"pictures per second, asking flat out alongside the page: {count:.1f}")
        page.locator("#back").tap()
        page.wait_for_timeout(400)
        page.screenshot(path=f"{out}/45-phone-simple-sideways.png")
        assert not errors, errors
        print("PHONE OK")
    except Exception as e:
        print("PHONE FAILED:", e)
    finally:
        if browser:
            browser.close()
