# Siq: carry the session through compaction

Compaction keeps intent, files, errors, and the next step; it drops
decisions and what they beat, proof that something works, and the user's
corrections. Siq writes those and brings them back.

## The three moments

1. **The ask, at a Stop.** The Stop hook reads context size from the
   transcript's usage numbers. Past about 70 percent of the window (inferred
   per model; an earlier auto compaction of the same model moves the point
   earlier), it stops the turn once per compaction cycle and asks for the
   handoff.
2. **The read, after compaction.** SessionStart with `compact` or `resume`
   prints this chat's handoff, capped at 4096 bytes, with its path.
3. **The fallback.** If compaction came mid-turn with no ask, SessionStart
   prints an extract (recent asks, files changed, last checks). Rewrite the
   handoff from it before the next task.

A new chat gets one line naming the newest handoff; read it only if the
work continues.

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

- **Only what the summary lacks:** no task history, file list, next step.
- **Verified is a command and its result:** "`pytest -q`: 142 passed".
- **Corrections verbatim; names exactly as the code has them.**
- **Merge, do not append.** Delete what is superseded.
- **Under 4096 bytes, the whole file**; the read-back stops there.

Then continue the interrupted task.

## Enable it

Off by default. The most specific flag wins:

```bash
python3 <skill-dir>/siq/siq.py arm           # this chat only; the next Stop binds it
python3 <skill-dir>/siq/siq.py on --project  # every chat in this project
python3 <skill-dir>/siq/siq.py on            # every chat everywhere
python3 <skill-dir>/siq/siq.py off           # or: off --project
```

A bare skill install has no hooks: `/black-iris:siq` by hand writes the
handoff now, in the format above.

Also: `siq.py meter <transcript>`, `siq.py extract <transcript>`, `siq.py
prune` (keeps the newest 20 handoffs).

## Memory

Memory's harvest reads `handoffs/` as episodes. Siq never writes to
`memory/`.
