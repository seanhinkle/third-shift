#!/usr/bin/env python3
"""Exercise the test-only bridge in a real WebGL Godot export, not a mock rig."""
import base64
import functools
import http.server
import io
import json
from pathlib import Path
import threading
from PIL import Image
from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'build/browser-review'
OUT.mkdir(parents=True, exist_ok=True)
handler = functools.partial(http.server.SimpleHTTPRequestHandler, directory=str(ROOT / 'build/playtest-web'))
server = http.server.ThreadingHTTPServer(('127.0.0.1', 8766), handler)
threading.Thread(target=server.serve_forever, daemon=True).start()
errors = []


def capture(page, name):
    result = page.evaluate('() => window.ThirdShiftPlaytest.capture()')
    png = base64.b64decode(result['screenshot'], validate=True)
    image = Image.open(io.BytesIO(png))
    assert image.width >= 640 and image.height >= 360
    assert len(image.getcolors(image.width * image.height)) > 20, 'Captured a blank WebGL frame'
    (OUT / f'{name}.png').write_bytes(png)
    (OUT / f'{name}.json').write_text(json.dumps(result['context'], indent=2))
    return result


try:
    with sync_playwright() as p:
        browser = p.chromium.launch(args=['--no-sandbox', '--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'])
        page = browser.new_page(viewport={'width': 960, 'height': 540})
        page.on('pageerror', lambda error: errors.append(str(error)))
        page.goto('http://127.0.0.1:8766/', wait_until='networkidle')
        page.locator('#status').wait_for(state='detached', timeout=90000)
        page.wait_for_function('!!window.ThirdShiftPlaytest?.native', timeout=15000)
        home = capture(page, '24-playtest-home')
        assert home['context']['daily']['phase'] == 0
        assert len(home['context']['build']['build_id']) == 16
        page.keyboard.press('3')
        page.wait_for_timeout(300)
        still = capture(page, '24-playtest-home-paused')
        assert still['context']['daily'] == home['context']['daily'], 'Feedback allowed a campaign choice'
        page.evaluate('window.ThirdShiftPlaytest.resume()')
        page.mouse.click(109, 250)
        page.wait_for_timeout(200)
        detail = capture(page, '24-playtest-fridge-context')
        assert detail['context']['scene_details']['response']['id'] == 'H01'
        assert detail['context']['daily']['details']['visit']['H01'] == 1
        assert 'light' in detail['context']['scene_details']['response']['text'].lower()
        page.evaluate('window.ThirdShiftPlaytest.resume()')
        page.keyboard.press('Escape')
        page.keyboard.press('3')
        page.wait_for_timeout(200)
        page.keyboard.press('2')
        page.wait_for_timeout(200)
        page.keyboard.press('Enter')
        page.wait_for_timeout(150)
        page.keyboard.down('Space')
        page.wait_for_timeout(200)
        work = capture(page, '25-playtest-assembly')
        assert work['context']['shift']['phase'] == 'WORK'
        assert work['context']['shift']['active_bolt'] >= 0
        page.keyboard.up('Space')
        page.wait_for_timeout(1700)
        frozen = capture(page, '26-playtest-assembly-paused')
        assert frozen['context']['shift'] == work['context']['shift'], 'Feedback consumed shift time or released a bolt'
        page.evaluate('window.ThirdShiftPlaytest.resume()')
        page.wait_for_timeout(250)
        resumed = capture(page, '27-playtest-resumed')
        assert resumed['context']['shift']['remaining'] < work['context']['shift']['remaining']
        assert resumed['context']['shift']['active_bolt'] == -1
        assert resumed['context']['shift']['completed_parts'] == work['context']['shift']['completed_parts']
        assert resumed['context']['daily'] == work['context']['daily']
        page.evaluate('window.ThirdShiftPlaytest.resume()')
        page.keyboard.press('p')
        # Godot drains browser input on its next frame. Observe that frame
        # before freezing the tree again, rather than racing the queued P key.
        page.evaluate('() => new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve)))')
        paused = capture(page, '28-playtest-manual-pause')
        assert paused['context']['shift']['paused']
        page.evaluate('window.ThirdShiftPlaytest.resume()')
        again = capture(page, '28-playtest-still-manual-pause')
        assert again['context']['shift']['paused']
        assert not errors, errors
        browser.close()
    print('Verified actual WebGL PNG/context capture, paused input and clock, safe resume and preserved manual pause')
finally:
    server.shutdown()
    server.server_close()
