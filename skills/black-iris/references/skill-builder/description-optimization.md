# Optimizing the description

Load when a skill triggers too rarely or too often, or before publishing. Source:
https://agentskills.io/skill-creation/optimizing-descriptions

The agent sees only `name` and `description` at startup. Write it imperative ("Use this skill
when..."), in the user's intent and casual phrasings, including ones without the domain word
("even if they do not say 'CSV'"). A short "Not for X (use Y)" is the cheapest fix for
over-triggering. At most 1024 chars.

## Done when

About 20 queries, 8-10 should-trigger and 8-10 near-miss should-not (sharing keywords but
needing something else), each run 3 times, pass at a trigger rate of at least 0.5 for
positives and under 0.5 for negatives on a held-out set. Split about 60/40 train/validation,
shuffled once and fixed; change the description from train failures only, generalized to
their category. Keep the iteration with the best validation score, not the latest; about five
is enough. Finish with 5-10 fresh queries never used in tuning.
