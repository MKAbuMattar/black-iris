# Dabke: the loop that does not stop until done

The Stop hook refuses the stop and hands you the next step until every gate
is met or abandoned.

## Start

1. **Write the brief for a stranger** (Prompt mode): goal, constraints, what
   done looks like. The hook replays it every step, after compaction too.
2. **Arm**: `python3 <skill-dir>/dabke/dabke.py start "<brief>" [--max N]`,
   default 40 steps. The next stop binds it to this chat.
3. **Write `GATES.md`** per `references/gates.md`, the only definition of
   done.

Without the hooks, loop by hand while the ledger has an unmet gate.

## Every step

Take the next unmet gate. At High confidence, act and run its `CHECK:`;
below High, investigate and rate again. Append one line to the step log the
hook names (work before the first stop goes in `EVIDENCE:`):

`step 7 | G2 | High | read: pytest log, src/io.py, uv.lock | changed: src/io.py | check: exit=0 matched "2 passed"`

## High needs all four

1. **You read the failure itself**: full output of a run this session.
2. **You read the current file you will change**, this session, after its
   last edit.
3. **Every outside fact matches the installed version**: API, flag,
   default, or config key confirmed in the lockfile's version of the source
   or release notes, not memory.
4. **You can name the check that proves it.**

## Investigate, in this order, stopping once the proof is found

1. **The failing log**, rerun and read whole (bulk via Context mode).
2. **The actual file**: the whole function and its callers.
3. **The lockfile**: the installed version.
4. **The upstream source at that version.**
5. **The release notes** between assumed and installed.
6. **Every use of the identifier** before renaming.

Two investigations on one gate without High: act only if the change is
small, reversible, and its check runs at once. A bug goes to Athar
(`references/athar.md`); otherwise `ABANDON: <id> <reason>` and move on.
Never log a guess as High.

## What ends the loop

- **Every gate met or abandoned.** Write the final report per
  `references/gates.md`.
- **The step budget.** The last step asks for that report with unmet ids.
- **A stall.** A stop with no ledger or log change gets one warning; a
  second ends the loop. Progress or an `ABANDON:` clears it. To ask a
  blocking question, run `dabke.py stop` first, then ask; re-arm after the
  answer, or the hook keeps stepping without it.
- **The user.** An interrupt fires no Stop hook: when the user says stop or
  changes direction, run `dabke.py stop` first.

Investigate rather than ask what the repo can answer; never report done
while the hook still hands you steps.

## With the other modes

- **Siq**: write the handoff when asked; log line "siq handoff".
- **Ship**: commit per met gate only if allowed; push only when asked.
