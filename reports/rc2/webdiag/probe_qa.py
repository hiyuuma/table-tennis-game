import threading, time
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from playwright.sync_api import sync_playwright

ROOT = Path('/home/hatch/workspace/table-tennis-game')
PORT = 8215
def log(msg):
    print(f"[{time.strftime('%H:%M:%S')}] {msg}", flush=True)
server = ThreadingHTTPServer(("127.0.0.1", PORT), partial(SimpleHTTPRequestHandler, directory=str(ROOT / 'build/webfixed')))
threading.Thread(target=server.serve_forever, daemon=True).start()
with sync_playwright() as pw:
    browser = pw.chromium.launch(headless=True, executable_path="/home/hatch/.cache/ms-playwright/chromium-1254/chrome-linux64/chrome", args=["--enable-unsafe-swiftshader", "--no-proxy-server"])
    page = browser.new_page(viewport={"width": 1280, "height": 720})
    page.on("console", lambda m: log(f"console.{m.type}: {m.text[:250]}"))
    page.on("pageerror", lambda e: log(f"PAGEERROR: {str(e)[:250]}"))
    page.goto(f"http://127.0.0.1:{PORT}/?qa", wait_until="commit", timeout=60_000)
    log("direct JS check: " + str(page.evaluate("new URLSearchParams(location.search).has('qa')")))
    for _ in range(36):
        time.sleep(5)
        if not page.evaluate("!!document.querySelector('#status')"):
            break
    page.wait_for_timeout(20000)
    log("__TT_QA__ type: " + str(page.evaluate("typeof window.__TT_QA__")))
    page.screenshot(path=str(ROOT / 'reports/rc2/webdiag/verify_qa2.png'))
    browser.close()
server.shutdown()
log("done")
