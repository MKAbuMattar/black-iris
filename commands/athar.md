---
description: Trace a bug to its root cause, repro first
argument-hint: <the failure: error, test name, or what goes wrong>
disable-model-invocation: true
allowed-tools: Read, Write, Edit, Bash, Grep, Glob
---

Run the black-iris Athar mode on: $ARGUMENTS

Read `${CLAUDE_PLUGIN_ROOT}/skills/black-iris/references/athar.md` and
follow it, with the Cut list and Pre-send check in
`${CLAUDE_PLUGIN_ROOT}/skills/black-iris/references/cut.md`. With no failure
in the input or the conversation, ask for it in one line.
