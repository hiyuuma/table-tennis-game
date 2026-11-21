"""Verify a manual save through the exported game's UI on loopback HTTP."""
import json
import os
from pathlib import Path

from playwright.sync_api import TimeoutError, sync_playwright

EVIDENCE = Path(__file__).resolve().parent
BUILD = EVIDENCE.parents[2] / "build/rc2/run18"
URL = os.environ.get("RUN18_WEB_URL", "http://127.0.0.1:8190/?qa")
CHROMIUM = os.environ.get(
    "RUN18_CHROMIUM",
    "/home/hatch/.cache/ms-playwright/chromium-1254/chrome-linux64/chrome",
)


def open_game(context):
    page = context.pages[0]
    page.on("console", lambda message: print("console", message.type, message.text))
    page.on("pageerror", lambda error: print("PAGE ERROR", error))
    page.goto(URL, wait_until="networkidle", timeout=360_000)
    try:
        page.wait_for_function("window.__TT_QA__?.page === 'home'", timeout=180_000, polling=500)
    except TimeoutError:
        print("startup", page.evaluate("""() => ({
            qa: window.__TT_QA__ ?? null,
            status: document.querySelector('#status-notice')?.innerText ?? null,
            canvas: [document.querySelector('#canvas').width, document.querySelector('#canvas').height],
            ready: document.readyState,
            visibility: document.visibilityState
        })"""))
        page.screenshot(path=EVIDENCE / "web_startup_timeout.png", timeout=30000)
        raise
    return page


def state(page):
    return page.evaluate("window.__TT_QA__")


def click(page, name):
    matches = [control for control in state(page)["controls"] if control["name"] == name]
    assert len(matches) == 1 and not matches[0]["disabled"], (name, matches)
    button = matches[0]
    page.locator("#canvas").click(position={
        "x": button["x"] + button["width"] / 2,
        "y": button["y"] + button["height"] / 2,
    })


def wait_for_page(page, name):
    page.wait_for_function("(name) => window.__TT_QA__?.page === name", arg=name)


def snapshot(page):
    return {key: state(page)[key] for key in ("day", "phase", "revision", "state_hash")}


with sync_playwright() as pw:
    def browser():
        return pw.chromium.launch_persistent_context(
            BUILD / "browser-save-final-profile", headless=True, executable_path=CHROMIUM,
            viewport={"width": 1280, "height": 720},
            args=["--enable-unsafe-swiftshader", "--use-gl=angle", "--use-angle=swiftshader", "--no-proxy-server"],
        )

    with browser() as context:
        page = open_game(context)
        print("browser", page.evaluate("navigator.userAgent"))
        initial = snapshot(page)
        page.screenshot(path=EVIDENCE / "web_home.png")
        click(page, "OpenPlanning")
        wait_for_page(page, "planning")
        page.locator("#canvas").click(position={"x": 640, "y": 696})
        page.wait_for_function("(revision) => window.__TT_QA__?.revision > revision",
                               arg=initial["revision"])
        assert state(page)["page"] == "event", state(page)
        page.screenshot(path=EVIDENCE / "web_adv.png")
        # Go back to the home screen without consuming the open scene.
        page.keyboard.press("Escape")
        page.wait_for_function("window.__TT_QA__?.page !== 'event'")
        click(page, "OpenSave")
        wait_for_page(page, "save")
        expected = snapshot(page)
        assert expected["revision"] > initial["revision"]
        click(page, "SaveSlotNow")
        page.wait_for_timeout(6000)
        page.screenshot(path=EVIDENCE / "web_saved.png")
        print("saved", json.dumps(expected))

    with browser() as context:
        page = open_game(context)
        assert snapshot(page) == initial
        click(page, "OpenSave")
        wait_for_page(page, "save")
        click(page, "LoadSlot")
        page.wait_for_timeout(1000)
        page.keyboard.press("Enter")
        page.wait_for_function("(hash) => window.__TT_QA__?.state_hash === hash",
                               arg=expected["state_hash"], timeout=15000)
        assert snapshot(page) == expected
        page.screenshot(path=EVIDENCE / "web_restored.png")
        print("PASS persistent manual1 after browser restart", json.dumps(snapshot(page)))
