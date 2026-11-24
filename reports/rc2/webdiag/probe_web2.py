"""Web build diagnosis probe 2: after the loading overlay disappears, watch
the canvas over time to see whether the title screen actually renders."""
import threading
import time
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parents[3]
WEB_DIR = ROOT / "build/rc2/run18/final/web"
OUT = ROOT / "reports/rc2/webdiag"
PORT = 8200


def log(msg):
    print(f"[{time.strftime('%H:%M:%S')}] {msg}", flush=True)


server = ThreadingHTTPServer(
    ("127.0.0.1", PORT), partial(SimpleHTTPRequestHandler, directory=str(WEB_DIR))
)
threading.Thread(target=server.serve_forever, daemon=True).start()
log(f"serving on http://127.0.0.1:{PORT}/")

with sync_playwright() as pw:
    browser = pw.chromium.launch(
        headless=True,
        executable_path="/home/hatch/.cache/ms-playwright/chromium-1254/chrome-linux64/chrome",
        args=["--enable-unsafe-swiftshader", "--no-proxy-server"],
    )
    page = browser.new_page(viewport={"width": 1280, "height": 720})
    page.on("console", lambda m: log(f"console.{m.type}: {m.text[:200]}"))
    page.on("pageerror", lambda e: log(f"PAGEERROR: {str(e)[:200]}"))
    page.goto(f"http://127.0.0.1:{PORT}/", wait_until="commit", timeout=60_000)
    # Wait for the loading overlay to disappear (engine started).
    for _ in range(40):
        time.sleep(5)
        present = page.evaluate("!!document.querySelector('#status')")
        if not present:
            break
    log("engine started (status overlay gone)")
    elapsed = 0
    for target in (5, 20, 40, 70, 110, 160):
        page.wait_for_timeout((target - elapsed) * 1000)
        elapsed = target
        path = OUT / f"probe2_after_{target:03d}s.png"
        page.screenshot(path=path)
        log(f"screenshot {path.name}")
        if target == 40:
            page.mouse.click(640, 500)
            log("clicked center-lower (title button area)")
    browser.close()
server.shutdown()
log("done")
