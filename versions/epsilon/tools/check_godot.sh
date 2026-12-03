#!/bin/sh
# Godot may return 0 after a parse error; inspect its complete output as well.
set -eu
project_dir="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
report_dir="${SINAPS_CHECK_REPORT_DIR:-$project_dir/art/exports/engine-validation}"
mkdir -p "$report_dir"
for test_name in test_sprite_lab test_food_library test_reference_scene test_coordinated_head test_coordination test_directional_review test_arena_review test_arena_review_v2 test_arena_review_v3 test_arena_review_v4 test_arena_motion_path test_arena_motion_review test_web_review test_snake_motion_path test_snake_rig test_snake_skin_cloth test_snake_approved_head test_neck_shoulder; do
  report="$report_dir/$test_name.txt"
  if ! "$project_dir/tools/godot.sh" --headless --path "$project_dir" --quit-after 600 --script "res://tests/$test_name.gd" > "$report" 2>&1; then
    cat "$report"
    exit 1
  fi
  cat "$report"
  if rg -q 'SCRIPT ERROR:|ERROR:|FAIL' "$report" || ! rg -q '^PASS' "$report"; then
    exit 1
  fi
done
