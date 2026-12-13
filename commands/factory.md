---
description: Spec, build, review in parallel, and merge one feature
argument-hint: <feature> [--merge] | approve <ID> [answers]
disable-model-invocation: true
allowed-tools: Read, Write, Edit, Bash, Grep, Glob, Agent
---

Run the black-iris Factory mode on: $ARGUMENTS

Read `${CLAUDE_PLUGIN_ROOT}/skills/black-iris/references/factory.md` and
follow it, with the Cut list and Pre-send check in
`${CLAUDE_PLUGIN_ROOT}/skills/black-iris/references/cut.md`. With no feature
in the input or the conversation, ask for it in one line.
