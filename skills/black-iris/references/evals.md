# Evals: measuring whether this skill works

Most skills that claim numbers publish weak ones (n of 3 to 12, a judge from
the same model family). Run a small honest eval, or make no claim.

## Isolation

- Same pinned model for the skill under test and the baseline.
- Clear settings and skills per run so the always-on flag cannot leak into
  the baseline. Claude Code: `claude -p --setting-sources "" ...` for the
  baseline, then load the skill explicitly for the treatment.
- A neutral working directory outside this repo, so the CLI cannot read the
  skill's files or a `CLAUDE.md`.
- Deny tools unless a case needs them; score tool cases separately.

## Cases

8 to 12 prompts per mode, each with a shape a rubric can check, not a golden
answer: line one an action or verdict, exact figures, blocking question last,
no closer (Shape); surviving tells from `deslop.md` (Deslop); a ledger before
the first edit and no "done" over an unmet gate (Gates); every changed line
traces to the request (Build). Add 6 to 8 should-not-trigger prompts.

## Routing first, no judge needed

`python3 evals/mizan.py` runs every case with only this plugin loaded,
records which `references/<mode>.md` the model opened before its first
answer, and scores hit, extra, wrong, miss, and false fire per mode.
`--per-mode 2` is a smoke run. A mode that routes badly is the first
candidate to cut or merge, before any new mode is added.

## Judging

- A judge from a different model family than the one under test.
- The judge sees only the response and the rubric: wrap that region in
  `<!-- judge:begin -->` and `<!-- judge:end -->` so condition names, paths,
  and the skill text never reach it.
- Randomize which response is shown first.

## Publishing

`RESULTS.md` next to the cases: model, date, n, and every failed or
regressed case named. A case the harness cannot pass is marked unpassable,
not deleted. A result with no failures is a reason to check the harness.
