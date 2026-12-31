#!/usr/bin/env python3
"""Decendant: drive the phone page (/phone) in Chrome against a running app, as a phone would.

usage: phone_page_check.py URL OUTPUT_DIR [X,Y | X,Y,TOY ...]
Each spot is a fraction of the mirrored screen to tap, or to drag up or down to TOY.
The app's own certificate is accepted here; a phone shows a warning to tap past.
Prints PHONE OK, or PHONE FAILED with the reason, and leaves pictures.
"""
import sys

from playwright.sync_api import sync_playwright

url, out = sys.argv[1], sys.argv[2]


def tap(page, x, y):
    """A finger tap at a fraction of the mirrored screen."""
    box = page.locator("#screen").bounding_box()
    page.touchscreen.tap(box["x"] + box["width"] * x, box["y"] + box["height"] * y)


def drag(page, x, y, to_y):
    box = page.locator("#screen").bounding_box()
    touch = page.context.new_cdp_session(page)
    px = box["x"] + box["width"] * x

    def send(kind, at):
        points = [] if at is None else [{"x": px, "y": box["y"] + box["height"] * at}]
        touch.send("Input.dispatchTouchEvent", {"type": kind, "touchPoints": points})
        page.wait_for_timeout(60)

    send("touchStart", y)
    for i in range(1, 11):
        send("touchMove", y + (to_y - y) * i / 10)
    send("touchEnd", None)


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
                                    is_mobile=True, has_touch=True, ignore_https_errors=True)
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
        corner = page.evaluate("""() => {
            const i = document.getElementById('screen'), c = document.createElement('canvas'), seen = new Set();
            c.width = i.naturalWidth; c.height = i.naturalHeight;
            const g = c.getContext('2d'); g.drawImage(i, 0, 0);
            const x = Math.floor(c.width * .7), y = Math.floor(c.height * .7);
            const d = g.getImageData(x, y, c.width - x, c.height - y).data;
            for (let n = 0; n < d.length; n += 4) seen.add(d[n] >> 4 << 8 | d[n + 1] >> 4 << 4 | d[n + 2] >> 4);
            return {size: [c.width, c.height], colours: seen.size}; }""")
        print("picture:", corner)
        assert corner["colours"] > 5, "the app does not fill the picture"
        before = picture(page)
        assert before[0] == 200 and before[1] > 5000 and before[2] == [255, 216, 255], before[:3]
        for spot in sys.argv[3:]:
            numbers = [float(v) for v in spot.split(",")]
            (tap if len(numbers) == 2 else drag)(page, *numbers)
            page.wait_for_timeout(2500)
            page.screenshot(path=f"{out}/44-phone-touch-{sys.argv.index(spot) - 2}.png")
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
