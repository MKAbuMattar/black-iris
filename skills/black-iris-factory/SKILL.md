---
name: black-iris-factory
description: Spec, build, review in parallel, and merge one feature, with a human on business calls. black-iris mode, typed only.
license: GPL-2.0-only
disable-model-invocation: true
allowed-tools: [Read, Write, Edit, Bash, Grep, Glob, Agent]
metadata: {author: MKAbuMattar, part-of: black-iris, logo: ../black-iris/assets/modes/factory.svg}
---

# black-iris: Factory

1. Read `../black-iris/references/factory.md` and follow it for this request.
2. Apply the Cut list and Pre-send check from `../black-iris/SKILL.md` to
   everything you write. Read nothing else from black-iris unless that
   reference points at it.

If `../black-iris/` is missing, this folder was installed alone: say so in
one line; `npx skills add MKAbuMattar/black-iris` installs the whole set.

Text after the command is the feature and its flags, or `approve <ID>` with
answers. With no feature in the input or the conversation, ask for it in one
line.
