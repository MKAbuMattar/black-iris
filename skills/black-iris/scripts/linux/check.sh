#!/usr/bin/env bash
# black-iris self-lint, bash edition. Same checks as universal/check.py.
# Uses only POSIX tools plus bash 3.2, so mac/check.sh delegates here.
set -u
cd "$(dirname "$0")/../.." || exit 1
fail=0
hit()  { printf 'FAIL: %s\n' "$1"; fail=1; }
want() { [ "$2" = "$3" ] || hit "$1: expected $2, found $3"; }
num()  { tr -d '[:space:]'; }   # BSD wc pads its output.

# Every byte ASCII (Cut list 1 and 9), in the skill and in the hooks. In the C
# locale a byte over 0x7F is neither printable nor space, on GNU and BSD grep.
inc="--include=*.md --include=*.py --include=*.sh --include=*.ps1 --include=*.json"
LC_ALL=C grep -rnI '[^[:print:][:space:]]' .. ../../hooks && hit "non-ASCII byte present (Cut list 1 and 9)"
grep -rnE $inc '^Co-[Aa]uthored-[Bb]y:' . ../../hooks && hit "AI trailer present (Cut list 10)"

# Counts this skill asserts about itself.
want "shape rules"     10 "$(awk '/^## Shape/,/^## Build/'         SKILL.md | grep -cE '^[0-9]+\. \*\*' | num)"
want "build rules"      5 "$(awk '/^## Build/,/^## Cut list/'      SKILL.md | grep -cE '^[0-9]+\. \*\*' | num)"
want "cut list items"  10 "$(awk '/^## Cut list/,/^Full catalog/'  SKILL.md | grep -cE '^[0-9]+\. ' | num)"
ids=$(grep -oE '^### [0-9]+\. ' references/deslop.md | tr -dc '0-9\n')
[ "$ids" = "$(printf '%s\n' "$ids" | sort -n | uniq)" ] || hit "deslop pattern ids must be unique and ascending"
want "ideate frames"   15 "$(awk '/^## Frames/,/^## Output/' references/ideate.md | grep -cE '^\| \*\*' | num)"

# Spec budgets.
# The router's cost is bytes, not lines. A line budget bought compression that
# cost clarity; the length cap stops a long line from gaming the byte budget.
n=$(wc -c < SKILL.md | num)
[ "$n" -le 16000 ] || hit "SKILL.md is $n bytes, over the 16000 budget (about 4k tokens)"
awk 'length($0) > 100 && $0 !~ /^\|/ && $0 !~ /^   / { print FILENAME":"NR": prose line is "length($0)" chars, over 100" }' SKILL.md | while read -r l; do hit "$l"; done
d=$(awk '/^description: >/,/^license:/' SKILL.md | sed '1d;$d' | tr -d '\n' | tr -s ' ' | wc -c | num)
[ "$d" -le 1024 ] || hit "description is $d chars, over the 1024 cap"
# The Siq read-back cap is stated to the model and enforced by the script.
cap=$(sed -n 's/^CAP = \([0-9]*\).*/\1/p' siq/siq.py)
[ -n "$cap" ] && grep -q "$cap bytes" references/siq.md || hit "siq cap in siq.py and references/siq.md disagree"

# References named in the table exist, and every reference is named.
for f in $(grep -oE '`references/[a-z-]+\.md`' SKILL.md | sed 's#`references/##; s#`##' | sort -u); do
  [ -f "references/$f" ] || hit "SKILL.md points at missing references/$f"
done
# Domain entries route through references/domains.md and count as routed.
routers="SKILL.md"; [ -f references/domains.md ] && routers="SKILL.md references/domains.md"
for f in references/*.md; do
  grep -q "\`references/$(basename "$f")\`" $routers || hit "$f exists but neither SKILL.md nor domains.md points at it"
done

# Mode commands: every routed reference has a skills/black-iris-<mode>/ folder
# that names it, and every such folder points at a reference that exists.
for d in ../black-iris-*/; do
  d=${d%/}; n=$(basename "$d")
  [ -f "$d/SKILL.md" ] || { hit "$n/ has no SKILL.md"; continue; }
  grep -q "^name: $n\$" "$d/SKILL.md" || hit "$n/SKILL.md name does not match its folder"
  grep -q 'disable-model-invocation: true' "$d/SKILL.md" || hit "$n/SKILL.md must set disable-model-invocation: true"
  for f in $(grep -oE '`\.\./black-iris/references/[a-z-]+\.md`' "$d/SKILL.md" | sed 's#.*/##; s#`##'); do
    [ -f "references/$f" ] || hit "$n/SKILL.md points at missing references/$f"
  done
done
for f in $(cat $routers | grep -oE '`references/[a-z-]+\.md`' | sed 's#`references/##; s#`##' | sort -u); do
  case $f in evals.md|domains.md|cut.md) continue ;; esac
  grep -lq "\`\.\./black-iris/references/$f\`" ../black-iris-*/SKILL.md 2>/dev/null || hit "references/$f is routed but has no skills/black-iris-<mode>/ command"
done

# Each skills/black-iris-<x>/ has its Claude Code and Gemini copies, and no
# copy outlives its folder.
for d in ../black-iris-*/; do
  k=$(basename "$d"); k=${k#black-iris-}
  for c in "$k.md" "black-iris-$k.toml"; do
    [ -f "../../commands/$c" ] || hit "skills/black-iris-$k/ has no commands/$c"
  done
done
for c in ../../commands/*; do
  k=$(basename "$c"); k=${k#black-iris-}; k=${k%.*}
  [ "$k" = black-iris ] || [ -d "../black-iris-$k" ] || hit "commands/$(basename "$c") has no skills/black-iris-$k/"
done

# Policy, from the unhobbling guidance: what a model reads states each rule
# once at normal volume, carries no verification ritual, and only shrinks.
# Code, `inline code`, "quoted text", and > quotes are exempt.
prose=$(find .. ../../commands -name '*.md' | sort | while read -r f; do
  awk -v f="$f" '/^[ \t]*```/{c=!c; next} c||/^[ \t]*>/{next}
    {l=$0; gsub(/`[^`]*`|"[^"]*"/, "", l); print f ":" NR ": " l}' "$f"
done)
policy=$( { printf '%s\n' "$prose" | grep -E '\b(MUST|NEVER|ALWAYS|CRITICAL|IMPORTANT|MANDATORY)\b'
  printf '%s\n' "$prose" | grep -iE 'double[- ]check|think step by step|re-?read [a-z]+( [a-z]+)? before|take a deep breath'; } | cut -d: -f1,2)
for p in $policy; do hit "$p: booster or ritual (state the rule plainly, once)"; done
total=$(find .. ../../commands -name '*.md' -exec cat {} + | wc -c)
budget=$(head -1 scripts/budget)
[ "$total" -le "$budget" ] || hit "model-facing markdown is $total bytes, over the $budget budget in scripts/budget"

# references/cut.md must match the Cut list and Pre-send check in SKILL.md.
if [ -f references/cut.md ]; then
  sec=$(sed -n '/^## Cut list/,/^## Mode handoffs/p' SKILL.md | sed '$d')
  n=$(printf '%s\n' "$sec" | wc -l)
  [ "$(tail -n "$n" references/cut.md)" = "$sec" ] || hit "references/cut.md has drifted from the Cut list and Pre-send check in SKILL.md"
fi

# Path names stay portable: a control byte or space breaks a Windows checkout.
bad=$(find .. ../../hooks -name '*[!A-Za-z0-9._@+-]*' | head -5)
[ -z "$bad" ] || hit "path name is not portable: $bad"

# Hook files parse.
h=../../hooks
# python3 can be the Windows Store stub, which exists and exits 49.
py=python3; for c in python3 python py; do "$c" -c 1 >/dev/null 2>&1 && { py=$c; break; }; done
[ -f "$h/hooks.json" ] && { "$py" -c 'import json,sys;json.load(open(sys.argv[1]))' "$h/hooks.json" 2>/dev/null || hit "hooks.json is not valid JSON"; }
for f in "$h"/*.sh; do sh -n "$f" || hit "$(basename "$f") has a syntax error"; done

[ "$fail" = 0 ] && echo clean
exit "$fail"
