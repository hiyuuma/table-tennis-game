#!/usr/bin/env python3
"""Record Run 11 viewport fixtures and, when X11 is available, render PNGs."""
import argparse
from pathlib import Path
import subprocess

from run_checks import ENGINE, ROOT


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--prepare-only", action="store_true")
    args = parser.parse_args()
    output = ROOT / "reports/rc2/captures"
    output.mkdir(parents=True, exist_ok=True)
    command = [ENGINE, "--headless"] if args.prepare_only else [
        "xvfb-run", "-a", "-s", "-screen 0 1920x1080x24",
        "-e", str(output / "xvfb.log"), ENGINE, "--display-driver", "x11", "--audio-driver", "Dummy"
    ]
    command += ["--path", "game", "--script", "res://tests/capture_rc2_proto.gd"]
    if args.prepare_only:
        command += ["--", "--prepare-only"]
    log = output / ("preparation.log" if args.prepare_only else "rendering.log")
    with log.open("w") as stream:
        result = subprocess.run(command, cwd=ROOT, stdout=stream, stderr=subprocess.STDOUT, timeout=120)
    print(log.relative_to(ROOT))
    return result.returncode


if __name__ == "__main__":
    raise SystemExit(main())
