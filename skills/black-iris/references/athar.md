# Athar: follow the trace to the root

Athar is the track a camel leaves in the sand. A bug leaves marks the same
way; read them back to the cause and fix it there, not where the symptom
surfaced.

## When

"Debug this", "why is this failing", "find the root cause", a bug that came
back after a fix, a flaky test, or Dabke handing over after two
investigations on one gate missed High confidence. A typo on an obvious line
is not an Athar job.

## No fix before a repro

A repro is a command that shows the failure, run this session, output read
in full. Without one a fix is a guess you cannot check. If the bug will not
reproduce, say so, add the logging or assertion that will catch it next
time, and stop.

## The trail

1. **Reproduce** with the smallest command. Keep the exact output; bulk
   output goes through Context mode.
2. **Shrink** input, test, and setup until removing one more thing makes the
   failure go away. The smallest failing case often names the cause.
3. **Locate.** If it ever worked:
   `git bisect start <bad> <good> && git bisect run <repro>`. The repro has
   to exit nonzero only on this failure, or bisect lands on the wrong
   commit. If it never worked, walk back from the wrong value: who set it,
   who called that.
4. **One hypothesis at a time**, each with the test that would kill it,
   recorded in `ATHAR.md` in the store. Two at once means a pass proves
   neither.

   ```markdown
   - H1: the cache returns stale rows after a write
     KILL: write, read back without the cache, compare
     RESULT: killed, rows match; the cache is fine
   ```

5. **Fix at the root.** Grep every caller of the function the cause lives
   in; one guard in the shared path beats a patch per caller.
6. **Prove it.** The repro passes, the whole suite passes, and the repro
   stays as a regression test.

## Traps

- **Three dead hypotheses: question the repro.** Compare lockfile versions,
  OS, env vars, data; it may reproduce a different bug.
- **Suppressing is not fixing.** Catching the exception, widening a
  tolerance, retrying until green, or skipping the case keeps the cause.
- **A flaky test has a hidden input:** time, order, randomness, shared
  state, network. Pin it and the flake becomes a repro.
- **The last change is a suspect, not a verdict.** Bisect decides.

## With the other modes

- **Dabke:** the repro becomes the stalled gate's `CHECK:`.
- **Memory:** write the cause as a trap, symptom first, so the next session
  finds it by the error it sees.
- **Ship:** the commit body names the root cause and the hypothesis that
  lost, because a reader will retry it.
- **Name:** a misleading name that caused it is renamed in the same change.
