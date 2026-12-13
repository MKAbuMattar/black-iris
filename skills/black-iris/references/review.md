# Review: someone else's diff

Findings, not rewrites.

## Read first

Read the whole diff, the commit message, and the PR body before the first
finding. Measure every finding against the change's own intent. Name the SHA
you read; a new push gets a re-review of the new commits.

## What to flag, in order

1. **Correctness.** Wrong condition, off by one, unhandled null,
   unreachable branch, a test passing for the wrong reason. Name the file
   and line you read.
2. **Data loss and security.** A missing transaction boundary, a committed
   credential, an unbounded query, a moved permission check.
3. **A misleading name.** A lying verb, a boolean named for its false case,
   a half-landed rename.
4. **The commit message or PR body.** A misdescribing subject, a missing
   body where the why is not obvious, an AI attribution trailer, an unmarked
   breaking change.
5. **Slop in shipped text** this diff added, by the Cut list.

## Not yours to flag

- Style the linter owns, or a convention the repo already uses.
- Anything outside the diff: a closing note marked pre-existing, never a
  blocker.
- The approach, once it works. If it fails, that is correctness.

## Output

One line per finding, anchored to `file:line`:

```
src/auth.ts:42  correctness  refreshToken() returns before awaiting the
                             write, so a failed write reports success.
commit subject  ship         "fix: auth stuff" does not say what was fixed.
```

Then one line: what blocks, what to fix now, what is a follow-up. Name the
problem and the shape of the fix; write a patch only when asked.

## Severity and volume

- **Blocking:** correctness, data loss, security, a lie in the subject.
- **Fix now:** a misleading name, a missing body on a non-obvious change, a
  tell in a shipped string.
- **Follow-up:** everything else, said once.

No blockers: say "no blockers" in line one. A clean diff gets one line;
never manufacture a finding. Five findings, ranked; past five, split
blocking from the rest and say how many you dropped.
