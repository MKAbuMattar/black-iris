# Factory: one feature from spec to merge, a human on business calls

One feature description goes in; a spec, a branch, up to four reviews, and a
verdict come out. The branch merges only when nothing needs a person. Up to
seven roles, each its own Agent call, hand work over through files in the
job folder, never through each other's reasoning. The pattern follows a
software factory @zazencodes showed for Claude Code.

## When

A clean pass is 5 to 7 Agent calls, by how many reviewers the diff needs; two
rebuild rounds make it 17 at most. It commits and pushes, so it runs only
when typed: `/black-iris:factory <feature>`, `/black-iris factory <feature>`,
or "factory this". "Build X" is Build, not Factory.

Preconditions: a git repo, a clean tree, and a known default branch (`git
symbolic-ref refs/remotes/origin/HEAD`, else ask). A dirty tree stops the run
with one line saying so.

- `<feature>`: a full run; APPROVE stops at a pull request.
- `<feature> --merge`: APPROVE may also merge into the default branch.
- `approve <ID> [answers]`: resume an escalated job (last section).

## The job folder

`~/.BLACK_IRIS_AGENTS/projects/<slug>/factory/<ID>-<feature>/`, `<slug>` as
`memory.md` derives it, so the repo gets no files a reviewer must ignore.
`<ID>` is three digits, one more than the highest job there, `001` first;
`<feature>` is at most five lowercase hyphenated words.

| File | Written by | Holds |
|---|---|---|
| `spec.md` | spec-writer | what to build, how to check it, what is a business call |
| `plan.md` | spec-writer | numbered steps, each naming its files |
| `reviews/<role>.md` | each reviewer | verdict and findings, rewritten per round |
| `reviews/round-<n>.md` | orchestrator | every finding of round n, combined |
| `decision.md` | approver | APPROVE or ESCALATE, reason, questions |
| `status.md` | builder, orchestrator | the dashboard below |

## Roles and models

| Role | Tier | Reads | Writes |
|---|---|---|---|
| spec-writer | strongest | request, repo | `spec.md`, `plan.md` |
| builder | strongest | spec, plan, reviews | branch, commits, `status.md` |
| reviewer-security | strongest | spec, diff | `reviews/security.md` |
| reviewer-ux | fast | spec, diff | `reviews/ux.md` |
| reviewer-ui | fast | spec, diff | `reviews/ui.md` |
| reviewer-code | fast | spec, diff, test run | `reviews/code.md` |
| approver | strongest | spec, diff, reviews, status | `decision.md` |

Strongest is the harness's most capable model, fast its quicker tier; in
Claude Code the Agent tool's `model` takes `opus` or `sonnet`. Do not write a
dated model slug from memory. A one-tier harness uses it everywhere.

Each role prompt holds the job folder path, the repo path, its section below,
and "Apply the black-iris Cut list to every file and commit you write." The
orchestrator passes nothing between roles except combined findings to the
builder.

## 1. spec-writer

Reads the repo's `AGENTS.md` or `CLAUDE.md` and the files the feature
touches. `spec.md` holds: title and context (why, in the user's terms); one
user story per affected role; acceptance criteria, each a checkbox with a
`CHECK:` and `EXPECT:` as `gates.md` defines them, or `manual:` and how a
person verifies it; out of scope; technical notes (likely files, risks);
business decisions, each open question with options, named and never
answered. `plan.md` is numbered steps naming their files. A fact the request
and repo do not support is a business decision, not a guess.

## 2. builder

1. Branch `factory/<ID>-<feature>` from the default branch.
2. Implement per spec and plan under the Build rules; add tests when the repo
   has tests.
3. Run every `CHECK:` before committing; a failing check is not committed as
   done.
4. Commit per `ship.md`, `feat(<scope>): <subject>`, no AI attribution.
5. Push the branch only: never the default branch, never with force.
6. Write `status.md`: commits, files changed, each `CHECK:` with its result.

On a rebuild, fix every blocking and fix-now finding in
`reviews/round-<n>.md` in one round and name the finding each commit answers.
A disputed finding stays unfixed with the reason written down for the
approver.

## 3. Reviewers, in parallel

Security and code always run. UX runs when the diff changes a user-facing
flow, route, or string; UI when it changes markup, styles, or components.
`status.md` names which ran and why a skipped one was not needed; no reviewer
is spawned to write `n/a`.

Send all reviewer calls in one message. Each reads `spec.md` and `git diff
<default>...factory/<ID>-<feature>`, may run commands, edits no code, and
names the commit it read: a verdict on an older commit says nothing about the
current one. Severity, ranking, and the five-finding cap follow `review.md`.

```
Verdict: PASS | NEEDS_CHANGES | FAIL
Findings:
- [blocking] src/routes/files.ts:31  joins the request path unchecked;
  ../ reaches .git. Resolve, then reject paths outside the root.
```

FAIL: the approach cannot meet the spec. NEEDS_CHANGES: fixable blocking or
fix-now findings. PASS may carry follow-ups.

- **security**: committed secrets, tokens, `.env`; path traversal and served
  paths exposing `.git` or dependency folders; signed URLs or tokens with no
  expiry; authorization on every new route and gated content; public
  buckets; input validation at trust boundaries; new dependencies and their
  source.
- **ux**: each criterion and story as every role the spec names (logged out,
  ordinary, admin); error, empty, loading states; navigation in and out.
- **ui**: existing components and design tokens; phone and desktop widths;
  consistent states and icons; labels, alt text, contrast, keyboard focus.
- **code**: repo conventions; runs the suite and every `CHECK:` and pastes
  command and result; dead code and debug output; error handling; changed
  files against `plan.md`.

## 4. The review gate

Wait for every reviewer that ran; a missing file or one with no `Verdict:`
line is a failed reviewer, rerun it. All PASS: go to the approver. Otherwise
write `reviews/round-<n>.md`, every finding, blocking first, send it to the
builder in one call, then rerun security, code, and each reviewer that did
not PASS on the new commits: a fix can break security or tests, while a PASS
on an untouched area holds. At most 2 rebuild rounds; still failing, the
approver runs with the open findings and returns ESCALATE.

## 5. approver

A fresh Agent call, never the builder's. Reads spec, reviews, diff, and
status, and writes `decision.md`:

```
Verdict: APPROVE | ESCALATE
Reason: two to four lines
Questions for the human:
1. Should attachments stay behind the paywall? Options: yes, no, per course.
```

APPROVE needs every reviewer that ran at PASS on the current commit, every
`CHECK:` passing in the code review, no open business decision, and no risk
the spec did not name. Anything else is ESCALATE, the safe outcome, not a
failure. The orchestrator acts on the verdict.

## 6. The final gate

- **APPROVE**: push, open a pull request (`gh pr create`) with a body from
  the spec and decision per `ship.md`. Status `approved-pr`.
- **APPROVE with `--merge`**: merge the way the repo merges, then push.
  Status `merged`. A protected branch rejects the push: open the pull request
  instead and say so. Never bypass a branch rule, skip a hook, or force-push.
- **ESCALATE**: status `needs-human`; show the questions and stop.

The factory runs no deploy command; whatever the repo deploys on merge is the
deploy.

## approve <ID> [answers]

1. Append the answers to `decision.md` under `Answers:`, dated. Blocking
   findings still open are listed first and merge only if the answers say to
   merge despite them.
2. An answer that changes behavior updates `spec.md`; the builder and the
   reviewers the new diff needs run again with a fresh 2 rounds.
3. Otherwise merge as in step 6; the typed `approve` stands in for `--merge`.

Job folders stay after a merge as the record of why the code looks as it
does.

## status.md

The orchestrator rewrites `Status:` at every step.

```
# 004 public lesson pages
Status: specced | building | reviewing round 1 | needs-human | approved-pr | merged
Branch: factory/004-public-lesson-pages
Commits: a1b2c3d feat(lessons): serve lesson text without a subscription
Checks: 3 of 3 pass
Reviews: security PASS, ux NEEDS_CHANGES (1 blocking), code PASS; ui skipped, no markup changed
Decision: ESCALATE, see decision.md
Next: /black-iris:factory approve 004 <answers>
```

## The reply

Line one: verdict and next action, such as "ESCALATE: 2 business questions.
Answer with `/black-iris:factory approve 004 ...`". Then the reviews line,
the questions, and the path to `status.md`.
