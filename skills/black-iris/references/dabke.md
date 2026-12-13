# Dabke: the loop that does not stop until done

A dabke line keeps moving until the song ends. Here the Stop hook refuses the
stop and hands you the next step until every gate in the ledger is met or
abandoned. Between steps, confidence decides whether you act or read first.

## Start

1. **Write the brief for a stranger** (Prompt mode): goal, constraints, what
   done looks like. The hook replays it every step, including after
   compaction, so it has to stand alone.
2. **Arm the loop**: `python3 <skill-dir>/dabke/dabke.py start "<brief>"
   [--max N]`, default 40 steps. The next stop binds it to this chat.
3. **Write `GATES.md`** in the store per `references/gates.md`. It is the
   only definition of done; skip it and the first step asks for it.

Without the hooks, run the same loop by hand while the ledger has an unmet
gate.

## Every step

Take the next unmet gate. At High confidence, act and run its `CHECK:`;
below High, investigate and rate again. Then append one line to the step log
the hook names (work before the first stop goes in the gate's `EVIDENCE:`):

`step 7 | G2 | High | read: pytest log, src/io.py, uv.lock | changed: src/io.py | check: exit=0 matched "2 passed"`

## High needs all four

1. **You read the failure itself**: the full output of a run this session,
   not a summary.
2. **You read the current file you will change**, this session, after its
   last edit. Memory of a file is an old copy.
3. **Every outside fact matches the installed version**: an API, flag,
   default, or config key confirmed in the lockfile's version of the source
   or its release notes, not from memory.
4. **You can name the check that proves it**: the gate's `CHECK:` or a
   narrower command.

## Investigate, in this order, stopping once the proof is found

1. **The failing log**, rerun and read whole. Bulk output goes through
   Context mode.
2. **The actual file**: the whole function and its callers.
3. **The lockfile**: the installed version, not the expected one.
4. **The upstream source at that version**, on disk or at the tag.
5. **The release notes** between assumed and installed; renamed options and
   changed defaults hide here.
6. **Every use of the identifier**, its tests and config, before renaming.

Two investigations on one gate without High: act only if the change is
small, reversible, and its check runs at once. A bug goes to Athar
(`references/athar.md`); otherwise add `ABANDON: <id> <reason>` and move on.
A guess is never logged as High.

## What ends the loop

- **Every gate met or abandoned.** The hook lets the stop through. Write the
  final report per `references/gates.md`.
- **The step budget.** The last step asks for that report with unmet ids.
- **A stall.** A stop with nothing changed in the ledger or log gets one
  warning; a second ends the loop. Progress, an `ABANDON:` line, or one
  blocking question gets past a warning.
- **The user.** An interrupt fires no Stop hook, so the loop is still armed.
  When the user says stop or changes direction, run `dabke.py stop` first.

Investigate rather than ask what the repo can answer, and do not report done
while the hook is still handing you steps.

## With the other modes

- **Siq** carries the loop through compaction; the state is on disk. Write
  the handoff when asked; that step's log line is "siq handoff".
- **Memory.** An investigation that changed the plan (different installed
  version, renamed flag) is a trap: write the episode, symptom first.
- **Ship.** Commit per met gate only when the user allowed commits; push
  only when asked.
