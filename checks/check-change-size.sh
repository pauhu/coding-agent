#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Fails a merge record whose changed logic lines are not a whole number up to 400.
[ -d merges ] || { echo "FAIL: merges/ is missing"; exit 1; }
for f in merges/*.md; do
  [ -e "$f" ] || continue
  case "$f" in merges/TEMPLATE.md) continue ;; esac
  n=$(sed -n 's/^Changed logic lines:[[:space:]]*//p' "$f" | sed -n 1p)
  case "$n" in ''|*[!0-9]*) echo "FAIL: $f has no whole-number Changed logic lines"; exit 1 ;; esac
  [ "$n" -le 400 ] || { echo "FAIL: $f changes $n logic lines, above the 400 limit"; exit 1; }
done
echo "PASS: merges/"
