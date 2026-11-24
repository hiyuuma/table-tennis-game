import threading, time
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from playwright.sync_api import sync_playwright

ROOT = Path('/home/hatch/workspace/table-tennis-game')
WEB_DIR = ROOT / 'build/webfixed'
OUT = ROOT / 'reports/rc2/webdiag'
PORT = 8211

def log(msg):
    print(f"[{time.strftime('%H:%M:%S')}] {msg}", flush=True)

server = ThreadingHTTPServer(("127.0.0.1", PORT), partial(SimpleHTTPRequestHandler, directory=str(WEB_DIR)))
threading.Thread(target=server.serve_forever, daemon=True).start()
with sync_playwright() as pw:
    browser = pw.chromium.launch(headless=True, executable_path="/home/hatch/.cache/ms-playwright/chromium-1254/chrome-linux64/chrome", args=["--enable-unsafe-swiftshader", "--no-proxy-server"])
    ctx = browser.new_context(viewport={"width": 1280, "height": 720})
    page = ctx.new_page()
    page.on("console", lambda m: log(f"console.{m.type}: {m.text[:200]}"))
    page.on("pageerror", lambda e: log(f"PAGEERROR: {str(e)[:200]}"))
    page.goto(f"http://127.0.0.1:{PORT}/", wait_until="commit", timeout=60_000)
    for _ in range(36):
        time.sleep(5)
        if not page.evaluate("!!document.querySelector('#status')"):
            break
    page.wait_for_timeout(15000)
    page.screenshot(path=str(OUT / "verify_title.png"))
    log("title shot")
    page.mouse.click(320, 395)  # はじめから
    page.wait_for_timeout(12000)
    page.screenshot(path=str(OUT / "verify_home.png"))
    log("home shot")
    ctx.close()
    browser.close()
server.shutdown()
log("done")
