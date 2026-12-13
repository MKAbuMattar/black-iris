---
description: Remove AI tells from text, keep every fact
argument-hint: <text or file path>
disable-model-invocation: true
allowed-tools: Read, Grep, Glob
---

Run the black-iris Deslop mode on: $ARGUMENTS

Read `${CLAUDE_PLUGIN_ROOT}/skills/black-iris/references/deslop.md` and
follow it, with the Cut list and Pre-send check in
`${CLAUDE_PLUGIN_ROOT}/skills/black-iris/references/cut.md`. With no input,
ask for it in one line.
