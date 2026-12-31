#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT=${GODOT:-godot}
log=$(mktemp)
trap 'rm -f "$log"' EXIT
run_godot_check() {
  "$GODOT" --headless --path . "$@" 2>&1 | tee "$log"
  if grep -Eq '(SCRIPT ERROR:|ERROR:)' "$log"; then
    echo "Godot reported an error in $*" >&2
    exit 1
  fi
}
run_godot_check --editor --import --quit
for script in tests/test_*.gd; do
  echo "Running $script"
  flags=()
  if [[ "$script" == tests/test_road_loop.gd ]]; then flags=(--fixed-fps 30); fi
  run_godot_check "${flags[@]}" --script "res://$script"
done
run_godot_check --quit-after 120
