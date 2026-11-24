import threading, time
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from playwright.sync_api import sync_playwright

ROOT = Path('/home/hatch/workspace/table-tennis-game')
WEB_DIR = ROOT / 'build/webfixed'
OUT = ROOT / 'reports/rc2/webdiag'
PORT = 8213

def log(msg):
    print(f"[{time.strftime('%H:%M:%S')}] {msg}", flush=True)

def wait_engine(page):
    for _ in range(36):
        time.sleep(5)
        if not page.evaluate("!!document.querySelector('#status')"):
            break
    page.wait_for_timeout(15000)

server = ThreadingHTTPServer(("127.0.0.1", PORT), partial(SimpleHTTPRequestHandler, directory=str(WEB_DIR)))
threading.Thread(target=server.serve_forever, daemon=True).start()
with sync_playwright() as pw:
    browser = pw.chromium.launch(headless=True, executable_path="/home/hatch/.cache/ms-playwright/chromium-1254/chrome-linux64/chrome", args=["--enable-unsafe-swiftshader", "--no-proxy-server"])
    ctx = browser.new_context(viewport={"width": 1280, "height": 720})
    page = ctx.new_page()
    page.on("pageerror", lambda e: log(f"PAGEERROR: {str(e)[:200]}"))
    page.goto(f"http://127.0.0.1:{PORT}/", wait_until="commit", timeout=60_000)
    wait_engine(page)
    page.mouse.click(320, 395)  # はじめから
    page.wait_for_timeout(10000)
    page.mouse.click(1224, 61)  # 保存
    page.wait_for_timeout(8000)
    page.mouse.click(640, 342)  # この枠へ保存
    page.wait_for_timeout(12000)  # write + IDBFS sync margin
    page.screenshot(path=str(OUT / "verify_after_save.png"))
    log("after-save shot")
    page.reload(wait_until="commit", timeout=60_000)
    wait_engine(page)
    page.screenshot(path=str(OUT / "verify_reloaded_title.png"))
    log("reloaded title shot")
    # ?qa deferred-eval check in a fresh page (same context)
    page2 = ctx.new_page()
    page2.on("pageerror", lambda e: log(f"QA PAGEERROR: {str(e)[:200]}"))
    page2.goto(f"http://127.0.0.1:{PORT}/?qa", wait_until="commit", timeout=60_000)
    wait_engine(page2)
    qa = page2.evaluate("typeof window.__TT_QA__")
    log(f"?qa __TT_QA__ type: {qa}")
    page2.screenshot(path=str(OUT / "verify_qa_home.png"))
    log("qa shot")
    ctx.close()
    browser.close()
server.shutdown()
log("done")
