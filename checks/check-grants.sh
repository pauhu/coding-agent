#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Fails a tool grant with a blank scope, or a timeout or call cap that is not a whole number.
f=policy/grants.tsv
[ -f "$f" ] || { echo "FAIL: $f is missing"; exit 1; }
awk -F'\t' '
/^#/ || /^[[:space:]]*$/ { next }
!h { h = 1; next }
{
  if ($1 == "" || $2 == "") { printf "FAIL: %s line %d has a blank grant or scope\n", FILENAME, NR; exit 1 }
  if ($3 !~ /^[0-9]+$/ || $4 !~ /^[0-9]+$/) { printf "FAIL: %s line %d has no timeout or call cap\n", FILENAME, NR; exit 1 }
}' "$f" || exit 1
echo "PASS: $f"
