# QA

## When

An interactive QA session: the user describes bugs conversationally and you file durable,
user-focused GitHub issues with `gh issue create` (needs `gh` authenticated for the repo).
Done per issue means a developer can read it in 30 seconds, reproduce it, and know when it
is fixed. Not for fixing the bug or writing tests; finding a bug's root cause is Athar, and
reviewing a diff is Review. If the user asks for a fix mid-session, finish filing first.

## The session

File each issue as it is raised, so nothing is lost if the session ends early, and do not
ask for review before filing; the point is speed.

- **Clarify only what is missing:** expected vs actual, steps, consistent vs intermittent.
  Two or three short questions at most.
- **Read the code for wording, not a fix:** the domain language (`UBIQUITOUS_LANGUAGE.md` if
  present), what the feature should do, where the user-facing boundary is.
- **One issue or a breakdown.** Break down when the fix spans independent areas, parts could
  be worked in parallel, or the user describes distinct failure modes; keep one when every
  symptom comes from the same root behavior. Prefer many thin issues, since mixed problems
  stall on the hardest part. File blockers first so each `Blocked by #N` cites a real number.
- **File** with `gh issue create --title "..." --body-file <filled.md>` from
  `assets/qa/templates/single-issue.template.md` or, per slice,
  `assets/qa/templates/breakdown-subissue.template.md`. Print the URLs with a one-line
  blocking summary, then ask "Next issue, or are we done?"

## Writing the issue

- **Lead with the end-to-end symptom,** what a user does and sees; "What I expected" must be
  concrete enough to verify by running the steps, since that is what a fix is judged by.
- **Steps to reproduce are required.** If you cannot derive them, ask one targeted question.
- **No file paths, function names, or line numbers.** Issues outlive refactors; the code
  shapes the wording but does not appear in it.
- **Intermittent bugs record their conditions:** how often, on what data or environment,
  since when. "Sometimes fails" alone is unfileable.
- **A flaky test is a bug.** File the root cause (what varies between passing and failing
  runs), not "add a retry" or "skip it".
- **A check the fix can edit is not a judge.** If the only evidence is a test, name the
  user-visible behavior it stands for, so rewriting the test does not count as a fix.
