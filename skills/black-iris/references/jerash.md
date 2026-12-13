# Jerash: a hundred entrants race for one answer

A field gets the same task and a different lane card each. Entries race in
heats: two entrants critique each other, reply and revise, a judge scores
the pair, the winner goes through. Against a rejected earlier answer, the
last entry meets it in a blind final. You run the race; you write no entry,
critique, or verdict and pick no winner.

`HIPPO` means `python3 <skill-dir>/jerash/hippodrome.py`. Beside it:
`lanes.json` (card decks), `rubric.md` (weights, read by the script),
`briefs.md` (subagent templates). Runs live in
`~/.BLACK_IRIS_AGENTS/projects/<slug>/jerash/`, `jerash/LATEST` naming the
current one.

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
- **Fired by frustration** ("try again", "bad answer"), never named: ask
  once first. Offer the full race (595 calls), `--quick` (16 entrants, 91
  calls), or an ordinary retry, and wait.

Before the first wave, tell the user to run `/add-dir ~/.BLACK_IRIS_AGENTS`
and use accept-edits mode. Do not change their settings yourself.

## Step 2: the task file

All subagents know. Write it for a stranger: the request in the user's
words, every stated requirement, absolute paths and data, what done looks
like. No added requirement, no hint at the answer. With a rejected answer,
save it verbatim plus the user's reason (ask once; the race refuses one
without it).

## Step 3: start

```bash
HIPPO init --task task.md --field 100 --rejected old.md --reason reason.md
```

Write those files in the store first. Drop `--rejected` and `--reason` with
nothing to beat.

## Step 4: the loop

`HIPPO next` prints the next step and its command. Each subagent phase:

1. `HIPPO briefs <phase>` writes one brief per job still to run, in waves.
2. One message per wave, one Agent call per brief, prompt: "Read <brief
   path> and follow it exactly. It is your whole brief." Wait for the whole
   wave. Never edit a brief or add a hint.
3. `HIPPO next`. Missing outputs: rerun those once. A job failing twice gets
   `NO OUTPUT` in each output file (`HIPPO pending <phase>` lists them). A
   judge failing twice gets a third fresh run; you never decide a heat.

Order: **entry** once; each round **critique**, **reply**, **judge**,
`HIPPO collect`, `HIPPO advance`; then **final** if a rejected answer
exists, and `HIPPO collect`. `next` prints DONE.

After each `advance`, one line: "Round 3 closed: 13 of 100 still racing."
Never read entries, critiques, or verdicts; `next`, `status`, `pending`
suffice. The user says stop: stop. To resume: `HIPPO status`, then `HIPPO
next`, from the same project.

## Step 5: the result

`HIPPO champion`, then read the champion's entry, the only one you read.
Reply: line one the verdict (and which won the final), the winning entry in full,
heats taken and what it beat, its lane card, entrants, rounds, run folder.
If the rejected answer scored higher, say so and show both.

Never apply an entry that changes project files without asking. Report any
subagent that wrote outside the run folder.
