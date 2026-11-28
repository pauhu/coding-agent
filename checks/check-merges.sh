#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Fails a merge record with a blank field or a review verdict other than SHIP.
[ -d merges ] || { echo "FAIL: merges/ is missing"; exit 1; }
for f in merges/*.md; do
  [ -e "$f" ] || continue
  case "$f" in merges/TEMPLATE.md) continue ;; esac
  grep -q "^Review verdict:[[:space:]]*SHIP" "$f" || { echo "FAIL: $f has no SHIP review verdict"; exit 1; }
  for k in "Task id" "Test run" "Merged commit" "Merged by"; do
    grep -q "^$k:[[:space:]]*[^[:space:]]" "$f" || { echo "FAIL: $f has a blank $k"; exit 1; }
  done
done
echo "PASS: merges/"
