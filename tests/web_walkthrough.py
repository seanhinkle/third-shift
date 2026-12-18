"""Render the real Web export and capture an input walkthrough for review.

This verifies Web startup and error-free input routing. Screenshots are evidence
for review, not a claim that a person has evaluated rhythm or enjoyment.
Run with Playwright + Chromium and Pillow installed, after exporting the project.
"""

from pathlib import Path
import subprocess
import sys
import time
import urllib.request

from PIL import Image
from playwright.sync_api import sync_playwright


ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "build" / "browser-review"
OUTPUT.mkdir(parents=True, exist_ok=True)
errors = []


def capture(page, name):
    path = OUTPUT / f"{name}.png"
    page.screenshot(path=str(path))
    with Image.open(path) as image:
        # A failed/blank WebGL canvas must not pass merely because HTML loaded.
        colors = image.convert("RGB").getcolors(image.width * image.height)
        if colors is None or len(colors) < 20:
            raise AssertionError(f"Canvas looks blank: {name}")
    print(f"Captured {path.name}", flush=True)


server = subprocess.Popen([sys.executable, str(ROOT / "tools" / "serve_web.py"),
                           "--directory", str(ROOT / "build" / "web"), "--port", "8765", "--no-browser"],
                          stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
try:
    for attempt in range(50):
        if server.poll() is not None:
            raise RuntimeError("The local Web server exited before the walkthrough.")
        try:
            with urllib.request.urlopen("http://127.0.0.1:8765/", timeout=1) as response:
                assert response.status == 200
            break
        except OSError:
            time.sleep(0.1)
    else:
        raise RuntimeError("The local Web server did not start.")
    with sync_playwright() as playwright:
        browser = playwright.chromium.launch(args=["--use-angle=swiftshader", "--enable-unsafe-swiftshader"])
        page = browser.new_page(viewport={"width": 960, "height": 540}, device_scale_factor=1)
        page.on("pageerror", lambda error: errors.append(str(error)))
        page.on("console", lambda message: errors.append(message.text)
                if message.type == "error" or "Third Shift: balance.json" in message.text else None)
        page.goto("http://127.0.0.1:8765/", wait_until="networkidle")
        page.wait_for_function("document.querySelector('#status')?.style.display === 'none'", timeout=90000)
        page.wait_for_timeout(500)
        capture(page, "01-clock-in")
        page.keyboard.press("Enter")
        for bolt in range(4):
            page.keyboard.down("Space")
            page.wait_for_timeout(620)
            page.keyboard.up("Space")
            page.wait_for_timeout(100)
        capture(page, "02-keyboard-part")
        page.mouse.move(224, 242)
        page.mouse.down()
        page.wait_for_timeout(620)
        page.mouse.up()
        capture(page, "03-mouse-bolt")
        page.keyboard.press("b")
        page.wait_for_timeout(600)
        capture(page, "04-smoke-break")
        page.keyboard.press("b")
        page.wait_for_timeout(3700)
        capture(page, "05-smoke-remark")
        page.wait_for_timeout(4000)
        page.keyboard.press("p")
        capture(page, "06-paused")
        page.keyboard.press("Enter")
        page.set_viewport_size({"width": 640, "height": 360})
        page.wait_for_timeout(250)
        page.mouse.move(454 * 2 / 3, 242 * 2 / 3)
        page.mouse.down()
        page.wait_for_timeout(620)
        page.mouse.up()
        capture(page, "07-minimum-size")
        page.set_viewport_size({"width": 1100, "height": 720})
        page.wait_for_timeout(250)
        scale = 1100 / 960
        offset_y = (720 - 540 * scale) / 2
        page.mouse.move(224 * scale, 336 * scale + offset_y)
        page.mouse.down()
        page.wait_for_timeout(620)
        page.mouse.up()
        capture(page, "08-letterbox")
        page.set_viewport_size({"width": 960, "height": 540})
        # Let the real clock reach the bell; do not install a runtime time-skip.
        for _ in range(3):
            page.wait_for_timeout(40000)
        capture(page, "09-results")
        page.keyboard.press("Enter")
        page.wait_for_timeout(200)
        capture(page, "10-restarted")
        browser.close()
    if errors:
        raise AssertionError("Web runtime errors:\n" + "\n".join(errors))
    print("Web startup and input walkthrough completed without runtime errors. Screenshots need visual review.")
finally:
    server.terminate()
    try:
        server.wait(timeout=5)
    except subprocess.TimeoutExpired:
        server.kill()
        server.wait()
