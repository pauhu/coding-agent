#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Fails a test file that does not name a TASK-<n> id.
[ -d tests ] || { echo "FAIL: tests/ is missing"; exit 1; }
for f in tests/*; do
  [ -f "$f" ] || continue
  case "$f" in tests/TEMPLATE.md) continue ;; esac
  grep -q "TASK-[0-9]" "$f" || { echo "FAIL: $f names no TASK-<n> id"; exit 1; }
done
echo "PASS: tests/"
