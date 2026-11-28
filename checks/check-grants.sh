#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Fails a tool grant with a blank scope, a header that is not the expected columns, or a timeout or call cap that is not a positive whole number.
f=policy/grants.tsv
[ -f "$f" ] || { echo "FAIL: $f is missing"; exit 1; }
awk -F'\t' '
/^#/ || /^[[:space:]]*$/ { next }
!h {
  h = 1
  if (NF != 4 || $1 != "grant" || $2 != "scope" || $3 != "timeout_seconds" || $4 != "call_cap") { printf "FAIL: %s header is not grant, scope, timeout_seconds, call_cap\n", FILENAME; exit 1 }
  next
}
{
  if ($1 == "" || $2 == "") { printf "FAIL: %s line %d has a blank grant or scope\n", FILENAME, NR; exit 1 }
  if ($3 !~ /^[1-9][0-9]*$/ || $4 !~ /^[1-9][0-9]*$/) { printf "FAIL: %s line %d has no positive timeout or call cap\n", FILENAME, NR; exit 1 }
}' "$f" || exit 1
echo "PASS: $f"
