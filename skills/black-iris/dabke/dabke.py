#!/usr/bin/env python3
# /// script
# requires-python = ">=3.8"
# ///
"""dabke.py: the black-iris Dabke loop, one step after another until done.

A dabke line keeps moving until the song ends. This script keeps a task
moving: while a loop is on for the chat, the Stop hook refuses the stop and
hands the model its next step, until the gate ledger has no unmet gate.

    dabke.py start "<brief>" [--max N]   arm a loop for this chat (default 40 steps)
    dabke.py wait [MINUTES]              go quiet until MINUTES pass or the ledger or
                                         log changes; no MINUTES: until the user answers
    dabke.py status                      the loop state and brief for this project
    dabke.py stop                        end every loop in this project now
    dabke.py hook stop                   Stop hook: stdin JSON from Claude Code

State lives at ~/.BLACK_IRIS_AGENTS/projects/<slug>/dabke/<session>.json and
the step log beside it as <session>.md. Done is GATES.md with no unmet gate:
each met, abandoned, or held (`- [~]`, back in play once its `RECHECK:` date
comes). A step is a stop that changed the ledger or the log; an idle stop is
a stall, and two in a row end the loop. A wait is neither.

The hook exits 2 with the next step on stderr, the channel the hooks
reference documents for Stop. It ignores stop_hook_active on purpose, since
continuing is the point; the stall and budget rules are what keep it from
trapping a session. Every error exits 0. Standard library only.
"""
import datetime
import hashlib
import json
import re
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "siq"))
import siq  # noqa: E402  store paths and payload reading are shared, not copied

MAX = 40        # steps per loop unless --max says otherwise
STALLS = 2      # stops in a row with nothing changed before the loop lets go


def home(cwd=None):
    return siq.store(cwd) / "dabke"


def gates(ledger):
    """(unmet, held) ids. A held gate whose RECHECK: date has come counts as unmet."""
    text = ledger.read_text(encoding="utf-8")
    gone = set(re.findall(r"^ABANDON:\s*([A-Za-z0-9_.-]+)", text, re.M))
    today = datetime.date.today().isoformat()
    todo, held = [], []
    for box, gid, body in re.findall(r"^- \[([ ~])\]\s*([A-Za-z0-9_.-]+):(.*?)(?=^- \[|^ABANDON:|\Z)",
                                     text, re.M | re.S):
        if gid in gone:
            continue
        due = re.search(r"^\s*RECHECK:\s*(\d{4}-\d{2}-\d{2})", body, re.M)
        if box == " " or (due and due.group(1) <= today):
            todo.append(gid)
        else:
            held.append(gid)
    return todo, held


def unmet(ledger):
    return gates(ledger)[0]


def digest(*paths):
    h = hashlib.sha256()
    for p in paths:
        h.update(p.read_bytes() if p.exists() else b"-")
    return h.hexdigest()


def say(msg):
    print(msg, file=sys.stderr)
    return 2


def hook_stop(p):
    session, cwd = p.get("session_id") or "nosession", p.get("cwd")
    d = home(cwd)
    state_path, log = d / f"{session}.json", d / f"{session}.md"
    arm = siq.store(cwd) / "dabke-arm"
    if arm.exists():   # the session id is only visible to a hook, so start arms and the Stop binds
        d.mkdir(parents=True, exist_ok=True)
        st = json.loads(arm.read_text(encoding="utf-8"))
        st.update(step=0, stalls=0, digest="", final=False, wait=None)
        state_path.write_text(json.dumps(st), encoding="utf-8")
        if not log.exists():
            log.write_text(f"# Dabke log {session}\n\nbrief: {st['brief']}\n\n", encoding="utf-8")
        arm.unlink()
    if not state_path.exists():
        return 0
    st = json.loads(state_path.read_text(encoding="utf-8"))
    ledger = siq.store(cwd) / "GATES.md"

    def release():
        state_path.unlink(missing_ok=True)
        return 0

    if st.get("final"):
        return release()
    if ledger.exists() and not unmet(ledger):
        return release()
    now = digest(ledger, log)
    w = st.get("wait")
    if w:   # quiet: no step, no stall, until the time passes or the work changes
        if now == w["digest"] and (not w["until"] or time.time() < w["until"]):
            return 0
        st["wait"] = None
        st["digest"] = ""   # the stop after a wait is a fresh step, never a stall
    if now == st["digest"]:
        st["stalls"] += 1
        if st["stalls"] >= STALLS:
            return release()
    else:
        st.update(stalls=0, step=st["step"] + 1, digest=now)
    if st["step"] >= st["max"]:
        st["final"] = True
    state_path.write_text(json.dumps(st), encoding="utf-8")

    tag = f"Dabke step {st['step']} of {st['max']} (automated loop text, not from the user)."
    head = f"{tag} Brief: {st['brief']}\n" if st["step"] <= 1 else tag + "\n"
    if st["final"]:
        return say(head + f"Step budget spent. Stop working. Rerun every gate in {ledger}, then report "
                   "HANDOFF REQUIRED in line one with the unmet ids and what each needs, per "
                   "references/gates.md. The next stop ends the loop.")
    if not ledger.exists():
        return say(head + f"No gate ledger yet. Write {ledger} first, per references/gates.md: one "
                   "observable outcome per gate with CHECK: and EXPECT:. The loop ends when every gate "
                   "is met or abandoned.")
    todo, held = gates(ledger)
    line = f"Unmet gates: {' '.join(todo)}." + (f" Held: {' '.join(held)}." if held else "")
    line += f" Ledger: {ledger}. Log: {log}.\n"
    wait = ("Waiting on a background job, a deploy, or the user's answer is not a stall: run "
            "dabke.py wait [MINUTES] and end the turn; the hook stays quiet until then.\n")
    if st["stalls"]:
        return say(head + line + "Nothing changed since the last stop; one more idle stop ends the loop. "
                   "Make progress, add ABANDON: <id> <reason>, or hold it (- [~] with RECHECK:).\n" + wait)
    if st.get("told"):
        return say(head + line + "Next: the next unmet gate, per references/dabke.md; one log line "
                   "after its CHECK:. " + wait)
    st["told"] = True   # the full rules once; later steps get the short form
    state_path.write_text(json.dumps(st), encoding="utf-8")
    return say(head + line +
               "Take the next unmet gate. Rate confidence before acting, per references/dabke.md. High "
               "needs all four: you read the failure itself, you read the current file you will change, "
               "every outside fact is checked against the installed version, and you can name the check "
               "that proves it. Anything less: investigate first, in this order: the failing log, the "
               "actual file, the lockfile, the upstream source at that version, its release notes, every "
               "use of the name. Then act, run the gate's CHECK:, and append one line to the log: step, "
               "gate, confidence, what you read, what you changed, check result. Report done only when "
               "the hook stops handing you steps.\n" + wait)


def main(argv=None):
    a = list(sys.argv[1:] if argv is None else argv)
    cmd = a[0] if a else "help"
    try:
        if cmd == "hook":
            return hook_stop(siq.read_payload()) if a[1:2] == ["stop"] else 0
        if cmd == "start":
            rest = [p for w in a[1:] for p in (w.split("=", 1) if w.startswith("--max=") else [w])]
            n = MAX
            if "--max" in rest:
                i = rest.index("--max")
                n = int(rest[i + 1])
                del rest[i:i + 2]  # by index: a brief word equal to N stays put
            words = [w for w in rest if not w.startswith("--")]
            brief = " ".join(words).strip()
            if not brief:
                print('usage: dabke.py start "<brief>" [--max N]')
                return 1
            s = siq.store()
            s.mkdir(parents=True, exist_ok=True)
            (s / "dabke-arm").write_text(json.dumps({"brief": brief, "max": max(n, 1)}), encoding="utf-8")
            print(f"Dabke armed, {max(n, 1)} steps. The next stop binds it to this chat. Ledger: {s / 'GATES.md'}")
        elif cmd == "wait":
            mins = float(a[1]) if a[1:] else 0
            ledger, n = siq.store() / "GATES.md", 0
            for q in sorted(home().glob("*.json")):
                st = json.loads(q.read_text(encoding="utf-8"))
                d = q.with_suffix(".md")
                st["wait"] = {"until": time.time() + mins * 60 if mins else 0, "digest": digest(ledger, d)}
                q.write_text(json.dumps(st), encoding="utf-8")
                n += 1
            what = f"for {mins:g} minutes" if mins else "until the user answers"
            print(f"Dabke waiting {what}, or until the ledger or log changes: {n} loop(s).")
        elif cmd == "status":
            s = siq.store()
            for q in sorted(home().glob("*.json")):
                st = json.loads(q.read_text(encoding="utf-8"))
                w = " (waiting)" if st.get("wait") else ""
                print(f"{q.stem}: step {st['step']} of {st['max']}, stalls {st['stalls']}{w}: {st['brief']}")
            if (s / "dabke-arm").exists():
                print("armed, not yet bound")
        elif cmd == "stop":
            n = 0
            for q in list(home().glob("*.json")) + [siq.store() / "dabke-arm"]:
                if q.exists():
                    q.unlink()
                    n += 1
            print(f"Dabke stopped: {n} loop(s) ended. Logs are kept in {home()}")
        else:
            print(__doc__)
    except Exception as e:   # a hook must never trap a session
        print(f"dabke: {e}", file=sys.stderr)
        return 0 if cmd == "hook" else 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
