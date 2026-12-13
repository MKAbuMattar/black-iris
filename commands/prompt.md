---
description: One paste-ready prompt for a named tool
argument-hint: <target tool and goal>
disable-model-invocation: true
allowed-tools: Read, Grep, Glob
---

Run the black-iris Prompt mode on: $ARGUMENTS

Read `${CLAUDE_PLUGIN_ROOT}/skills/black-iris/references/prompt.md` and
follow it, with the Cut list and Pre-send check in
`${CLAUDE_PLUGIN_ROOT}/skills/black-iris/references/cut.md`. With no input,
ask for it in one line.
