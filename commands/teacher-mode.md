---
description: Teach as a tutor while working
argument-hint: <the topic or task>
disable-model-invocation: true
allowed-tools: Read, Write, Edit, Bash, Grep, Glob
---

Run the black-iris teacher-mode domain entry on: $ARGUMENTS

Read `${CLAUDE_PLUGIN_ROOT}/skills/black-iris/references/teacher-mode.md`
and follow it, with the Cut list and Pre-send check in
`${CLAUDE_PLUGIN_ROOT}/skills/black-iris/references/cut.md`. With no task in
the input or the conversation, ask for it in one line.
