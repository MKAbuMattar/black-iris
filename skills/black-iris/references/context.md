# Context: where the data goes

A byte a tool returns stays charged for the rest of the session, needed or
not, and compaction is a lossy summary, not a refund. This mode governs what
enters the window; Shape governs how the reply reads.

Name the answer you need before you fetch the thing that contains it. A read
with no named target fills the window with material nobody looks at.

## When

A task that analyzes, counts, filters, compares, searches, parses, or
transforms data: logs, test output, coverage, a dependency tree, a source
directory, an API response, a page snapshot, a dump. Skip it when the
artifact is small and is itself the answer, such as a 12-line config the
user asked to see.

## Derive, do not dump

1. **Name the target as a value:** the count, the matching lines, the key,
   the diff between two numbers. No target means browsing, which belongs in
   a script that prints findings.
2. **A one-line filter counts.** `grep -c`, `jq '.field'`, or `awk`
   returning a few bytes meets the rule. A step that counts, filters, or
   finds something in more than about 20 lines prints the answer, not the
   raw read.
3. **One script beats N reads.** Counting functions across 40 files is one
   program printing one number. A wrong script is wrong visibly; a misread
   is wrong silently.
4. **Print the value, not the container.** A script that ends by printing
   the file it loaded moved the dump.
5. **Bound reads you have not sized:** line ranges, head and tail, grep with
   context. `wc -l` before `cat` is the cheap habit.

Judgment questions start as code too. "Which tests are flaky" is a script
that groups failures by name and prints those seen more than once; judgment
goes to the 6 lines that come back, not the 6000 that went in. A script is
also a claim you can rerun.

## Sandbox tools, when they exist

Some harnesses run code and return only what it printed, such as the
third-party context-mode MCP server (`ctx_execute`, `ctx_execute_file`,
`ctx_search`, `ctx_index`). It is not a dependency of this skill.

- Use one only when it is in the session's tool list.
- Use it when the native route would dump. Saved bytes are not saved money:
  in context-mode's own pre-registered paired test on Opus 5.5, the plugin
  cost 15 to 33 percent more than Claude Code alone. A filtered shell
  command is already the cheap path.
- Every rule above works with a plain shell and file read.
- Say which you used in one clause; the user cannot see your tool calls.

## Costs that are easy to miss

- **Output written to a file and read back is charged twice.**
- **A failed call still costs.** A 40 KB error page is 40 KB; size the
  target before retrying.
- **Retrieval returning 30 chunks for one fact spent 30 chunks.** Ask for
  fewer and narrower.
- **Pasting the analyzed log into the reply** spends the window again on the
  way out. Report the finding and its source.
- **Re-reading a file to avoid scrolling.** Note the fact the first time.

## With the other modes

- **Build:** reading the code you will change is a bounded, named read.
  Reading a corpus to compute a statistic is a script.
- **Gates:** a `CHECK:` prints a token, not a log; `EXPECT:` lets it stay
  quiet.
- **Memory:** an episode records the command and the finding, not the
  output, or every future session that greps near it pays for the dump.
- **Review:** read the diff; read a surrounding function only when a hunk is
  unreadable without it.

## Report

For a processing job, one closing line says how the answer was derived and
what entered the window: "Counted 1,240 test names with one script; 14 lines
came back." Without it the reader has to assume you guessed.
