#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../game"
mkdir -p ../build
for cap in 60 30 15 10 5 24 45 90 120; do
    out="../build/pace-$cap.log"
    timeout 60 godot --headless --max-fps "$cap" --script tests/pace.gd >"$out" 2>&1
    grep '^cap=' "$out"
    grep -Fx 'PACE FAILURES 0' "$out"
done
