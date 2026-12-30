#!/usr/bin/env python3
"""Decendant: try the phone widget on an Android emulator against a stand-in tablet.

usage: widget_check.py OUTPUT_DIR   (an emulator is running and the debug app is installed)
The stand-in answers as remotewebroute.h and /api/power/* do, including the empty reply to a
request without an admission. Prints WIDGET OK, or WIDGET FAILED with the reason.
"""
import http.server
import json
import re
import subprocess
import sys
import threading
import time

out = sys.argv[1]
APP = "io.github.fredphoesh.decendantwidget"
TOKEN = "labtokenlabtokenlabtok"
tablet = {"awake": False, "since": 0.0, "up": True, "code": False, "admission": "first", "posts": []}


class Tablet(http.server.BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def reply(self, code, body=None, headers=()):
        data = json.dumps(body).encode() if body is not None else b""
        self.send_response(code)
        for name, value in headers:
            self.send_header(name, value)
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def handle_any(self):
        body = self.rfile.read(int(self.headers.get("Content-Length") or 0))
        cookies = self.headers.get("Cookie", "")
        if not tablet["up"]:
            return self.reply(502)
        if self.path == "/web/" + TOKEN:
            return self.reply(303, None, [("Location", "/"), ("Set-Cookie",
                              f"__Host-decenza_remote={tablet['admission']}; Path=/; Secure; HttpOnly")])
        if self.path.startswith("/web/"):
            return self.reply(404)
        if f"__Host-decenza_remote={tablet['admission']};" not in cookies + ";":
            self.close_connection = True
            return None
        if self.path == "/api/auth/login":
            if json.loads(body).get("code") != "123456":
                return self.reply(401, {"error": "Invalid code"})
            return self.reply(200, {"success": True}, [("Set-Cookie", "decenza_session=in; Path=/; Secure")])
        if tablet["code"] and "decenza_session=in" not in cookies:
            return self.reply(401, {"error": "Sign in"})
        if self.command == "POST":
            tablet["posts"].append(self.path)
            tablet["awake"] = self.path.endswith("wake")
            tablet["since"] = time.time()
            return self.reply(200, {"success": True})
        warm = time.time() - tablet["since"]
        return self.reply(200, {"connected": True, "awake": tablet["awake"], "temperature": 60 + min(warm, 33),
                                "phase": "Sleep" if not tablet["awake"] else "Heating" if warm < 45 else "Ready"})

    do_GET = do_POST = handle_any


def adb(*args):
    return subprocess.run(["adb", *args], capture_output=True, timeout=60).stdout


def picture(name):
    open(f"{out}/{name}.png", "wb").write(adb("exec-out", "screencap", "-p"))


def screen():
    adb("shell", "uiautomator", "dump", "/sdcard/ui.xml")
    return adb("shell", "cat", "/sdcard/ui.xml").decode(errors="replace")


def find(pattern, seconds=30):
    """The middle of the first thing on screen whose words match."""
    end = time.time() + seconds
    while time.time() < end:
        for node in re.findall(r"<node [^>]*>", screen()):
            words = re.findall(r'(?:text|content-desc)="([^"]*)"', node)
            if any(re.search(pattern, w) for w in words):
                x1, y1, x2, y2 = map(int, re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', node).groups())
                return (x1 + x2) // 2, (y1 + y2) // 2
        time.sleep(1)
    raise AssertionError(f"nothing on screen says {pattern}")


def tap(pattern, seconds=30):
    x, y = find(pattern, seconds)
    adb("shell", "input", "tap", str(x), str(y))


def open_app(link):
    adb("shell", "am", "start", "-n", f"{APP}/.MainActivity", "--es", "link", link)


http_server = http.server.ThreadingHTTPServer(("0.0.0.0", 8890), Tablet)
threading.Thread(target=http_server.serve_forever, daemon=True).start()
good = f"http://10.0.2.2:8890/web/{TOKEN}"
try:
    adb("shell", "am", "start", "-n", f"{APP}/.MainActivity")
    find("Connect to your tablet")
    picture("1-first")
    tap("Scan the code")
    find("(?i)camera|take pictures")
    picture("2-permission")
    tap("(?i)while using the app")
    time.sleep(6)
    picture("2-scanner")
    open(f"{out}/scanner.txt", "wb").write(adb("logcat", "-d", "-t", "3000"))
    front = adb("shell", "dumpsys", "activity", "activities").decode(errors="replace")
    assert re.search("ResumedActivity.*ScanActivity", front), "the scanner did not open"
    adb("shell", "am", "force-stop", APP)
    open_app("https://login.tailscale.com/a/1234")
    find("Tailscale sign-in code")
    open_app(good.replace("lab", "bad"))
    find("Scan the code")
    tablet["code"] = True
    open_app(good + "?to=phone")
    find("authenticator")
    picture("3-code")
    tap("6-digit code")
    adb("shell", "input", "text", "123456")
    adb("shell", "input", "keyevent", "111")
    # The heading has the same words as the button.
    button = next(n for n in re.findall(r"<node [^>]*>", screen()) if 'text="Sign in"' in n and "Button" in n)
    x1, y1, x2, y2 = map(int, re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', button).groups())
    adb("shell", "input", "tap", str((x1 + x2) // 2), str((y1 + y2) // 2))
    find("Asleep")
    picture("4-connected")
    tap("Add the widget")
    time.sleep(3)
    picture("5-add")
    tap("(?i)^add (to home screen|automatically|widget)$")
    time.sleep(3)
    adb("shell", "input", "keyevent", "HOME")
    find("^Asleep$")
    picture("6-home-off")
    tap("^Asleep$")
    find("Heating", 40)
    assert tablet["posts"] == ["/api/power/wake"], tablet["posts"]
    picture("7-home-heating")
    find("^Ready$", 120)
    picture("8-home-ready")
    # The tablet forgets this phone: the widget has to come in by the link again.
    tablet["admission"] = "second"
    tap("^Ready$")
    find("^Asleep$", 40)
    assert tablet["posts"][-1] == "/api/power/sleep", tablet["posts"]
    picture("9-home-off-again")
    tablet["up"] = False
    tap("^Asleep$")
    find("^Offline$", 60)
    picture("10-home-unknown")
    tablet["up"] = True
    before = len(tablet["posts"])
    tap("^Offline$")
    find("^Asleep$", 40)
    assert len(tablet["posts"]) == before, "a tap without a known state must only look"
    print("WIDGET OK")
except Exception as e:
    picture("failed")
    open(f"{out}/failed.xml", "w").write(screen())
    print("WIDGET FAILED:", e)
finally:
    open(f"{out}/log.txt", "wb").write(
        adb("logcat", "-b", "crash", "-d") + adb("logcat", "-d", "-t", "1500"))
