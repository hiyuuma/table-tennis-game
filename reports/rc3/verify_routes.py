"""Validate the recorded RC3 calendar-route results, including interrupted runs."""
from pathlib import Path
import json
import re

REPORT = Path(__file__).resolve().parent
ROOT = REPORT.parents[1]
BUILD = ROOT / "build/rc3/resume"
VERSION = json.loads((ROOT / "game/content/master/manifest.json").read_text())["content_version"]
PATH_LINE = re.compile(r"PATH (C\d\d) (romance|friendship) (.+)")
REQUIRED = {(f"C{number:02}", mode) for number in range(2, 26)
            for mode in ("romance", "friendship")}


def main():
    sources = [
        REPORT / "verification/routes48-in-progress.log",
        *sorted((REPORT / "verification").glob("route_C??.log")),
        *sorted(BUILD.glob("C??.log")),
    ]
    paths = {}
    issues = []
    failed = set()
    for source in sources:
        origin = str(source.relative_to(ROOT))
        lines = source.read_text().splitlines()
        if f"CONTENT {VERSION}" not in lines or "WINDOW GATES owners=24 failures=0" not in lines:
            continue
        if any(line.startswith(("SCRIPT ERROR", "ERROR:")) for line in lines):
            issues.append(f"{origin}: script or engine error")
            continue
        for line in lines:
            if line.startswith("FAIL "):
                fields = line.split(maxsplit=3)
                if len(fields) >= 3 and tuple(fields[1:3]) in REQUIRED:
                    failed.add(tuple(fields[1:3]))
                else:
                    issues.append(f"{origin}: {line}")
            match = PATH_LINE.fullmatch(line)
            if match is None:
                continue
            owner, mode, raw = match.groups()
            route = owner, mode
            suffix = "R" if mode == "romance" else "F"
            try:
                state = json.loads(raw)
            except json.JSONDecodeError:
                issues.append(f"{origin}: invalid PATH for {owner}/{mode}")
                continue
            if (route not in REQUIRED or state.get("ending") != f"EV_{owner}_END_{suffix}"
                    or state.get("seed") != 20261111 or state.get("save") is not True):
                issues.append(f"{origin}: invalid ending, seed or save for {owner}/{mode}")
                continue
            if route not in paths:
                paths[route] = {"owner": owner, "mode": mode, "result": state, "source": origin}
            elif paths[route]["result"] != state:
                issues.append(f"{origin}: conflicting PATH for {owner}/{mode}")
    verified = sorted(paths.keys() - failed)
    pending = sorted(REQUIRED - set(verified))
    complete = not pending and not issues
    print(json.dumps({
        "status": "PASS" if complete else "INCOMPLETE",
        "content_version": VERSION,
        "verified": len(verified),
        "pending": ["/".join(route) for route in pending],
        "failed": ["/".join(route) for route in sorted(failed)],
        "issues": issues,
        "paths": [paths[route] for route in verified],
    }, ensure_ascii=False, indent=2))
    return 0 if complete else 1


if __name__ == "__main__":
    raise SystemExit(main())
