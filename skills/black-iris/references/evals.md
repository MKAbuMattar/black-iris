# Evals: measuring whether this skill works

Run an honest eval or claim nothing.

## Isolation

- Same pinned model for the skill under test and the baseline.
- Baseline with no settings or skills: `claude -p --setting-sources ""
  ...`; load the skill explicitly for the treatment.
- A neutral working directory outside this repo.
- Deny tools unless a case needs them; score tool cases separately.

## Cases

8 to 12 prompts per mode, each with a shape a rubric can check, not a golden
answer: line one an action or verdict, exact figures, blocking question
last, no closer (Shape); surviving tells from `deslop.md` (Deslop); a ledger
before the first edit and no "done" over an unmet gate (Gates); every
changed line traces to the request (Build). Add 6 to 8 should-not-trigger
prompts.

## Routing first, no judge needed

`python3 evals/mizan.py` runs every case with only this plugin loaded,
records which `references/<mode>.md` the model opened before its first
answer, and scores hit, extra, wrong, miss, and false fire per mode.
`--per-mode 2` is a smoke run. Cut or merge a mode that routes badly first.

## Judging

A judge from another model family sees only the response and rubric, wrapped
in `<!-- judge:begin -->` and `<!-- judge:end -->`, in random order.

## Publishing

`RESULTS.md` next to the cases: model, date, n, and every failed or
regressed case named. Mark an unpassable case unpassable; never delete it. A
result with no failures is a reason to check the harness.
