#!/usr/bin/env python3
"""Keep the LongPlus R2 experiment outside protected Exynos8895 source trees."""
from pathlib import Path
import json
import subprocess

ROOT = Path(__file__).resolve().parents[1]
receipt = json.loads((ROOT / "research/longplus-df777a05/protected-source.json").read_text())
for path, expected in receipt["git_objects"].items():
    actual = subprocess.check_output(["git", "rev-parse", "HEAD:" + path],
                                     cwd=ROOT, text=True).strip()
    if actual != expected:
        raise SystemExit("Protected baseline source changed: " + path)
    # Include unstaged/staged changes when running locally as well.
    subprocess.run(["git", "diff", "--exit-code", "HEAD", "--", path], cwd=ROOT, check=True)
print("PASS: native drivers, DTBs, defconfig, MM, LZ4KD and EGO model match R1")
