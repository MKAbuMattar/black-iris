#!/usr/bin/env python3
# /// script
# requires-python = ">=3.9"
# ///
"""black-iris self-lint: the rules this skill teaches, applied to this skill.

Canonical implementation. linux/, mac/, and windows/ hold the same checks in
the shell native to each platform for machines without python3.

Run from anywhere:  python3 scripts/universal/check.py   (or: uv run ...)
Exit 0 on clean, 1 on any hit.
"""
import json
import re
import subprocess
import sys
from pathlib import Path

SKILL = Path(__file__).resolve().parents[2]
ROOT = SKILL.parents[1]
fails = []


def hit(msg):
    fails.append(msg)
    print(f"FAIL: {msg}")


def want(label, expected, actual):
    if expected != actual:
        hit(f"{label}: expected {expected}, found {actual}")


def count(pattern, text, flags=re.M):
    return len(re.findall(pattern, text, flags))


def section(text, start, end):
    m = re.search(rf"^{re.escape(start)}.*?(?=^{re.escape(end)})", text, re.S | re.M)
    return m.group(0) if m else ""


# Every byte ASCII (Cut list 1 and 9) in every text file under skills/ and hooks/, not only the skill's own; binaries
# (a NUL byte in the first 8 KB, as grep -I decides) are skipped.
text_files = sorted(p for base in (SKILL.parent, ROOT / "hooks") for p in base.rglob("*")
                    if p.is_file() and b"\0" not in p.read_bytes()[:8192])
for f in text_files:
    for i, line in enumerate(f.read_bytes().splitlines(), 1):
        if not line.isascii():
            hit(f"{f.relative_to(ROOT)}:{i}: non-ASCII byte (Cut list 1 and 9)")
        if re.match(rb"^Co-[Aa]uthored-[Bb]y:", line):
            hit(f"{f.relative_to(ROOT)}:{i}: AI trailer (Cut list 10)")

skill = (SKILL / "SKILL.md").read_text(encoding="utf-8")
want("shape rules", 10, count(r"^\d+\. \*\*", section(skill, "## Shape", "## Build")))
want("build rules", 5, count(r"^\d+\. \*\*", section(skill, "## Build", "## Cut list")))
want("cut list items", 10, count(r"^\d+\. ", section(skill, "## Cut list", "Full catalog")))
ids = [int(n) for n in re.findall(r"^### (\d+)\. ", (SKILL / "references/deslop.md").read_text(encoding="utf-8"), re.M)]
if ids != sorted(set(ids)):
    hit("deslop pattern ids must be unique and ascending (stable ids, gaps allowed)")
ideate = (SKILL / "references/ideate.md").read_text(encoding="utf-8")
want("ideate frames", 15, count(r"^\| \*\*", section(ideate, "## Frames", "## Output")))

# The router's cost is bytes, not lines. A line budget was the old rule and it
# bought compression that cost clarity: prose got folded into 156-character
# lines to buy room for a table row. Bytes measure what the window actually
# pays, and the length cap below stops a long line from gaming it.
size = len(skill.encode("utf-8"))
if size > 16000:
    hit(f"SKILL.md is {size} bytes, over the 16000 budget (about 4k tokens)")
for i, line in enumerate(skill.splitlines(), 1):
    if len(line) > 100 and not line.startswith("|") and not line.startswith("   "):
        hit(f"SKILL.md:{i}: prose line is {len(line)} chars, over 100 (tables and indented blocks are exempt)")
m = re.search(r"^description: >\n(.*?)^license:", skill, re.S | re.M)
desc = " ".join(m.group(1).split()) if m else ""
if len(desc) > 1024:
    hit(f"description is {len(desc)} chars, over the 1024 cap")
if not desc:
    hit("description block not found")

# The Siq read-back cap is stated to the model and enforced by the script.
cap = re.search(r"^CAP = (\d+)", (SKILL / "siq/siq.py").read_text(encoding="utf-8"), re.M)
if not cap or f"{cap.group(1)} bytes" not in (SKILL / "references/siq.md").read_text(encoding="utf-8"):
    hit("siq cap in siq.py and references/siq.md disagree")

named = set(re.findall(r"`references/([a-z-]+\.md)`", skill))
# Domain entries route through references/domains.md, one hop from the
# router; they count as routed exactly like a mode the table names.
hub = SKILL / "references/domains.md"
if hub.is_file():
    named |= set(re.findall(r"`references/([a-z-]+\.md)`", hub.read_text(encoding="utf-8")))
on_disk = {p.name for p in (SKILL / "references").glob("*.md")}
for f in sorted(named - on_disk):
    hit(f"SKILL.md points at missing references/{f}")
for f in sorted(on_disk - named):
    hit(f"references/{f} exists but neither SKILL.md nor domains.md points at it")

# Mode commands: one skills/black-iris-<mode>/ per routed reference, so
# /black-iris:black-iris-<mode> exists for every mode, and each one points at a
# reference that is really there. evals.md is maintainer-only and has none.
mode_dirs = sorted(p for p in SKILL.parent.glob("black-iris-*") if p.is_dir())
pointed = set()
for d in mode_dirs:
    md = d / "SKILL.md"
    if not md.is_file():
        hit(f"{d.name}/ has no SKILL.md")
        continue
    body = md.read_text(encoding="utf-8")
    if not re.search(rf"^name: {re.escape(d.name)}$", body, re.M):
        hit(f"{d.name}/SKILL.md name does not match its folder")
    if "disable-model-invocation: true" not in body:
        hit(f"{d.name}/SKILL.md must set disable-model-invocation: true, or it doubles the router")
    for f in re.findall(r"`\.\./black-iris/references/([a-z-]+\.md)`", body):
        pointed.add(f)
        if f not in on_disk:
            hit(f"{d.name}/SKILL.md points at missing references/{f}")
for f in sorted((named - {"evals.md", "domains.md", "cut.md"}) - pointed):
    hit(f"references/{f} is routed but has no skills/black-iris-<mode>/ command")

# Each skills/black-iris-<x>/ has its Claude Code and Gemini copies, and no
# copy outlives its folder.
cmd = ROOT / "commands"
kinds = {d.name[len("black-iris-"):] for d in mode_dirs}
for k in sorted(kinds):
    for c in (f"{k}.md", f"black-iris-{k}.toml"):
        if not (cmd / c).is_file():
            hit(f"skills/black-iris-{k}/ has no commands/{c}")
for c in sorted(cmd.glob("*")):
    k = c.name.removeprefix("black-iris-").rsplit(".", 1)[0]
    if k not in kinds and k != "black-iris":
        hit(f"commands/{c.name} has no skills/black-iris-{k}/")

# Policy, from the unhobbling guidance: what a model reads states each rule
# once at normal volume, carries no verification ritual, and only shrinks.
# Code, `inline code`, "quoted text", and > quotes are exempt: that is how a
# catalog names the bad phrase without using it.
BOOST = re.compile(r"\b(MUST|NEVER|ALWAYS|CRITICAL|IMPORTANT|MANDATORY)\b")
RITUAL = re.compile(r"double[- ]check|think step by step|re-?read \w+(?: \w+)? before"
                    r"|take a deep breath", re.I)
docs = sorted([*SKILL.parent.rglob("*.md"), *cmd.glob("*.md")])
total = 0
for f in docs:
    text = f.read_text(encoding="utf-8")
    total += len(text.encode())
    fence = False
    for i, line in enumerate(text.splitlines(), 1):
        if line.lstrip().startswith("```"):
            fence = not fence
            continue
        if fence or line.lstrip().startswith(">"):
            continue
        prose = re.sub(r"`[^`]*`|\"[^\"]*\"", "", line)
        m = BOOST.search(prose) or RITUAL.search(prose)
        if m:
            hit(f"{f.relative_to(ROOT)}:{i}: '{m.group(0)}' (state the rule plainly, once)")
budget = int((SKILL / "scripts/budget").read_text().split()[0])
if total > budget:
    hit(f"model-facing markdown is {total} bytes, over the {budget} budget in scripts/budget")

# references/cut.md is the Cut list and Pre-send check for typed commands, so
# they need not load the whole router. It must match SKILL.md byte for byte.
cut = SKILL / "references/cut.md"
if cut.is_file():
    sec = skill[skill.index("## Cut list"):skill.index("## Mode handoffs")].rstrip("\n") + "\n"
    if not cut.read_text(encoding="utf-8").endswith(sec):
        hit("references/cut.md has drifted from the Cut list and Pre-send check in SKILL.md")

# Path names stay portable: a control byte or space in a name breaks a Windows
# checkout before any check can run.
for base in (SKILL.parent, ROOT / "hooks"):
    for f in base.rglob("*"):
        if not re.fullmatch(r"[A-Za-z0-9._@+-]+", f.name):
            hit(f"{str(f.relative_to(ROOT))!r}: path name is not portable")

hooks = ROOT / "hooks/hooks.json"
if hooks.exists():
    try:
        json.loads(hooks.read_text(encoding="utf-8"))
    except json.JSONDecodeError as e:
        hit(f"hooks.json is not valid JSON: {e}")
if sys.platform != "win32":
    for h in sorted((ROOT / "hooks").glob("*.sh")):
        if subprocess.run(["sh", "-n", str(h)]).returncode != 0:
            hit(f"{h.name} has a syntax error")

if not fails:
    print("clean")
sys.exit(1 if fails else 0)
