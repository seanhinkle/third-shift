"""Render the real Web export and capture an input walkthrough for review.

This verifies Web startup and error-free input routing. Screenshots are evidence
for review, not a claim that a person has evaluated rhythm or enjoyment.
Run with Playwright + Chromium and Pillow installed, after exporting the project.
"""

from pathlib import Path
import os
import subprocess
import sys
import time
import urllib.request

from PIL import Image, ImageChops
from playwright.sync_api import sync_playwright


ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "build" / "browser-review"
OUTPUT.mkdir(parents=True, exist_ok=True)
errors = []


def capture(page, name):
    page.wait_for_timeout(100)  # Allow the game's next rendered frame after input.
    path = OUTPUT / f"{name}.png"
    page.screenshot(path=str(path))
    with Image.open(path) as image:
        # A failed/blank WebGL canvas must not pass merely because HTML loaded.
        colors = image.convert("RGB").getcolors(image.width * image.height)
        if colors is None or len(colors) < 20:
            raise AssertionError(f"Canvas looks blank: {name}")
        result = image.convert("RGB")
    print(f"Captured {path.name}", flush=True)
    return result


def changed(before, after, box, label, minimum=20):
    difference = ImageChops.difference(before.crop(box), after.crop(box))
    pixels = sum(1 for pixel in difference.getdata() if max(pixel) > 10)
    if pixels < minimum:
        raise AssertionError(f"Expected visible state change: {label} ({pixels} pixels)")
    print(f"Verified {label}", flush=True)


def pixel_is(image, point, expected, label):
    if max(abs(a - b) for a, b in zip(image.getpixel(point), expected)) > 3:
        raise AssertionError(f"Expected {label} at {point}; got {image.getpixel(point)}")


def save_warning_pixels(image):
    # This footer region contains only the save status, outside the New Game
    # button and the stat-effect labels. A successful write must not show LOW.
    low = (220, 139, 103)
    return sum(max(abs(a - b) for a, b in zip(image.getpixel((x, y)), low)) <= 3
               for y in range(489, 529) for x in range(566, 777))


def checkpoint_saved(page, image, phase):
    saved = page.evaluate("JSON.parse(localStorage.getItem('third-shift:user://third_shift_m2.json'))")
    if not isinstance(saved, dict) or saved.get("phase") != phase:
        raise AssertionError(f"Expected a persisted checkpoint in phase {phase}; got {saved}")
    if save_warning_pixels(image) > 2:
        raise AssertionError("A saved checkpoint incorrectly displays a save-failure warning")
    print(f"Verified checkpoint data and successful save feedback for phase {phase}", flush=True)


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
        launch = {"args": ["--use-angle=swiftshader", "--enable-unsafe-swiftshader"]}
        if os.environ.get("CHROMIUM_EXECUTABLE"):
            launch["executable_path"] = os.environ["CHROMIUM_EXECUTABLE"]
        browser = playwright.chromium.launch(**launch)
        page = browser.new_page(viewport={"width": 960, "height": 540}, device_scale_factor=1)
        page.on("pageerror", lambda error: errors.append(str(error)))
        page.on("console", lambda message: errors.append(message.text)
                if message.type == "error" or "Third Shift: balance.json" in message.text else None)
        page.goto("http://127.0.0.1:8765/", wait_until="networkidle")
        # Godot 4.8 removes its loading overlay after engine startup.
        page.locator("#status").wait_for(state="detached", timeout=90000)
        page.wait_for_timeout(500)
        home = capture(page, "00-home")
        page.keyboard.press("2")  # Coffee and cigarette.
        commute = capture(page, "00-commute")
        checkpoint_saved(page, commute, 1)
        changed(home, commute, (22, 125, 545, 392), "preparation leads to the commute", 1000)
        page.keyboard.press("1")  # Diner.
        diner = capture(page, "00-diner")
        checkpoint_saved(page, diner, 2)
        changed(commute, diner, (22, 125, 545, 392), "optional diner stop", 1000)
        page.keyboard.press("1")  # Breakfast and waitress response, then the plant.
        ready = capture(page, "01-clock-in")
        page.keyboard.press("Enter")
        page.wait_for_timeout(100)
        work = capture(page, "02-working")
        changed(ready, work, (235, 125, 725, 435), "clock-in closes the instruction panel", 1000)
        for bolt in range(4):
            page.keyboard.down("Space")
            page.wait_for_timeout(620)
            page.keyboard.up("Space")
            page.wait_for_timeout(100)
        keyboard = capture(page, "03-keyboard-part")
        changed(work, keyboard, (685, 112, 785, 155), "keyboard bolts ship a part")
        page.mouse.move(224, 242)
        page.mouse.down()
        page.wait_for_timeout(620)
        page.mouse.up()
        mouse = capture(page, "04-mouse-bolt")
        changed(keyboard, mouse, (190, 208, 260, 277), "mouse release fastens the first bolt")
        page.keyboard.press("b")
        page.wait_for_timeout(600)
        smoke = capture(page, "05-smoke-break")
        pixel_is(smoke, (180, 170), (166, 154, 103), "smoke-break side door")
        page.keyboard.press("b")
        page.wait_for_timeout(3700)
        remark = capture(page, "06-smoke-remark")
        changed(smoke, remark, (140, 320, 620, 348), "second smoke remark")
        page.wait_for_timeout(4000)
        page.keyboard.press("p")
        paused = capture(page, "07-paused")
        pixel_is(paused, (270, 190), (197, 160, 68), "pause panel")
        page.wait_for_timeout(600)
        still_paused = capture(page, "08-pause-clock")
        if paused.crop((835, 17, 938, 59)).tobytes() != still_paused.crop((835, 17, 938, 59)).tobytes():
            raise AssertionError("The displayed clock changed while paused")
        page.keyboard.press("Enter")
        page.set_viewport_size({"width": 640, "height": 360})
        page.wait_for_timeout(250)
        small_before = capture(page, "09-small-before")
        page.mouse.move(454 * 2 / 3, 242 * 2 / 3)
        page.mouse.down()
        page.wait_for_timeout(620)
        page.mouse.up()
        small_after = capture(page, "10-minimum-size")
        changed(small_before, small_after, (280, 138, 325, 184), "scaled mouse coordinates fasten bolt two")
        page.set_viewport_size({"width": 1100, "height": 720})
        page.wait_for_timeout(250)
        letterbox_before = capture(page, "11-letterbox-before")
        scale = 1100 / 960
        offset_y = (720 - 540 * scale) / 2
        page.mouse.move(224 * scale, 336 * scale + offset_y)
        page.mouse.down()
        page.wait_for_timeout(620)
        page.mouse.up()
        letterbox_after = capture(page, "12-letterbox")
        changed(letterbox_before, letterbox_after, (220, 395, 298, 476), "letterboxed mouse coordinates fasten bolt three")
        page.set_viewport_size({"width": 960, "height": 540})
        # Let the real clock reach the bell; do not install a runtime time-skip.
        for _ in range(3):
            page.wait_for_timeout(40000)
        results = capture(page, "13-results")
        pixel_is(results, (240, 103), (197, 160, 68), "results panel")
        page.keyboard.press("Enter")
        morning = capture(page, "14-morning")
        checkpoint_saved(page, morning, 4)
        changed(results, morning, (235, 125, 725, 435), "acknowledging the shift opens morning choices", 1000)
        # Exercise alternative venues from the same real, paid checkpoint.
        # Restoring this test fixture changes no runtime clock or scoring code.
        morning_checkpoint = page.evaluate("localStorage.getItem('third-shift:user://third_shift_m2.json')")
        morning_money = page.evaluate("JSON.parse(localStorage.getItem('third-shift:user://third_shift_m2.json')).money")
        for route_key, phase, chat_id, prefix, cost in [("2", 6, "bar_chat", "white-horse", 4), ("3", 7, "store_chat", "super-k", 6)]:
            if prefix == "super-k":
                page.evaluate("value => localStorage.setItem('third-shift:user://third_shift_m2.json', value)", morning_checkpoint)
                page.reload(wait_until="networkidle")
                page.locator("#status").wait_for(state="detached", timeout=90000)
                page.wait_for_timeout(150)
            page.keyboard.press(route_key)
            arrival = capture(page, "19-" + prefix + "-arrival")
            checkpoint_saved(page, arrival, phase)
            saved = page.evaluate("JSON.parse(localStorage.getItem('third-shift:user://third_shift_m2.json'))")
            if saved["money"] != morning_money:
                raise AssertionError("A venue visit charged before a purchase")
            page.keyboard.press("2")
            talked = capture(page, "20-" + prefix + "-conversation")
            checkpoint_saved(page, talked, phase)
            talked_checkpoint = page.evaluate("localStorage.getItem('third-shift:user://third_shift_m2.json')")
            if chat_id not in page.evaluate("JSON.parse(localStorage.getItem('third-shift:user://third_shift_m2.json')).used_choices"):
                raise AssertionError("Conversation use was not saved")
            page.reload(wait_until="networkidle")
            page.locator("#status").wait_for(state="detached", timeout=90000)
            page.wait_for_timeout(150)
            page.keyboard.press("2")  # Already-used conversation is disabled.
            after_repeat = capture(page, "21-" + prefix + "-resumed")
            checkpoint_saved(page, after_repeat, phase)
            if page.evaluate("localStorage.getItem('third-shift:user://third_shift_m2.json')") != talked_checkpoint:
                raise AssertionError("Repeated conversation changed the restored checkpoint")
            page.keyboard.press("3")  # A genuinely free exit.
            left = capture(page, "22-" + prefix + "-free-exit")
            checkpoint_saved(page, left, 5)
            if page.evaluate("JSON.parse(localStorage.getItem('third-shift:user://third_shift_m2.json')).money") != morning_money:
                raise AssertionError("Leaving without purchase charged money")
            page.evaluate("value => localStorage.setItem('third-shift:user://third_shift_m2.json', value)", talked_checkpoint)
            page.reload(wait_until="networkidle")
            page.locator("#status").wait_for(state="detached", timeout=90000)
            page.wait_for_timeout(150)
            page.keyboard.press("1")
            purchased = capture(page, "23-" + prefix + "-purchased")
            checkpoint_saved(page, purchased, 5)
            if page.evaluate("JSON.parse(localStorage.getItem('third-shift:user://third_shift_m2.json')).money") != morning_money - cost:
                raise AssertionError("Venue purchase did not charge exactly once")
            print(f"Verified {prefix}: free entry/exit, conversation reload and one purchase", flush=True)
        bedroom = capture(page, "15-bedroom")
        changed(morning, bedroom, (22, 125, 545, 392), "going home leads to the bedroom", 1000)
        page.keyboard.press("1")  # Daytime sleep.
        next_day = capture(page, "16-next-evening")
        checkpoint_saved(page, next_day, 0)
        changed(home, next_day, (35, 44, 450, 64), "sleep advances the day", 5)
        page.reload(wait_until="networkidle")
        page.locator("#status").wait_for(state="detached", timeout=90000)
        reloaded = capture(page, "17-checkpoint-resumed")
        if next_day.crop((35, 42, 930, 66)).tobytes() != reloaded.crop((35, 42, 930, 66)).tobytes():
            raise AssertionError("Reload did not preserve the day, money, focus and health display")
        page.keyboard.press("3")  # Free preparation route.
        page.wait_for_timeout(150)
        page.keyboard.press("2")  # Skip diner.
        page.wait_for_timeout(150)
        page.keyboard.press("Enter")
        restarted = capture(page, "14-restarted")
        if restarted.crop((685, 112, 785, 155)).tobytes() != work.crop((685, 112, 785, 155)).tobytes():
            raise AssertionError("The next shift did not restore the zero-output display")
        # A separate, fresh context denies only this game's checkpoint writes.
        # Genuine storage failure must still show a warning after the fix.
        blocked = browser.new_page(viewport={"width": 960, "height": 540}, device_scale_factor=1)
        blocked.on("pageerror", lambda error: errors.append(str(error)))
        blocked.add_init_script("""(() => {
            const original = Storage.prototype.setItem;
            Storage.prototype.setItem = function(key, value) {
                if (String(key).startsWith('third-shift:')) {
                    throw new DOMException('Test storage denial', 'QuotaExceededError');
                }
                return original.call(this, key, value);
            };
        })();""")
        blocked.goto("http://127.0.0.1:8765/", wait_until="networkidle")
        blocked.locator("#status").wait_for(state="detached", timeout=90000)
        blocked.wait_for_timeout(500)
        blocked.keyboard.press("3")
        failed_save = capture(blocked, "18-storage-denied")
        if save_warning_pixels(failed_save) <= 2:
            raise AssertionError("Denied checkpoint writes did not show a failure warning")
        if blocked.evaluate("localStorage.getItem('third-shift:user://third_shift_m2.json')") is not None:
            raise AssertionError("The denied-storage fixture unexpectedly wrote a checkpoint")
        print("Verified genuine storage failure is still reported", flush=True)
        browser.close()
    if errors:
        raise AssertionError("Web runtime errors:\n" + "\n".join(errors))
    print("Web daily cycle, input transitions, pause clock, checkpoint reload and next shift verified without runtime errors. Screenshots still need visual review.")
finally:
    server.terminate()
    try:
        server.wait(timeout=5)
    except subprocess.TimeoutExpired:
        server.kill()
        server.wait()
