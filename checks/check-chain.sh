#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Fails a requirement (RQT-) that names no existing request (REQ-), or an approval (APR-) that names no 40-character commit.
[ -f requests.md ] || { echo "FAIL: requests.md is missing"; exit 1; }
[ -f requirements.md ] || { echo "FAIL: requirements.md is missing"; exit 1; }
[ -d approvals ] || { echo "FAIL: approvals/ is missing"; exit 1; }
awk '
FILENAME == "requests.md" && /^- REQ-/ { id = $2; sub(/:$/, "", id); reqs[id] = 1; next }
FILENAME == "requirements.md" && /^- RQT-/ {
  rqt = $2; sub(/:$/, "", rqt); n = 0; line = $0
  while (match(line, /REQ-[A-Za-z0-9-]+/)) {
    r = substr(line, RSTART, RLENGTH); line = substr(line, RSTART + RLENGTH); n++
    if (!(r in reqs)) { printf "FAIL: %s names %s, which requests.md does not list\n", rqt, r; exit 1 }
  }
  if (n == 0) { printf "FAIL: %s names no REQ- id\n", rqt; exit 1 }
}' requests.md requirements.md || exit 1
for f in approvals/APR-*.md; do
  [ -e "$f" ] || continue
  grep -Eq '^Commit:[[:space:]]*[0-9a-f]{40}[[:space:]]*$' "$f" || { echo "FAIL: $f names no 40-character commit"; exit 1; }
done
echo "PASS: chain"
