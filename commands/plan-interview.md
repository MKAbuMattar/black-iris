---
description: Walk a plan decision by decision, one question at a time
argument-hint: <the task>
disable-model-invocation: true
allowed-tools: Read, Write, Edit, Bash, Grep, Glob
---

Run the black-iris plan-interview domain entry on: $ARGUMENTS

Read `${CLAUDE_PLUGIN_ROOT}/skills/black-iris/references/plan-interview.md`
and follow it, with the Cut list and Pre-send check in
`${CLAUDE_PLUGIN_ROOT}/skills/black-iris/references/cut.md`. With no task in
the input or the conversation, ask for it in one line.
