---
description: Write or harden a script or small CLI; first word picks the language
argument-hint: <bash|python|javascript|typescript|go|make> <the task>
disable-model-invocation: true
allowed-tools: Read, Write, Edit, Bash, Grep, Glob
---

Run the black-iris script domain entry on: $ARGUMENTS

Read `${CLAUDE_PLUGIN_ROOT}/skills/black-iris/references/script.md` and
follow it, with the Cut list and Pre-send check in
`${CLAUDE_PLUGIN_ROOT}/skills/black-iris/references/cut.md`. With no task in
the input or the conversation, ask for it in one line.
