#!/bin/bash
# Verification-only: opens the Verdant project in the 4D 21.3 GUI. The project's
# onStartup and dashboard run a scripted sequence (see VD_GUIVerifyStep) that sets
# state in code and calls capture-window.py for each state. The flag file below is
# the only switch; it is removed when the run ends. Without it the app starts normally.
set -euo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$REPO/Documentation/validation/gui"
FLAG="$REPO/gui-verify.json"
FOURD_BIN="/Applications/4D 21.3 LTS (100719)/4D.app/Contents/MacOS/4D"
PYTHON="${PYTHON:-/usr/local/bin/python3}"
mkdir -p "$OUT"
printf '{"out": "%s", "script": "%s", "python": "%s"}\n' "$OUT" "$REPO/scripts/gui-capture.py" "$PYTHON" > "$FLAG"
trap 'rm -f "$FLAG"' EXIT
"$FOURD_BIN" --project "$REPO/Project/Verdant.4DProject" >/dev/null 2>&1 &
GUI_PID=$!
# Wait until this 4D process has quit (the verification sequence ends with QUIT 4D).
while kill -0 "$GUI_PID" 2>/dev/null; do sleep 2; done
echo "verification run finished; captures in $OUT"
