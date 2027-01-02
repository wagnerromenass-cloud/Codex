#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../game"
mkdir -p ../build
run_godot() {
    local log="../build/$1.log"
    shift
    timeout 180 godot --headless "$@" 2>&1 | tee "$log"
    if grep -Eq 'SCRIPT ERROR:|ERROR:|^FAIL ' "$log"; then exit 1; fi
}
godot --version | grep -F '4.7.2.stable.official.ed1daf0bf'
run_godot import --import
for script in combat/*.gd lab/*.gd player/*.gd ui/*.gd tests/*.gd; do
    run_godot "check-$(basename "$script")" --check-only --script "$script"
done
run_godot startup --quit-after 60
run_godot ponte-queda --fixed-fps 60 --script ../ci/ponte_queda.gd --quit-after 1600
grep -q "^QUEDA FAILURES 0" ../build/ponte-queda.log
run_godot rocks --fixed-fps 30 --script ../ci/rei.gd
run_godot punishment --fixed-fps 60 --script ../ci/coroa_erros.gd
for fps in 30 60; do
    run_godot "ponte-$fps" --fixed-fps "$fps" --script ../ci/ponte.gd --quit-after 1100
    grep -q "^PONTE true" "../build/ponte-$fps.log"
    run_godot "coroa-$fps" --fixed-fps "$fps" --script ../ci/coroa.gd
    run_godot "ui-$fps" --fixed-fps "$fps" --script tests/bell_ui.gd --quit-after 500
    grep -E "^UI [1-9][0-9]* FAILURES 0" "../build/ui-$fps.log"
    run_godot "bells-$fps" --fixed-fps "$fps" --script tests/bells.gd --quit-after 10000
    grep -E '^BELLS [1-9][0-9]* FAILURES 0 wins=6 ' "../build/bells-$fps.log"
    run_godot "edges-$fps" --fixed-fps "$fps" --script tests/bell_edges.gd --quit-after 8000
    grep -E '^EDGES [1-9][0-9]* FAILURES 0 ' "../build/edges-$fps.log"
    run_godot "guard-$fps" --fixed-fps "$fps" --script tests/guard_motion.gd --quit-after 2200
    grep -E '^GUARD [1-9][0-9]* FAILURES 0 ' "../build/guard-$fps.log"
    run_godot "tests-$fps" --fixed-fps "$fps" --script tests/smoke.gd --quit-after 900
    grep -E '^CHECKS [1-9][0-9]* FAILURES 0$' "../build/tests-$fps.log"
    run_godot "duel-$fps" --fixed-fps "$fps" --script tests/duel.gd --quit-after 5000
    grep -E '^COMBAT [1-9][0-9]* FAILURES 0$' "../build/duel-$fps.log"
    run_godot "chapter-$fps" --fixed-fps "$fps" --script tests/chapter.gd --quit-after 13000
    grep -E '^CHAPTER [1-9][0-9]* FAILURES 0$' "../build/chapter-$fps.log"
    run_godot "trials-$fps" --fixed-fps "$fps" --script tests/trials.gd --quit-after 32000
    grep -E '^TRIALS [1-9][0-9]* FAILURES 0$' "../build/trials-$fps.log"
done
