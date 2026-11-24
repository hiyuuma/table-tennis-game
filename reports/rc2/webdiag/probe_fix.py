import statistics, threading, time
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from playwright.sync_api import sync_playwright

ROOT = Path('/home/hatch/workspace/table-tennis-game')
WEB_DIR = ROOT / 'build/webdebug'
OUT = ROOT / 'reports/rc2/webdiag'
PORT = 8210

def log(msg):
    print(f"[{time.strftime('%H:%M:%S')}] {msg}", flush=True)

server = ThreadingHTTPServer(("127.0.0.1", PORT), partial(SimpleHTTPRequestHandler, directory=str(WEB_DIR)))
threading.Thread(target=server.serve_forever, daemon=True).start()
log(f"serving on {PORT}")
with sync_playwright() as pw:
    browser = pw.chromium.launch(headless=True, executable_path="/home/hatch/.cache/ms-playwright/chromium-1254/chrome-linux64/chrome", args=["--enable-unsafe-swiftshader", "--no-proxy-server"])
    page = browser.new_page(viewport={"width": 1280, "height": 720})
    page.on("console", lambda m: log(f"console.{m.type}: {m.text[:220]}"))
    page.on("pageerror", lambda e: log(f"PAGEERROR: {str(e)[:220]}"))
    page.goto(f"http://127.0.0.1:{PORT}/", wait_until="commit", timeout=60_000)
    for _ in range(36):
        time.sleep(5)
        if not page.evaluate("!!document.querySelector('#status')"):
            break
    log("status gone")
    page.wait_for_timeout(20000)
    shot = OUT / "probe_fix_title.png"
    page.screenshot(path=str(shot))
    log(f"title shot saved: {shot}")
    browser.close()
server.shutdown()
log("done")
