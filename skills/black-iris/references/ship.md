# Ship: commit messages, pull requests, changelogs

The diff answers what; the text answers why, for someone who lands here from
`git blame` in six months and has to decide whether they can change it.

## Subject

`type(scope): subject`, scope optional. Types: `feat`, `fix`, `refactor`,
`perf`, `docs`, `test`, `build`, `ci`, `chore`, chosen by what the change
does, not which files it touched: moving a function is `refactor` even when
the diff is all deletions.

- Imperative ("add"), lowercase after the colon, no trailing period.
- 72 characters at most; `git log --oneline` truncates.
- What changed, not what you did; the file list is already in the diff.
- One concern. A subject that needs "and" is two commits.

Bad: `fix(auth): fixed a bug where the token was not refreshed properly.`
Good: `fix(auth): refresh the token before it expires, not after`

## Body

Skip it when the subject is the whole truth. Write one when the why is not
in the diff, you rejected an approach a reader would retry, the change works
around something outside the repo, it changes behavior someone depends on,
or a bug's symptom differs from its cause.

Blank line after the subject, wrap at 72. Name the rejected alternative: it
is the most valuable line a body carries. Lead a bug fix with the symptom,
because readers search by what they see.

```
fix(cache): clear the index when invalidating a key

Stale reads survived invalidation because the key was dropped from the
store but left in the index, so the next lookup found it and returned a
tombstone.

Clearing both in one call rather than sweeping the index on read: the
sweep was slower on large stores and only masked the bug.
```

## Breaking changes

Mark twice: `type(scope)!: subject` for the log reader, and a
`BREAKING CHANGE:` footer, which release tooling parses, stating what a
caller must do to migrate.

## What does not appear

1. **AI attribution:** no `Co-Authored-By` naming a model, no "Generated
   with", no robot footer. When a harness adds one by default, turn it off
   once (Claude Code: `includeCoAuthoredBy: false`).
2. **`wip`, `misc`, `stuff`, `fixes`, `updates`.**
3. **A ticket number alone.** Ticket in a footer, meaning in the subject.
4. **A hedge** ("hopefully fixes"). Say what you verified.

## Pull requests

The title follows the subject rules; it becomes the merge commit and the
release note. The body answers four questions and stops:

1. What changed, in two or three plain sentences.
2. Why, including the rejected alternative.
3. How to verify, as commands a reviewer can run, not "tested locally".
4. What is out of scope, when the diff visibly leaves something unfinished.

No screenshots unless the change is visual, no checkbox list, no file-list
summary. A single-commit PR whose body answers all four reuses it.

## Changelogs

For someone deciding whether to upgrade, in their language.

Bad: `refactor UserRepository to use the new connection pool`
Good: `queries no longer hang when the database restarts`

No entry for a refactor with no observable effect. Group by Added, Changed,
Fixed, Removed; breaking changes go at the top of their release with the
migration step. The Cut list and Pre-send check apply to every message.
