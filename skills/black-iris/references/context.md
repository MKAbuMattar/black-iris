# Context: where the data goes

A byte a tool returns stays charged for the rest of the session; compaction
is a lossy summary, not a refund. Name the answer you need before you fetch
the thing that contains it.

## When

A task that analyzes, counts, filters, compares, searches, parses, or
transforms data: logs, test output, coverage, a dependency tree, a source
directory, an API response, a page snapshot, a dump. Skip it when the
artifact is small and is itself the answer.

## Derive, do not dump

1. **Name the target as a value:** the count, the matching lines, the key,
   the diff between two numbers. No target means browsing: put it in a
   script that prints findings.
2. **A one-line filter counts.** `grep -c`, `jq '.field'`, `awk`. A step
   that counts, filters, or finds something in more than about 20 lines
   prints the answer, not the raw read.
3. **One script beats N reads.** A wrong script is wrong visibly; a misread
   is wrong silently.
4. **Print the value, not the container.**
5. **Bound reads you have not sized:** line ranges, head and tail, grep with
   context; `wc -l` before `cat`.

## Sandbox tools, when they exist

Third-party context-mode (`ctx_execute`, `ctx_execute_file`, `ctx_search`,
`ctx_index`) returns only printed output. Not a dependency.

- Use it only when in the tool list and the native route would dump; in its
  own paired test on Opus 5.5 it cost 15 to 33 percent more than Claude Code
  alone.
- Say which you used in one clause; the user cannot see your tool calls.

## Costs that are easy to miss

- Output written to a file and read back is charged twice.
- A failed call still costs; size the target before retrying.
- Retrieval returning 30 chunks for one fact spent 30 chunks.
- Never paste the analyzed log into the reply; report the finding.
- Note a fact the first time instead of re-reading.

## With the other modes

A `CHECK:` prints a token, not a log; a memory episode records the command
and finding, not the output; a review reads the diff, not the codebase.

## Report

One closing line: how it was derived and what entered the window ("Counted
1,240 test names with one script; 14 lines came back").
