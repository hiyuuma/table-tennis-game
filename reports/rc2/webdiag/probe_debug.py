"""Web build diagnosis probe: serve the Run 18 web export locally and watch
the Godot loading sequence with full console capture and periodic screenshots."""
import threading
import time
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parents[3]
WEB_DIR = ROOT / "build/webdebug"
OUT = ROOT / "reports/rc2/webdiag"
PORT = 8208


def log(msg):
    print(f"[{time.strftime('%H:%M:%S')}] {msg}", flush=True)


server = ThreadingHTTPServer(
    ("127.0.0.1", PORT), partial(SimpleHTTPRequestHandler, directory=str(WEB_DIR))
)
threading.Thread(target=server.serve_forever, daemon=True).start()
log(f"serving {WEB_DIR} on http://127.0.0.1:{PORT}/")

with sync_playwright() as pw:
    browser = pw.chromium.launch(
        headless=True,
        executable_path="/home/hatch/.cache/ms-playwright/chromium-1254/chrome-linux64/chrome",
        args=[
            "--enable-unsafe-swiftshader",
            "--no-proxy-server",
            "--disable-dev-shm-usage",
        ],
    )
    page = browser.new_page(viewport={"width": 1280, "height": 720})
    page.on("console", lambda m: log(f"console.{m.type}: {m.text[:300]}"))
    page.on("pageerror", lambda e: log(f"PAGEERROR: {str(e)[:300]}"))
    page.on("requestfailed", lambda r: log(f"REQFAIL: {r.url} {r.failure}"))
    page.goto(f"http://127.0.0.1:{PORT}/", wait_until="commit", timeout=60_000)
    log("page committed")

    deadline = time.time() + 600
    shot = 0
    while time.time() < deadline:
        time.sleep(15)
        try:
            state = page.evaluate(
                """() => {
                  const s = document.querySelector('#status');
                  const c = document.querySelector('#canvas');
                  return {
                    statusPresent: !!s,
                    statusText: s ? s.textContent.slice(0, 120) : null,
                    canvas: c ? [c.width, c.height] : null,
                  };
                }"""
            )
        except Exception as e:  # renderer gone etc.
            log(f"evaluate failed: {e}")
            break
        log(f"state: {state}")
        shot += 1
        if shot % 4 == 0:
            page.screenshot(path=OUT / f"probe_{shot:02d}.png")
            log(f"screenshot probe_{shot:02d}.png saved")
        if not state["statusPresent"]:
            page.wait_for_timeout(5000)
            page.screenshot(path=OUT / "probe_debug_title.png")
            log("STATUS GONE - title screenshot saved")
            page.wait_for_timeout(90_000)
            import threading
            res = {}
            def _ev():
                try: res["v"] = page.evaluate("1 + 1")
                except Exception as e: res["e"] = str(e)[:100]
            th = threading.Thread(target=_ev, daemon=True); th.start(); th.join(15)
            log("LIVENESS " + ("responsive " + str(res.get("v")) if "v" in res else ("BLOCKED/ERR " + res.get("e", "timeout"))))
            page.screenshot(path=str(SHOT))
        page.screenshot(path=OUT / "probe_timeout.png")
        log("TIMEOUT 600s - status overlay still present")
    browser.close()
server.shutdown()
log("done")
