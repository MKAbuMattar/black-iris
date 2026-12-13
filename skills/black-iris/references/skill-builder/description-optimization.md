# Optimizing the description

Load when a skill triggers too rarely or too often, or before publishing. Source:
https://agentskills.io/skill-creation/optimizing-descriptions

At startup the agent sees only `name` and `description` for every skill, so the description
carries the whole triggering decision. Too narrow and it never fires; too broad and it fires
on unrelated work and leads the agent astray.

## Writing it

- Imperative: "Use this skill when..." The agent is deciding whether to act.
- The user's intent, not the skill's mechanics.
- The casual phrasings users type, including ones without the domain word: "...even if they
  do not mention 'CSV'". A description is a trigger, not a summary of the body.
- A short "Not for X (use Y)" where a sibling covers nearby ground: the cheapest fix for
  over-triggering.
- At most 1024 chars; descriptions grow during tuning.

```yaml
# Before
description: Process CSV files.
# After
description: >
  Analyze CSV and tabular data, compute summary statistics, add derived columns, chart,
  and clean messy data. Use when the user has a CSV, TSV, or Excel file and wants to
  explore, transform, or visualize it, even if they do not say "CSV" or "analysis".
```

## Done when

About 20 queries, 8-10 should-trigger and 8-10 should-not, each run 3 times because
triggering is nondeterministic, pass at a trigger rate of at least 0.5 (positives) and under
0.5 (negatives) on a held-out set.

- **Positives** vary phrasing (casual, typos), explicitness, detail, and complexity. The
  useful ones are where the skill helps but the query does not make it obvious.
- **Negatives** are near-misses that share keywords but need something else ("update the
  formulas in my Excel budget" for a CSV-analysis skill). "What's the weather" tests nothing.
- **Realism**: file paths, "my manager asked", column names, abbreviations.
- **Split** about 60/40 train/validation with both labels in each, shuffled once and kept
  fixed. Change the description from train failures only: a missed positive means broaden,
  a fired negative means sharpen the boundary.
- Generalize each failure to its category; pasting failed queries in overfits.
- Pick the iteration with the best validation score, not the latest. About five iterations
  is usually enough; if scores stall, suspect the queries (too easy, too hard, mislabeled)
  or try a structurally different framing.
- Finish with 5-10 fresh queries never used during tuning.
