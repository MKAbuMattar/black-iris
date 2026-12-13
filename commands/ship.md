---
description: Commit message, PR body, or changelog entry
argument-hint: [commit | pr | changelog]
disable-model-invocation: true
allowed-tools: Read, Write, Edit, Bash, Grep, Glob
---

Run the black-iris Ship mode on: $ARGUMENTS

Read `${CLAUDE_PLUGIN_ROOT}/skills/black-iris/references/ship.md` and follow
it, with the Cut list and Pre-send check in
`${CLAUDE_PLUGIN_ROOT}/skills/black-iris/references/cut.md`. With no input,
ask for it.
