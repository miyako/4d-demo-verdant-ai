#!/usr/bin/env python3
"""Captures the window of the 4D app whose title contains TITLE to OUT/NAME.png.

Uses the window server (Quartz) to find the window number and macOS
screencapture -l to take the picture. Needs Screen Recording permission only.
Usage: gui-capture.py OUT_DIR NAME TITLE_SUBSTRING
"""
import os
import subprocess
import sys
import time

import Quartz

out_dir, name, title = sys.argv[1], sys.argv[2], sys.argv[3]
time.sleep(0.6)
window_id = None
for w in Quartz.CGWindowListCopyWindowInfo(Quartz.kCGWindowListOptionOnScreenOnly, Quartz.kCGNullWindowID):
    if w.get("kCGWindowOwnerName") == "4D" and title in (w.get("kCGWindowName") or ""):
        window_id = w["kCGWindowNumber"]
        break
if window_id is None:
    print(f"no on-screen 4D window matching {title!r}", file=sys.stderr)
    sys.exit(2)
os.makedirs(out_dir, exist_ok=True)
path = os.path.join(out_dir, name + ".png")
result = subprocess.run(["screencapture", "-x", "-o", "-l", str(window_id), path])
if result.returncode != 0 or not os.path.exists(path):
    print(f"screencapture failed for {name}", file=sys.stderr)
    sys.exit(3)
print(path)
