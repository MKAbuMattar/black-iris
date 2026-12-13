# Siq: carry the session through compaction

Everything that reaches Petra passes through the Siq, a narrow gorge; a long
session passes through compaction the same way. The built-in summary keeps
intent, files, errors, user messages, pending tasks, and the next step, in
one transcript. It drops why: decisions and the options they beat, evidence
that something works, and the user's corrections. Siq writes those, per chat
and per project, and brings them back after compaction.

## The three moments

1. **The ask, at a Stop.** The Stop hook reads context size from the
   transcript's usage numbers. Past about 70 percent of the window (inferred
   per model; an earlier auto compaction of the same model moves the point
   earlier), it stops the turn once per compaction cycle and asks for the
   handoff, while you still hold the whole session.
2. **The read, after compaction.** SessionStart with `compact` or `resume`
   prints this chat's handoff, capped at 4096 bytes, with its path.
3. **The fallback.** If compaction came mid-turn with no ask, SessionStart
   prints an extract instead (the user's asks from the last slice, files
   changed, last checks with pass or fail) and says the handoff was not
   written. Rewrite it from the extract before the next task.

A new chat on the same project gets one line naming the newest handoff; read
it only if the work continues.

## Write the handoff

`~/.BLACK_IRIS_AGENTS/projects/<slug>/handoffs/<session_id>.md`. The hook
names it and has written the header and Open gates from `GATES.md`. Fill
three sections, leave the rest:

```markdown
## Decisions
- <what was chosen>. Rejected: <the option it beat>, because <why>.

## Verified
- `<command>`: <result that proves it>.

## Corrections
- "<the user's words, verbatim>". <what that changes from now on>.
```

- **Only what the summary lacks:** no task history, file list, or next step.
- **Decisions carry the loser and the reason**, or the next session reopens
  them.
- **Verified is a command and its result.** "`pytest -q`: 142 passed", not
  "tests pass".
- **Corrections are verbatim**; a paraphrase loses the rule.
- **Names copied exactly** as the code has them.
- **Merge, do not append.** Keep what is still true, update what changed,
  delete what is superseded.
- **Under 4096 bytes, the whole file**, since the read-back stops there.

Then continue the interrupted task.

## Enable it

Off by default. The most specific flag wins:

```bash
python3 <skill-dir>/siq/siq.py arm           # this chat only; the next Stop binds it
python3 <skill-dir>/siq/siq.py on --project  # every chat in this project
python3 <skill-dir>/siq/siq.py on            # every chat everywhere
python3 <skill-dir>/siq/siq.py off           # or: off --project
```

A bare skill install has no hooks, so Siq there is `/black-iris:siq` by
hand: write the handoff now, in the format above.

Other commands: `siq.py meter <transcript>` (fill, window, threshold, cycle,
model), `siq.py extract <transcript>` (the fallback extract), `siq.py prune`
(keep the newest 20 handoffs for this project).

## Memory

Each handoff is an episodic record. Memory's harvest reads `handoffs/` and
promotes Decisions and Corrections that held across sessions. Siq never
writes to `memory/` itself.
