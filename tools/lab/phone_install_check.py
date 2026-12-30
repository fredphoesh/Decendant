#!/usr/bin/env python3
"""Decendant: enter by the safe URL, as a phone does through Tailscale, and ask Chrome whether
the phone page can be installed. Loopback stands in for Tailscale's certificate.

usage: phone_install_check.py URL TOKEN OUTPUT_DIR
"""
import json
import sys

from playwright.sync_api import sync_playwright

url, token, out = sys.argv[1:4]
IPHONE = ("Mozilla/5.0 (iPhone; CPU iPhone OS 26_0 like Mac OS X) AppleWebKit/605.1.15 "
          "(KHTML, like Gecko) Version/26.0 Mobile/15E148 Safari/604.1")

with sync_playwright() as p:
    try:
        try:
            browser = p.chromium.launch(channel="chrome")
        except Exception:
            browser = p.chromium.launch()
        phone = browser.new_context(viewport={"width": 384, "height": 780}, is_mobile=True, has_touch=True)
        page = phone.new_page()
        page.goto(f"{url}/web/{token}?to=phone")
        assert page.url == f"{url}/phone", page.url
        page.wait_for_selector("#dot.ok", timeout=20000)
        chrome = phone.new_cdp_session(page)
        manifest = chrome.send("Page.getAppManifest")
        assert not manifest.get("errors"), manifest["errors"]
        assert json.loads(manifest["data"])["start_url"] == "/phone", manifest["data"]
        problems = [e["errorId"] for e in chrome.send("Page.getInstallabilityErrors")["installabilityErrors"]]
        # Playwright's own window is always a private one, which can never install.
        problems = [e for e in problems if e != "in-incognito"]
        assert not problems, problems
        page.locator("#remote").tap()
        page.wait_for_function("document.getElementById('screen').naturalWidth > 300", timeout=10000)
        page.goto(url + "/phone")
        page.wait_for_selector("#dot.ok", timeout=20000)
        blocked = phone.request.get(url + "/api/backup/manifest").status
        assert blocked == 404, blocked
        page.screenshot(path=f"{out}/46-phone-by-link.png")
        apple = browser.new_context(user_agent=IPHONE).new_page()
        apple.goto(f"{url}/web/{token}?to=phone")
        start = apple.evaluate("fetch('/phone.webmanifest').then(r => r.json()).then(m => m.start_url)")
        assert start == f"/web/{token}?to=phone", start
        print("INSTALL OK")
    except Exception as e:
        print("INSTALL FAILED:", e)
