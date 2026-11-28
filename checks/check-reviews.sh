#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Fails a review with no verdict of SHIP or REVISE, a blank commit, or the same producer and reviewer.
[ -d reviews ] || { echo "FAIL: reviews/ is missing"; exit 1; }
for f in reviews/*.md; do
  [ -e "$f" ] || continue
  case "$f" in reviews/TEMPLATE.md) continue ;; esac
  v=$(sed -n 's/^Verdict (SHIP or REVISE):[[:space:]]*//p' "$f" | sed -n 1p)
  case "$v" in SHIP|REVISE) ;; *) echo "FAIL: $f verdict is not SHIP or REVISE"; exit 1 ;; esac
  grep -q "^Commit id:[[:space:]]*[^[:space:]]" "$f" || { echo "FAIL: $f has a blank Commit id"; exit 1; }
  rv=$(sed -n 's/^Reviewer:[[:space:]]*//p' "$f" | sed -n 1p)
  pr=$(sed -n 's/^Producer:[[:space:]]*//p' "$f" | sed -n 1p)
  [ -n "$rv" ] && [ "$rv" != "$pr" ] || { echo "FAIL: $f has a blank or same reviewer and producer"; exit 1; }
done
echo "PASS: reviews/"
