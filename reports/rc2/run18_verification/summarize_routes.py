"""Validate Run 18 annual route logs and write a route inventory to stdout."""
import json
from pathlib import Path

EVIDENCE = Path(__file__).resolve().parent
CONTENT = json.loads(
    (EVIDENCE.parents[2] / "game/content/master/manifest.json").read_text()
)["content_version"]
results = []
pending = []
for number in range(2, 26):
    owner = f"C{number:02}"
    log = EVIDENCE / f"annual_{owner}.log"
    lines = log.read_text().splitlines() if log.exists() else []
    passed = (
        f"CONTENT {CONTENT}" in lines
        and "WINDOW GATES owners=24 failures=0" in lines
        and not any(line.startswith(("SCRIPT ERROR", "ERROR:")) for line in lines)
    )
    for mode, suffix in (("romance", "R"), ("friendship", "F")):
        prefix = f"PATH {owner} {mode} "
        rows = []
        for line in lines:
            if line.startswith(prefix):
                try:
                    rows.append(json.loads(line.removeprefix(prefix)))
                except json.JSONDecodeError:
                    continue
        # The runner prints PATH only after every assertion for that mode.
        failed = any(line.startswith(f"FAIL {owner} {mode}") for line in lines)
        if len(rows) == 1 and passed and not failed:
            record = rows[0]
            if (record.get("ending") == f"EV_{owner}_END_{suffix}"
                    and record.get("save") is True
                    and record.get("seed") == 20261111):
                results.append({"owner": owner, "mode": mode, "log": log.name, **record})
                continue
        pending.append(f"{owner}/{mode}")

print(json.dumps({"content_version": CONTENT, "verified": len(results),
                  "pending": pending, "paths": results}, indent=2, ensure_ascii=False))
raise SystemExit(bool(pending))
