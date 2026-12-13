---
description: Scrub org names and internal details before publishing
argument-hint: <the task>
disable-model-invocation: true
allowed-tools: Read, Write, Edit, Bash, Grep, Glob
---

Run the black-iris generic-by-design domain entry on: $ARGUMENTS

Read
`${CLAUDE_PLUGIN_ROOT}/skills/black-iris/references/generic-by-design.md`
and follow it, with the Cut list and Pre-send check in
`${CLAUDE_PLUGIN_ROOT}/skills/black-iris/references/cut.md`. With no task in
the input or the conversation, ask for it in one line.
