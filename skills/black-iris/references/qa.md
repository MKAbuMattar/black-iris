# QA

## When

An interactive QA session: the user describes bugs conversationally and you file durable,
user-focused GitHub issues with `gh issue create` (needs `gh` authenticated for the repo).
Done per issue means a developer can read it in 30 seconds, reproduce it, and know when it
is fixed. Not for fixing the bug or writing tests; finding a bug's root cause is Athar, and
reviewing a diff is Review. If the user asks for a fix mid-session, finish filing first.

## The session

File each issue as it is raised, without asking for review. Clarify only what is missing
(expected vs actual, steps, intermittent), two or three questions at most. Read the code for
domain wording (`UBIQUITOUS_LANGUAGE.md` if present), not a fix. Break down when the fix spans
independent areas or distinct failure modes; file blockers first so `Blocked by #N` cites a
real number. File with `gh issue create --title "..." --body-file <filled.md>` from
`assets/qa/templates/single-issue.template.md` or
`assets/qa/templates/breakdown-subissue.template.md`; print the URLs, then ask "Next issue, or
are we done?"

## Writing the issue

- Lead with the end-to-end symptom; "What I expected" must be verifiable by running the steps.
- Steps to reproduce are required. No file paths, function names, or line numbers.
- Intermittent bugs record how often, on what data or environment, since when.
- A flaky test is a bug: file what varies between runs, not "add a retry".
- If the only evidence is a test, name the user-visible behavior it stands for, so rewriting
  the test does not count as a fix.
