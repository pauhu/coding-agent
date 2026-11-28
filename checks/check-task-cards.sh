#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Fails a task card with a blank field or a task id that is not TASK-<n>.
[ -d tasks ] || { echo "FAIL: tasks/ is missing"; exit 1; }
for f in tasks/*.md; do
  [ -e "$f" ] || continue
  case "$f" in tasks/TEMPLATE.md) continue ;; esac
  grep -q "^Task id:[[:space:]]*TASK-[0-9]" "$f" || { echo "FAIL: $f has no TASK-<n> id"; exit 1; }
  for k in Intent Requester "Files in scope" "Acceptance test name" "Expected output"; do
    grep -q "^$k:[[:space:]]*[^[:space:]]" "$f" || { echo "FAIL: $f has a blank $k"; exit 1; }
  done
done
echo "PASS: tasks/"
