#!/usr/bin/env python3
"""Record RC2 viewport fixtures, using X11 when rendering PNGs."""
import argparse
from pathlib import Path
import subprocess

from run_checks import ENGINE, ROOT


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--prepare-only", action="store_true")
    parser.add_argument("--run12", action="store_true")
    args = parser.parse_args()
    output = ROOT / ("reports/rc2/captures_run12" if args.run12 else "reports/rc2/captures")
    script = "capture_run12.gd" if args.run12 else "capture_rc2_proto.gd"
    output.mkdir(parents=True, exist_ok=True)
    command = [ENGINE, "--headless"] if args.prepare_only else [
        "xvfb-run", "-a", "-s", "-screen 0 1920x1080x24",
        "-e", str(output / "xvfb.log"), ENGINE, "--display-driver", "x11", "--audio-driver", "Dummy"
    ]
    command += ["--path", "game", "--script", "res://tests/" + script]
    if args.prepare_only:
        command += ["--", "--prepare-only"]
    log = output / ("preparation.log" if args.prepare_only else "rendering.log")
    with log.open("w") as stream:
        result = subprocess.run(command, cwd=ROOT, stdout=stream, stderr=subprocess.STDOUT, timeout=360)
    print(log.relative_to(ROOT))
    return result.returncode


if __name__ == "__main__":
    raise SystemExit(main())
