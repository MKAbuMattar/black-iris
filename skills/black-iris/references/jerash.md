# Jerash: a hundred entrants race for one answer

A field of entrants, 100 by default, gets the same task and a different lane
card each. They write entries, then race in heats: two entrants critique
each other, answer and revise, and a judge scores the pair on the rubric.
The winner goes through until one entry holds the lane. When the user
rejected an earlier answer, the last entry meets it in a blind final.

You run the race. You write no entry, critique, or verdict and pick no
winner, because the point is a result your own first answer did not shape.
Ideate makes options and Council judges a decision; Jerash is for an answer
that came back wrong or weak.

## The files

In `jerash/` beside this skill's `SKILL.md`: `hippodrome.py` (the race
state; `python3 <skill-dir>/jerash/hippodrome.py <command>` is written
`HIPPO` here), `lanes.json` (three decks of lane cards; no two entrants draw
the same full card), `rubric.md` (criteria and weights, read by the script),
and `briefs.md` (the templates the script fills for every subagent).

The race lives in `~/.BLACK_IRIS_AGENTS/projects/<slug>/jerash/`, one folder
per run, with `jerash/LATEST` naming the current one.

## Step 1: size, cost, and consent

| ask | field |
|---|---|
| nothing said | 100 entrants |
| `--quick` | 16 entrants |
| `--field N` | N entrants, 2 to 1080 |
| `--seed S` | fixes the cards and the pairings |
| `--wave W` | subagents per wave, default 10; raise only if the user raised Claude Code's limit |

`HIPPO plan --field N` (plus `--final` with a rejected answer) prints rounds,
heats, Agent calls, and waves; 100 entrants is 595 calls in 70 waves.

- **Typed** (`/black-iris:jerash`, `/black-iris jerash`, or a race asked
  for): state size and call count in one line, then start.
- **Fired by frustration** ("try again", "bad answer") and never named: ask
  once before spending anything. Offer the full race (595 calls), `--quick`
  (16 entrants, 91 calls), or an ordinary retry, and wait.

Subagents write into the store outside the project, so before the first wave
tell the user to run `/add-dir ~/.BLACK_IRIS_AGENTS` and use accept-edits
mode, or they approve hundreds of files one by one. Do not change their
settings yourself.

## Step 2: the task file

Subagents cannot see this conversation; the task file is all they know.
Write it for a stranger: the request in the user's words, every requirement
and constraint they stated anywhere, absolute paths and data a stranger
needs, and what done looks like. Add no requirement and no view of the
right answer: a hint pushes every entrant the same way.

With a rejected answer, save it word for word plus the user's reason (ask in
one question if missing; the race refuses a rejected answer without one).

## Step 3: start

```bash
HIPPO init --task task.md --field 100 --rejected old.md --reason reason.md
```

Write those files in the store first. Drop `--rejected` and `--reason` with
nothing to beat; the seed is recorded either way.

## Step 4: the loop

Drive it with `HIPPO next`, which prints the next step and its command. Each
subagent phase:

1. `HIPPO briefs <phase>` writes one brief per job still to run, in waves.
2. One message per wave, one Agent call per brief, prompt: "Read <brief
   path> and follow it exactly. It is your whole brief." Wait for the whole
   wave before the next. Do not edit a written brief or add a hint to one
   call: every subagent gets the same task, byte for byte.
3. Then `HIPPO next`. Missing outputs send you back to the phase and
   `briefs` lists only those; rerun once. A job that fails twice gets
   `NO OUTPUT` in each output file (`HIPPO pending <phase>` lists them). A
   judge that fails twice gets a third fresh run; you do not decide a heat.

Order: **entry** once; each round **critique**, **reply**, **judge**,
`HIPPO collect`, `HIPPO advance`; then **final** when a rejected answer
exists, and `HIPPO collect`. `next` prints DONE at the end.

After each `advance`, one line to the user: "Round 3 closed: 13 of 100 still
racing." Entries, critiques, and verdicts stay out of the chat and out of
your reads; `next`, `status`, and `pending` are enough. Compacted mid-race:
`HIPPO status`, then `HIPPO next`. Run every command from the same project so
the store resolves to the same race. The user says stop: stop; `HIPPO next`
resumes later.

## Step 5: the result

`HIPPO champion`, then read the champion's entry at the printed path, the
only entry you read. Reply:

1. **Line one: the verdict**, and against a rejected answer, which won the
   final.
2. **The winning entry**, in full.
3. **Why it won**: heats taken and what it beat, from `champion`, and its
   lane card on one line.
4. **The race**: entrants, rounds, run folder.
5. **The final**, honestly. If the rejected answer scored higher, say so and
   show both.

An entry that changes project files is not applied without asking. A
subagent that wrote outside the run folder gets reported to the user.
