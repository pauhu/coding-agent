#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Walks the chain in REGULATED-DELIVERY.md over the files that are present: request (REQ-) -> requirement (RQT-) -> spec section -> policy (POL-) -> test (TEST-) -> approval (APR-) -> release evidence. Fails on any link that names something that does not exist, an unwalked link, a commit mismatch, or a path leaving the repo. Empty templates print SKIP.
# Record formats (one "key: value" per line, "#" lines ignored):
#   requests.md       "- REQ-<id>: text"            requirements.md  "- RQT-<id>: text naming REQ-<id>"
#   spec.md           heading "## <n> title" or "## § <n> title"; the section body names its RQT- and POL- ids
#   policies/POL-*    "# requirements: RQT-.." and "# spec: <n>" in the file header
#   tests/*.md        "test: TEST-<id>", "spec: <n>", "commit: <40 hex>", "result: pass|fail" (TEMPLATE.md is skipped)
#   approvals/APR-*   "Commit: <40 hex>", "Tests: TEST-.. TEST-..", optional "Intent: release|<other>" (no Intent line = release intent)
#   evidence/*        "release: <version>", "approval: APR-<id>", "commit: <40 hex>", "policies: POL-.."
ROOT=$(pwd -P) || exit 1
cd "$ROOT" || exit 1
fail() { echo "FAIL: $1"; exit 1; }
inside() { r=$(realpath -e -- "$1" 2>/dev/null) || return 1; [ -f "$r" ] || return 1; case "$r" in "$ROOT"/*) return 0 ;; *) return 1 ;; esac; }
for f in requests.md requirements.md; do [ -f "$f" ] || fail "$f is missing"; done
[ -d approvals ] || fail "approvals/ is missing"
set -f
# list prints one path per line; callers read it with "while IFS= read -r", never word splitting. Filenames that contain a newline cannot be listed one per line, so they are rejected explicitly with a FAIL line (see the loop below).
list() { [ -d "$1" ] || return 0; find "$1" -mindepth 1 -maxdepth 1 ! -name TEMPLATE.md ! -name .gitkeep | LC_ALL=C sort; }
LF=$(mktemp) || exit 1; F=$(mktemp) || exit 1; trap 'rm -f "$F" "$LF"' EXIT
NL='
'
for d in approvals policies tests evidence; do
  if [ -d "$d" ] && [ -n "$(find "$d" -mindepth 1 -maxdepth 1 -name "*$NL*" | sed -n 1p)" ]; then fail "$d/ holds a filename containing a newline, which this check rejects"; fi
  list "$d" > "$LF"
  while IFS= read -r x; do inside "$x" || fail "$x is not a file inside the repository"; done < "$LF"
done
nreq=$(grep -Ec '^- REQ-' requests.md); nrqt=$(grep -Ec '^- RQT-' requirements.md)
if [ "$nreq" -eq 0 ] && [ "$nrqt" -eq 0 ] && [ -z "$(list approvals)$(list policies)$(list tests)$(list evidence)" ]; then
  echo "SKIP: no request, requirement or record yet (empty template, nothing walked)"; exit 0
fi
H40='^[0-9a-f]{40}$'
val() { sed -n "s/^$2:[[:space:]]*\\(.*[^[:space:]]\\)[[:space:]]*\$/\\1/p" "$1" | sed -n 1p; }
sed -n 's/^- REQ-\([^ :]*\):.*/REQ REQ-\1/p' requests.md >> "$F"
awk '/^- RQT-/ { id = $2; sub(/:$/, "", id); line = $0; sub(/^- RQT-[^ ]* */, "", line)
  while (match(line, /REQ-[A-Za-z0-9-]*[A-Za-z0-9]/)) { print "RQ", id, substr(line, RSTART, RLENGTH); line = substr(line, RSTART + RLENGTH) }
  print "RQT", id }' requirements.md >> "$F"
if [ ! -f spec.md ]; then fail "spec.md is missing but requirements or records exist"; fi
if [ -f spec.md ]; then
  awk '/^##+[ \t]+(§[ \t]*)?[0-9]/ { sec = $0; sub(/^##+[ \t]+(§[ \t]*)?/, "", sec); sub(/[ \t].*$/, "", sec); sub(/\.$/, "", sec); print "SEC", sec; next }
  sec != "" && !/^[ \t]*<!--/ { line = $0
    while (match(line, /RQT-[A-Za-z0-9-]*[A-Za-z0-9]/)) { print "SR", sec, substr(line, RSTART, RLENGTH); line = substr(line, RSTART + RLENGTH) }
    line = $0
    while (match(line, /POL-[A-Za-z0-9-]*[A-Za-z0-9]/)) { print "SP", sec, substr(line, RSTART, RLENGTH); line = substr(line, RSTART + RLENGTH) } }' spec.md >> "$F"
fi
list policies > "$LF"
while IFS= read -r f; do
  b=${f##*/}; p=${b%%.*}
  case "$p" in POL-?*) ;; *) fail "$f is not named POL-<id>" ;; esac
  echo "POL $p" >> "$F"
  sed -n 's/^#[[:space:]]*requirements:[[:space:]]*//p' "$f" | tr ' ,' '\n\n' | sed '/^$/d' | sed "s/^/PR $p /" >> "$F"
  sed -n 's/^#[[:space:]]*spec:[[:space:]]*//p' "$f" | tr ' ,' '\n\n' | sed '/^$/d' | sed "s/^/PS $p /" >> "$F"
  grep -Eq '^#[[:space:]]*requirements:[[:space:]]*[^[:space:]]' "$f" || fail "$f names no requirements (# requirements: RQT-..)"
  grep -Eq '^#[[:space:]]*spec:[[:space:]]*[^[:space:]]' "$f" || fail "$f names no spec section (# spec: <n>)"
done < "$LF"
list tests > "$LF"
while IFS= read -r f; do
  t=$(val "$f" test); s=$(val "$f" spec); c=$(val "$f" commit); r=$(val "$f" result)
  case "$t" in TEST-?*) ;; *) fail "$f has no test: TEST-<id> line" ;; esac
  [ -n "$s" ] || fail "$f names no spec section (spec: <n>)"
  printf '%s\n' "$c" | grep -Eq "$H40" || fail "$f names no 40-character commit"
  case "$r" in pass|fail) ;; *) fail "$f result must be pass or fail" ;; esac
  echo "TEST $t $s $c $r" >> "$F"
done < "$LF"
list approvals > "$LF"
while IFS= read -r f; do
  b=${f##*/}; a=${b%.md}
  case "$a" in APR-?*) ;; *) fail "$f is not named APR-<id>.md" ;; esac
  c=$(val "$f" Commit)
  printf '%s\n' "$c" | grep -Eq "$H40" || fail "$f names no 40-character commit"
  it=$(val "$f" Intent); [ -n "$it" ] || it=release
  it=$(printf '%s' "$it" | tr -d ' \t' | tr 'A-Z' 'a-z')
  echo "APR $a $c $it" >> "$F"
  tl=$(val "$f" Tests); [ -n "$tl" ] || fail "$f names no tests (Tests: TEST-..)"
  for t in $(printf '%s' "$tl" | tr ',' ' '); do echo "AT $a $t" >> "$F"; done
done < "$LF"
list evidence > "$LF"
while IFS= read -r f; do
  rel=$(val "$f" release); a=$(val "$f" approval); c=$(val "$f" commit); pl=$(val "$f" policies)
  [ -n "$rel" ] || fail "$f names no release"
  [ -n "$a" ] || fail "$f names no approval (approval: APR-<id>)"
  printf '%s\n' "$c" | grep -Eq "$H40" || fail "$f names no 40-character commit"
  ef=$(printf '%s' "$f" | tr ' \t' '__')
  echo "EV $ef $a $c" >> "$F"
  for p in $(printf '%s' "$pl" | tr ',' ' '); do echo "EP $ef $p" >> "$F"; done
done < "$LF"
awk '
{ k = $1 }
k == "REQ" { req[$2] = 1; next }
k == "RQT" { if ($2 in rqt) { printf "FAIL: %s is listed twice\n", $2; bad = 1; exit 1 } rqt[$2] = 1; next }
k == "RQ" { rq[$2 SUBSEP $3] = 1; rqn[$2]++; next }
k == "SEC" { if ($2 in sec) { printf "FAIL: spec.md section %s is repeated\n", $2; bad = 1; exit 1 } sec[$2] = 1; next }
k == "SR" { sr[$2] = sr[$2] " " $3; srr[$3] = 1; next }
k == "SP" { sp[$2 SUBSEP $3] = 1; spl[++nsp] = $2 " " $3; next }
k == "POL" { pol[$2] = 1; next }
k == "PR" { prl[++npr] = $2 " " $3; next }
k == "PS" { psl[++nps] = $2 " " $3; next }
k == "TEST" { if ($2 in test) { printf "FAIL: test %s is listed twice\n", $2; bad = 1; exit 1 } test[$2] = 1; tsec[$2] = $3; tcom[$2] = $4; tres[$2] = $5; next }
k == "APR" { if ($2 in apr) { printf "FAIL: approval %s is listed twice\n", $2; bad = 1; exit 1 } apr[$2] = 1; acom[$2] = $3; aint[$2] = $4; next }
k == "AT" { atl[++nat] = $2 " " $3; next }
k == "EV" { evl[++nev] = $2 " " $3 " " $4; next }
k == "EP" { epl[++nep] = $2 " " $3; next }
{ lines[++nl] = $0 }
END {
  if (bad) exit 1
  for (k in rq) { split(k, p, SUBSEP); covered[p[2]] = 1 }
  for (r in req) if (!(r in covered)) { printf "FAIL: request %s is named by no requirement (RQT-) in requirements.md\n", r; exit 1 }
  for (k in rq) { split(k, p, SUBSEP); if (!(p[2] in req)) { printf "FAIL: %s names %s, which requests.md does not list\n", p[1], p[2]; exit 1 } }
  for (r in rqt) if (!(r in rqn)) { printf "FAIL: %s names no REQ- id\n", r; exit 1 }
  for (s in sec) { n = split(sr[s], a, " "); for (i = 1; i <= n; i++) if (!(a[i] in rqt)) { printf "FAIL: spec.md section %s names %s, which requirements.md does not list\n", s, a[i]; exit 1 } }
  if ((length(rqt) > 0 || length(test) > 0 || length(pol) > 0) && length(sec) == 0) { printf "FAIL: spec.md has no numbered section but requirements, policies or tests exist\n"; exit 1 }
  for (r in rqt) if (!(r in srr)) { printf "FAIL: requirement %s is named by no spec.md section\n", r; exit 1 }
  for (s in sec) { if (!(s in sr)) { printf "FAIL: spec.md section %s names no requirement\n", s; exit 1 } hasp = 0; for (k in sp) { split(k, q, SUBSEP); if (q[1] == s) hasp = 1 } if (!hasp) { printf "FAIL: spec.md section %s names no policy\n", s; exit 1 } }
  for (pp in pol) { ok = 0; for (k in sp) { split(k, q, SUBSEP); if (q[2] == pp) ok = 1 } if (!ok) { printf "FAIL: policy %s is named by no spec.md section\n", pp; exit 1 } }
  for (s in sec) { ok = 0; for (t in test) if (tsec[t] == s) ok = 1; if (!ok) { printf "FAIL: spec.md section %s has no test\n", s; exit 1 } }
  for (i = 1; i <= nat; i++) { split(atl[i], q, " "); tapp[q[2]] = 1 }
  for (t in test) if (!(t in tapp)) { printf "FAIL: test %s is named by no approval\n", t; exit 1 }
  for (i = 1; i <= nsp; i++) { split(spl[i], p, " "); if (!(p[2] in pol)) { printf "FAIL: spec.md section %s names %s, which has no file in policies/\n", p[1], p[2]; exit 1 } }
  for (i = 1; i <= npr; i++) { split(prl[i], p, " "); if (!(p[2] in rqt)) { printf "FAIL: policy %s names %s, which requirements.md does not list\n", p[1], p[2]; exit 1 } }
  for (i = 1; i <= nps; i++) { split(psl[i], p, " "); if (!(p[2] in sec)) { printf "FAIL: policy %s names spec section %s, which spec.md does not have\n", p[1], p[2]; exit 1 } }
  for (t in test) { if (!(tsec[t] in sec)) { printf "FAIL: test %s names spec section %s, which spec.md does not have\n", t, tsec[t]; exit 1 } }
  for (i = 1; i <= nat; i++) { split(atl[i], p, " ")
    if (!(p[2] in test)) { printf "FAIL: approval %s names %s, which no tests/ record defines\n", p[1], p[2]; exit 1 }
    if (tcom[p[2]] != acom[p[1]]) { printf "FAIL: approval %s and test %s name different commits\n", p[1], p[2]; exit 1 }
    if (tres[p[2]] != "pass") { printf "FAIL: approval %s relies on test %s, whose result is not pass\n", p[1], p[2]; exit 1 } }
  for (i = 1; i <= nev; i++) { split(evl[i], p, " ")
    if (!(p[2] in apr)) { printf "FAIL: %s names approval %s, which approvals/ does not hold\n", p[1], p[2]; exit 1 }
    if (acom[p[2]] != p[3]) { printf "FAIL: %s and approval %s name different commits\n", p[1], p[2]; exit 1 } }
  for (i = 1; i <= nev; i++) { split(evl[i], p, " "); hasev[p[2]] = 1 }
  for (ap in apr) if (aint[ap] == "release" && !(ap in hasev)) { printf "FAIL: approval %s has release intent but no evidence/ record names it\n", ap; exit 1 }
  for (i = 1; i <= nep; i++) { split(epl[i], p, " "); if (!(p[2] in pol)) { printf "FAIL: %s names policy %s, which has no file in policies/\n", p[1], p[2]; exit 1 } }
}' "$F" || exit 1
echo "PASS: chain (links between the records present; not that the records are true)"
