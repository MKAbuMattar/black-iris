---
description: Loop a task until every gate is met, acting only at high confidence
argument-hint: [--max N] <brief> | wait [MINUTES] | stop | status
disable-model-invocation: true
allowed-tools: Read, Write, Edit, Bash, Grep, Glob
---

Run the black-iris Dabke mode on: $ARGUMENTS

Read `${CLAUDE_PLUGIN_ROOT}/skills/black-iris/references/dabke.md` and
follow it, with the writing rules in
`${CLAUDE_PLUGIN_ROOT}/skills/black-iris/references/cut.md`. With no input,
ask for it.
