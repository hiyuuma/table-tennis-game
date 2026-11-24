"""Web build diagnosis probe 3: headed Chromium under Xvfb (real compositor),
plus in-page WebGL readback and RAF rate, to separate 'game not drawing' from
'headless screenshot artifact'."""
import threading
import time
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parents[3]
WEB_DIR = ROOT / "build/rc2/run18/final/web"
OUT = ROOT / "reports/rc2/webdiag"
PORT = 8201

READBACK_JS = """() => new Promise(resolve => {
  requestAnimationFrame(() => {
    const src = document.querySelector('#canvas');
    const c = document.createElement('canvas');
    c.width = 64; c.height = 36;
    const ctx = c.getContext('2d');
    try { ctx.drawImage(src, 0, 0, 64, 36); } catch (e) { resolve({error: String(e)}); return; }
    const d = ctx.getImageData(0, 0, 64, 36).data;
    let sum = 0, n = 64 * 36;
    for (let i = 0; i < d.length; i += 4) sum += d[i];
    const mean = sum / n;
    let varSum = 0;
    for (let i = 0; i < d.length; i += 4) varSum += (d[i] - mean) ** 2;
    resolve({mean: Math.round(mean * 10) / 10, var: Math.round(varSum / n)});
  });
})"""

FPS_JS = """() => new Promise(resolve => {
  let frames = 0;
  const start = performance.now();
  const tick = () => { frames++; if (performance.now() - start < 3000) requestAnimationFrame(tick); else resolve(frames / 3); };
  requestAnimationFrame(tick);
})"""


def log(msg):
    print(f"[{time.strftime('%H:%M:%S')}] {msg}", flush=True)


server = ThreadingHTTPServer(
    ("127.0.0.1", PORT), partial(SimpleHTTPRequestHandler, directory=str(WEB_DIR))
)
threading.Thread(target=server.serve_forever, daemon=True).start()
log(f"serving on http://127.0.0.1:{PORT}/")

with sync_playwright() as pw:
    browser = pw.chromium.launch(
        headless=False,
        executable_path="/home/hatch/.cache/ms-playwright/chromium-1254/chrome-linux64/chrome",
        args=["--enable-unsafe-swiftshader", "--no-proxy-server", "--window-size=1300,800"],
    )
    page = browser.new_page(viewport={"width": 1280, "height": 720})
    page.on("console", lambda m: log(f"console.{m.type}: {m.text[:200]}"))
    page.on("pageerror", lambda e: log(f"PAGEERROR: {str(e)[:200]}"))
    page.goto(f"http://127.0.0.1:{PORT}/", wait_until="commit", timeout=60_000)
    for _ in range(40):
        time.sleep(5)
        if not page.evaluate("!!document.querySelector('#status')"):
            break
    log("engine started (status overlay gone)")
    log(f"fps: {page.evaluate(FPS_JS)}")
    for target in (10, 30, 60, 120):
        page.wait_for_timeout(10_000 if target == 10 else (target - prev) * 1000)
        prev = target
        log(f"readback +{target}s: {page.evaluate(READBACK_JS)}")
        page.screenshot(path=OUT / f"probe3_after_{target:03d}s.png")
        log(f"screenshot probe3_after_{target:03d}s.png")
    browser.close()
server.shutdown()
log("done")
