# Review: someone else's diff

Findings, not rewrites. Catch what will hurt the author, not reshape the
diff into yours. A review that touches everything buries the one real bug.

## Read first

Read the whole diff, the commit message, and the PR body before the first
finding: a line that looks wrong alone is often explained forty lines down,
and a subject that lies about a correct diff is a defect. Measure every
finding against the change's own intent. Name the SHA you read; a new push
gets a re-review of the new commits, not a reused verdict.

## What to flag, in order

1. **Correctness.** Wrong condition, off by one, unhandled null,
   unreachable branch, a test passing for the wrong reason. Name the file
   and line you read; a plausible name is not verification.
2. **Data loss and security.** Deletes, overwrites, exposes: a missing
   transaction boundary, a committed credential, an unbounded query, a moved
   permission check.
3. **A misleading name.** A lying verb, a boolean named for its false case,
   a half-landed rename. These cause future bugs, so they outrank the rest.
4. **The commit message or PR body.** A subject that misdescribes, a missing
   body where the why is not obvious, an AI attribution trailer, an unmarked
   breaking change.
5. **Slop in shipped text** this diff added, by the Cut list.

## Not yours to flag

- Style the linter owns. Want the rule? Change the config in its own PR.
- A convention the repo already uses.
- The author's voice in prose with no tells.
- Anything outside the diff: a closing note marked pre-existing, never a
  blocker.
- The approach, once it works. If it fails, that is correctness; say why.
- Scope you wish were larger.

## Output

One line per finding, anchored to `file:line`:

```
src/auth.ts:42  correctness  refreshToken() returns before awaiting the
                             write, so a failed write reports success.
src/auth.ts:88  naming       isNotExpired reads as a double negative at both
                             call sites. isValid, or invert the check.
commit subject  ship         "fix: auth stuff" does not say what was fixed.
```

Then one line: what blocks, what to fix now, what is a follow-up. Name the
problem and the shape of the fix; write a patch only when asked, since it
moves the decision away from the owner.

## Severity and volume

- **Blocking:** correctness, data loss, security, a lie in the subject.
- **Fix now:** a misleading name, a missing body on a non-obvious change, a
  tell in a shipped string.
- **Follow-up:** everything else, said once.

No blockers: say "no blockers" in line one; it is what the author waits for.
A clean diff gets one line; a manufactured finding trains the author to skim.
Five findings, ranked. Past five, split blocking from the rest and say how
many you dropped.
