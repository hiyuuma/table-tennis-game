"""Drive the RC3 Web export on loopback using the game's QA geometry."""
import os
from pathlib import Path

from playwright.sync_api import sync_playwright


def qa(page):
    return page.evaluate("window.__TT_QA__")


def wait_page(page, name):
    page.wait_for_function("name => window.__TT_QA__?.page === name", arg=name, timeout=180_000, polling=250)


def click(page, name, scroll_offset=0):
    matches = [item for item in qa(page)["controls"] if item["name"] == name]
    assert len(matches) == 1 and not matches[0]["disabled"], (name, matches)
    item = matches[0]
    x = item["x"] + item["width"] / 2
    y = item["y"] + item["height"] / 2 - scroll_offset
    assert 0 <= x < 1280 and 0 <= y < 720, (name, item)
    page.locator("#canvas").click(position={"x": x, "y": y})


with sync_playwright() as playwright:
    browser = playwright.chromium.launch(
        executable_path=os.environ.get("RC3_CHROMIUM"),
        args=["--enable-unsafe-swiftshader", "--use-gl=angle", "--use-angle=swiftshader", "--no-proxy-server"],
    )
    page = browser.new_page(viewport={"width": 1280, "height": 720})
    errors = []
    page.on("pageerror", lambda error: errors.append(str(error)))
    def console(message):
        if message.type == "error":
            errors.append(message.text)
        print("console", message.type, message.text, flush=True)
    page.on("console", console)
    page.goto(os.environ.get("RC3_WEB_URL", "http://127.0.0.1:8193/?qa"),
              wait_until="networkidle", timeout=360_000)
    try:
        wait_page(page, "home")
    except Exception:
        print("startup", page.evaluate("""() => ({
            qa: window.__TT_QA__ ?? null,
            notice: document.querySelector("#status-notice")?.innerText,
            canvas: [document.querySelector("#canvas").width, document.querySelector("#canvas").height]
        })"""))
        raise
    print(page.evaluate("navigator.userAgent"), flush=True)
    print("startup", qa(page)["page"], flush=True)
    title = next(item for item in qa(page)["controls"] if item["name"] == "OpenTitle")
    scroll = max(0, round(title["y"] + title["height"] + 24 - 720))
    if scroll:
        page.mouse.move(1100, 600)
        page.mouse.wheel(0, 3000)
        page.wait_for_timeout(650)
    click(page, "OpenTitle", scroll)
    wait_page(page, "title")
    assert "OpenPlanning" not in {item["name"] for item in qa(page)["controls"]}
    page.wait_for_timeout(1400)
    directory = Path(os.environ["RC3_WEB_EVIDENCE"])
    page.screenshot(path=directory / "web_title.png")
    click(page, "TitleNew")
    wait_page(page, "home")
    assert "TitleNew" not in {item["name"] for item in qa(page)["controls"]}
    click(page, "OpenPlanning")
    wait_page(page, "planning")
    page.locator("#canvas").click(position={"x": 640, "y": 696})
    wait_page(page, "event")
    assert "OpenPlanning" not in {item["name"] for item in qa(page)["controls"]}
    page.wait_for_timeout(2100)
    page.screenshot(path=directory / "web_dialogue.png")
    clicks = 0
    while qa(page)["page"] == "event" and clicks < 128:
        snapshot = qa(page)
        available = [item["name"] for item in snapshot["controls"] if not item["disabled"]]
        advance = "AdvanceEvent" if "AdvanceEvent" in available else next(
            name for name in available if name.startswith("Choice_")
        )
        click(page, advance)
        clicks += 1
        page.wait_for_timeout(170)
    assert qa(page)["page"] == "result", qa(page)
    assert "AdvanceEvent" not in {item["name"] for item in qa(page)["controls"]}
    unexpected = [message for message in errors if "404" not in message]
    assert not unexpected, unexpected
    print(f"RC3 WEB PASS clicks={clicks} final={qa(page)['page']}", flush=True)
    browser.close()
