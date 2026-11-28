#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Fails a merge record with a blank field, a review verdict that is not exactly SHIP or REVISE, or a verdict other than SHIP.
[ -d merges ] || { echo "FAIL: merges/ is missing"; exit 1; }
for f in merges/*.md; do
  [ -e "$f" ] || continue
  case "$f" in merges/TEMPLATE.md) continue ;; esac
  v=$(sed -n 's/^Review verdict:[[:space:]]*//p' "$f" | sed -n 1p | sed 's/[[:space:]]*$//')
  case "$v" in SHIP|REVISE) ;; *) echo "FAIL: $f has a review verdict that is not exactly SHIP or REVISE"; exit 1 ;; esac
  [ "$v" = SHIP ] || { echo "FAIL: $f has review verdict REVISE, so it cannot be merged"; exit 1; }
  for k in "Task id" "Test run" "Merged commit" "Merged by"; do
    grep -q "^$k:[[:space:]]*[^[:space:]]" "$f" || { echo "FAIL: $f has a blank $k"; exit 1; }
  done
done
echo "PASS: merges/"
