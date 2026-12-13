# Factory: one feature from spec to merge, a human on business calls

Up to seven roles, each its own Agent call, hand work over through files in
the job folder, never through each other's reasoning. It merges only when
nothing needs a person.

## When

A clean pass is 5 to 7 Agent calls; two rebuild rounds make it 17 at most.
It commits and pushes, so only when typed: `/black-iris:factory <feature>`,
`/black-iris factory <feature>`, or "factory this". "Build X" is Build.
Needs a git repo, a clean tree (dirty: stop with one line), and a known
default branch (`git symbolic-ref refs/remotes/origin/HEAD`, else ask).

- `<feature>`: APPROVE stops at a pull request.
- `<feature> --merge`: APPROVE may merge into the default branch.
- `approve <ID> [answers]`: resume an escalated job.

## The job folder

`~/.BLACK_IRIS_AGENTS/projects/<slug>/factory/<ID>-<feature>/`. `<ID>`:
three digits, one above the highest job, `001` first. `<feature>`: at most
five lowercase hyphenated words. Files: `spec.md`, `plan.md` (spec-writer);
`reviews/<role>.md` (each reviewer, rewritten per round);
`reviews/round-<n>.md` (orchestrator, all findings of round n);
`decision.md` (approver); `status.md` (builder, orchestrator).

| Role | Tier | Reads | Writes |
|---|---|---|---|
| spec-writer | strongest | request, repo | `spec.md`, `plan.md` |
| builder | strongest | spec, plan, reviews | branch, commits, `status.md` |
| reviewer-security | strongest | spec, diff | `reviews/security.md` |
| reviewer-ux | fast | spec, diff | `reviews/ux.md` |
| reviewer-ui | fast | spec, diff | `reviews/ui.md` |
| reviewer-code | fast | spec, diff, test run | `reviews/code.md` |
| approver | strongest | spec, diff, reviews, status | `decision.md` |

`model`: `opus` (strongest) or `sonnet` (fast), never a dated slug. Each
role prompt: job folder, repo path, its section, and "Apply the black-iris
Cut list to every file and commit you write."

## 1. spec-writer

Reads `AGENTS.md` or `CLAUDE.md` and the touched files. `spec.md`: context
in the user's terms; a user story per affected role; acceptance criteria as
checkboxes with `CHECK:` and `EXPECT:` per `gates.md`, or `manual:` and how
to verify; out of scope; likely files and risks; business decisions as open
questions with options, never answered. `plan.md`: numbered steps naming
files. A fact the request and repo do not support is a business decision.

## 2. builder

1. Branch `factory/<ID>-<feature>` from the default branch.
2. Implement under the Build rules; add tests when the repo has tests.
3. Run every `CHECK:` before committing; never commit a failing check as done.
4. Commit per `ship.md`, `feat(<scope>): <subject>`, no AI attribution.
5. Push the branch only: never the default branch, never with force.
6. `status.md`: commits, files changed, each `CHECK:` with its result.

A rebuild fixes every blocking and fix-now finding in `reviews/round-<n>.md`
in one round, each commit naming its finding. A disputed finding stays
unfixed with the reason written for the approver.

## 3. Reviewers, in parallel

Security and code always; UX when a user-facing flow, route, or string
changes; UI when markup, styles, or components change. `status.md` says why
one was skipped. All in one message. Each reads `spec.md` and `git diff
<default>...factory/<ID>-<feature>`, may run commands, edits no code, names
the commit it read. Severity and the five-finding cap follow `review.md`.

```
Verdict: PASS | NEEDS_CHANGES | FAIL
Findings:
- [blocking] src/routes/files.ts:31  joins the request path unchecked;
  ../ reaches .git. Resolve, then reject paths outside the root.
```

FAIL: the approach cannot meet the spec. PASS may carry follow-ups.

- **security**: secrets, `.env`; path traversal, served `.git`; tokens with
  no expiry; authorization on every new route; public buckets; new deps.
- **ux**: each criterion as every role (logged out, ordinary, admin);
  error, empty, loading states.
- **ui**: existing components and tokens; phone and desktop; a11y.
- **code**: runs the suite and every `CHECK:`, pasting command and result;
  dead code; error handling; files against `plan.md`.

## 4. The review gate

A review file missing or with no `Verdict:` line: rerun that reviewer. All
PASS: approver. Otherwise write `reviews/round-<n>.md`, blocking first, send
it to the builder in one call, then rerun security, code, and every reviewer
that did not PASS. At most 2 rebuild rounds; then the approver runs with
open findings and returns ESCALATE.

## 5. approver

A fresh Agent call, never the builder's. Writes `decision.md`:

```
Verdict: APPROVE | ESCALATE
Reason: two to four lines
Questions for the human:
1. Should attachments stay behind the paywall? Options: yes, no, per course.
```

APPROVE needs every reviewer that ran at PASS on the current commit, every
`CHECK:` passing, no open business decision, and no unnamed risk. Else
ESCALATE.

## 6. The final gate

- **APPROVE**: push, `gh pr create`, body from spec and decision per
  `ship.md`. Status `approved-pr`.
- **APPROVE with `--merge`**: merge the repo's way, push. Status `merged`.
  A protected branch rejects it: open the pull request and say so. Never
  bypass a branch rule, skip a hook, or force-push.
- **ESCALATE**: status `needs-human`; show the questions and stop.

No deploy command; the job folder stays.

## approve <ID> [answers]

1. Append dated answers to `decision.md` under `Answers:`. Open blocking
   findings are listed first and merge only if the answers say so.
2. An answer that changes behavior updates `spec.md`; builder and needed
   reviewers rerun with a fresh 2 rounds.
3. Otherwise merge as in step 6; the typed `approve` stands in for `--merge`.

## status.md

The orchestrator rewrites `Status:` at every step.

```
# 004 public lesson pages
Status: specced | building | reviewing round 1 | needs-human | approved-pr | merged
Branch: factory/004-public-lesson-pages
Checks: 3 of 3 pass
Reviews: security PASS, ux NEEDS_CHANGES (1 blocking), code PASS; ui skipped, no markup changed
Decision: ESCALATE, see decision.md
Next: /black-iris:factory approve 004 <answers>
```

The reply: line one the verdict and next action, then the reviews line, the
questions, and the path to `status.md`.
