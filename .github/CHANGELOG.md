# Changelog

Format follows Keep a Changelog. Entries are written for someone deciding
whether to upgrade.

## 1.20.0 - 2026-12-16

### Added

- Dabke: `dabke.py wait [MINUTES]` for a background job, a deploy, or a
  question only the user can answer. The hook stays quiet and spends no step
  until the time passes or the ledger or log changes.
- Gates: a held gate, `- [~]` with `RECHECK: <date>`, for work blocked on
  someone else. Dabke leaves it out of the unmet gates until that date, and a
  loop with only held gates left ends.

### Changed

- Dabke counts a step only when the ledger or log changed, so idle stops no
  longer use up the budget. The hook shows the brief and full rules once,
  then a short form, labelled as automated loop text so it does not read as
  a message from the user.
- Gates: an `EXPECT:` must also rule out a partial run (match the error
  count, not just the success words), and a snapshot gate that upstream can
  move needs a cut-off or a tolerance.

## 1.19.3 - 2026-12-13

### Fixed

- Dabke's stall message still told the model to ask its blocking question
  inside the loop; it now says to stop the loop first, matching the docs.
- `dabke.py start ... --max=5` was ignored and ran 40 steps; it is read now.
- The bash lint missed an AI trailer outside the main skill folder, and the
  Python lint judged a file binary from its first 8 KB only. All three lints
  agree now.

## 1.19.2 - 2026-12-13

### Fixed

- Gates and Dabke never said to tick a met gate's box, and both count only
  unticked boxes, so a finished loop could run to its step budget. The rule
  is stated now.
- Hooks: a missing `dabke.py` or `siq.py` made Python exit 2, which the
  hooks read as a deliberate block on every stop; an unwritable marker
  directory crashed the gates and memory hooks. Both now exit 0.
- Typed gates, memory, jerash, ship, and context commands listed only read
  tools, though each writes files or runs commands.
- Terraform: the `mock_provider` example was invalid HCL (needs 1.7+); the
  configs are copied as `.terraform-docs.yml` and `.tflint.hcl`;
  `setup-tooling.sh` answers `--help` instead of installing.
- `dabke.py start fix 5 bugs --max 5` stored the brief as "fix bugs 5".
- CI: Windows ignored three of four test results, and a broken manifest
  could pass the parse step. The lints now syntax-check every hook, scan
  every text file under `skills/` and `hooks/` for non-ASCII, and catch
  mixed-case rituals in bash too.
- Docs: install and update commands for Claude Code corrected.

## 1.19.1 - 2026-12-13

### Fixed

- The skill-builder auto-suggest hook kept its history and debug log in
  `~/.claude`; they now live in `~/.BLACK_IRIS_AGENTS/skill-builder/`.
- Dabke: a blocking question used to stall the loop out or get stepped past.
  Stop the loop, ask, and re-arm after the answer.
- The Terraform validator failed a module after `terraform init` because it
  counted `.terraform/` and the lock file; it skips them now.
- The Bash and Python script validators passed at 80% while the docs said
  90%; all six now pass at 90%. The JS and TS validators recommend the
  symlink-safe entry guard and accept `process.exitCode`.
- Memory's shell commands used GNU-only `find -printf` and `xargs -r`; they
  run on macOS now.
- Untyped Ideate and Council offer themselves in one line with their cost
  instead of spawning agents unasked. Ideate's cost is 8 calls, not 10.
- Routing: "stress-test an idea" reaches deep-discovery instead of Council,
  "review my diff" reaches Review, and the router no longer tells a bare
  `/black-iris` to read every reference up front.

## 1.19.0 - 2026-12-13

### Changed

- The skill's markdown is 80% smaller than 1.17 (1.14 MB to 226 KB), and
  the router is 13 KB. On a 38-case live run against 1.18.1 with the same
  settings, every case routed correctly, the median case ran 14% faster on
  13% fewer tokens, and the run cost 23% less; plain asks that route to a
  domain entry used 40% fewer tokens.
- Plain asks reach a domain entry in one hop: the router names every entry
  file, so the model no longer searches and reads `domains.md` first.
- Typed commands read the Cut list from `references/cut.md` (1.7 KB)
  instead of the whole router. The lint fails if that copy drifts.
- The description names the domain entries, so a plain "write a Terraform
  module" triggers the skill without typing a command.

### Fixed

- A refactor-audit ask and an AI-looking-UI ask now open their entries;
  they used to land in Build and Deslop and skip them.

## 1.18.1 - 2026-12-13

### Fixed

- A script, pipeline, Terraform, or other domain ask now loads its domain
  entry. The Build row told the model to read nothing for code, so a script
  request stopped there and never reached `references/script.md`.

## 1.18.0 - 2026-12-13

### Added

- Gates: a check the work itself changed is not evidence. Run it against
  the pre-change version too, or mark the gate manual.
- Review and Factory: a verdict names the commit it read and covers only
  that commit.
- Domains: 15 entries for work no mode covers, taken from the
  MKAbuMattar/skills repo with its history. The router sends a matching ask
  through one row, and each entry has a typed command. `/black-iris:script
  go ...` writes a script in any of six languages; the first word picks the
  language. The six language skills became that one entry. Also there:
  CI pipelines, GitOps delivery, Terraform modules, pre-commit hooks, skill
  authoring, product planning, idea stress-tests, plan interviews, refactor
  audits, QA issue filing, HTML decks, UI design cleanup, and tutoring.
- Every domain entry has its own icon, and the README lists all 15 with an
  example command. Plain asks route to them without typing the command.
- Every domain file is ASCII now, and the lint covers it; 1,506 em
  dashes would have pulled the writing toward the tell the Cut list bans.

### Changed

- HTML decks: the framework is rewritten. Nine slide layouts on a 16:9 stage
  that scales to any window without reflow, a presenter window with notes,
  next slide, and timer, live thumbnails in the overview, and a deck that
  still runs offline when three.js cannot load.
- HTML decks: scenes bind to slide controls through `data-action`,
  `data-input`, and `data-stat`, so no wiring code goes in
  `presentation.js`. Decks built on the old templates keep working but do
  not pick this up; copy the new templates to upgrade.
- The skill's markdown is 64% smaller (1.14 MB to 410 KB), so every mode and
  domain entry costs fewer tokens when it loads. Notes that restated what a
  current model does anyway are gone; the non-obvious facts folded into one
  file per entry.
- Verification rituals are gone everywhere, not only in Gates and Prompt.
  Each mode and entry keeps one final check against concrete criteria with a
  retry limit, and rules use normal wording with their reason.
- deep-discovery stops when new questions stop finding issues instead of
  running a fixed 100. Entries that overlap a mode now name it: diff review
  goes to Review, prose to Deslop, decisions to Council.
- Less ceremony, same checks. Following the "unhobbling agent harnesses"
  guidance, Gates no longer asks for four review passes over finished work:
  build it, then run the ledger once. Factory runs security and code review
  every time and UX and UI only when the diff touches them, so a backend
  feature costs 5 Agent calls instead of 7. A rebuild round re-reviews
  security, code, and whatever failed, not all four.
- Prompt mode writes leaner prompts for current Claude models. It drops
  "double-check your work", IMPORTANT and MUST boosters, think-step-by-step
  scaffolds, fixed step recipes, and forced subagent roles, and adds real
  time and token limits and a way for an unattended agent to report a
  blocker. Eight new eval cases cover it.
- Build rule 5 matches the surrounding code's comment density instead of a
  fixed "fewer comments" rule. A hard-to-undo action now gets 2 or 3 options
  with a recommendation before anything runs.

- Context mode no longer says to prefer a sandbox tool such as context-mode
  whenever one is loaded. Its own paired test found it cost 15 to 33 percent
  more than plain Claude Code; a one-line `grep -c` or `jq` filter now counts
  as doing it right.
- CI runs with a read-only token, cancels superseded pull request runs, and
  pins `actions/checkout` to a commit. The bug report form asks for the
  black-iris version and lists every mode.
- The lints now fail an all-caps booster or a verification ritual in any
  skill file, and fail if the skill's markdown grows past a byte budget that
  only goes down. They also check that every typed command has its Claude
  Code and Gemini copies.
- `evals/run.sh` loads no user plugins in any arm, so another plugin's hooks
  cannot leak into the baseline, and the treatment keeps its tool limit. A new
  `oneliner` arm tests whether one sentence of instruction matches the skill.

### Fixed

- The README and docs gave an old router size, three hooks instead of six,
  and stale mode and eval counts; they now match the skill.
- The deck template's per-slide full-screen button did nothing: the script
  and stylesheet used different class names. It now works, and Esc exits.
- The Python script template returned 4 for an unexpected error; it is 1.

### Removed

- From that repo, `humanizer` and `autodream` (Deslop and Memory do the
  same jobs) and `xquik-x-data`.

## 1.17.0 - 2026-10-19

### Added

- Factory, one feature from spec to merge. `/black-iris:factory <feature>`
  writes a spec with checkable acceptance criteria, builds on a
  `factory/<ID>-<feature>` branch, runs security, UX, UI, and code reviewers
  in parallel, and loops findings back to the builder at most twice. An
  approver then returns APPROVE, which opens a pull request (`--merge`
  merges), or ESCALATE with the business questions for you to answer with
  `/black-iris:factory approve <ID>`. Job files live in the store, not the
  repo. 7 Agent calls on a clean pass, up to 17.

### Fixed

- Windows: one store per project. The slug kept `C:\`, `C:/`, and `/c/`
  apart, so memory, gates, and handoffs split across up to three folders
  depending on the shell. All three now map to `-c-...`; Linux and macOS
  slugs are unchanged. Move files from an old `C-...` or `C:-...` folder
  into the `-c-...` one to keep them.
- Windows: Siq and Dabke run. The hooks took the Microsoft Store
  `python3` stub for a real Python and did nothing; they now try
  `python3`, `python`, and `py` and use the first that runs.
- The tests no longer write into your real home on Windows, and CI now
  runs them there.

## 1.16.0 - 2026-09-30

### Fixed

- Deslop now opens its full catalog. With the router in context, a deslop
  or humanize request read `references/deslop.md` 2 or 3 times in 8; it
  rewrote from the 10-item Cut list and missed the other 27 patterns. The
  router now says to open the catalog before the first edit, and the same
  cases read it 7 times in 8. Without the always-on hook, the model still
  often skips loading the skill for a short rewrite; use
  `/black-iris:deslop` when the catalog matters.

### Added

- Mizan, a routing eval that needs no judge. `python3 evals/mizan.py`
  runs each eval case with only this plugin loaded and records which mode
  reference the model opened before its first answer: hit, extra, wrong,
  miss, or false fire, per mode. `--per-mode 2` is a smoke run. The first
  smoke routed 18 of 26 right, with no false fire; deslop and context missed
  both cases. `evals/RESULTS.md` names every miss.
- `evals/mizan.py --always-on` measures routing with the router already in
  context, and splits a miss into skip (the skill never loaded) and miss
  (loaded, no reference opened).

## 1.15.0 - 2026-09-30

### Added

- Athar, root-cause debugging. `/black-iris:athar <the failure>`, or say
  "debug this" or "why is this failing". The model writes no fix before a
  repro it ran and read in full, then shrinks the failing case, finds the
  breaking change with `git bisect run`, tests one hypothesis at a time in
  an `ATHAR.md` ledger in the store, fixes where every caller routes
  through, and keeps the repro as a regression test. Dabke hands a stalled
  bug gate to Athar.

### Changed

- The docs, manifests, and hero no longer state how many disciplines the
  skill has, so the number cannot drift between languages again.

## 1.14.0 - 2026-09-30

### Added

- Dabke, a loop that keeps working until the task is done. Start it with
  `/black-iris:dabke <brief>`. The model writes a gate ledger, and the Stop
  hook refuses every stop and hands over the next step until each gate is
  met or abandoned. The model acts only at high confidence, meaning it read
  the failure, the current file, and the installed version's source for any
  outside fact, and can name the check. Below that it investigates first:
  the failing log, the file, the lockfile, the upstream source, the release
  notes, every use of the name. Two stops in a row with nothing changed, or
  the 40-step budget, end the loop with a handoff report. It works with
  Siq through compaction, writes traps to Memory, and commits per gate with
  Ship only when you allowed commits.

## 1.13.0 - 2026-09-30

### Added

- Siq, a handoff that survives compaction. Turn it on with
  `/black-iris:siq arm` for one chat, or `siq.py on --project` for every chat
  in a project. At about 70 percent of the context window the Stop hook asks
  the model, once per compaction cycle, to write what the built-in summary
  drops: decisions with the option each one beat, the commands that proved
  the work, and your corrections in your own words. After compaction the
  SessionStart hook reads it back, capped at 4096 bytes. If compaction came
  first, it prints an extract from the transcript instead. One file per chat
  under `~/.BLACK_IRIS_AGENTS/projects/<slug>/handoffs/`, and Memory's harvest
  reads it. Off by default; the hooks stay fail-open.

## 1.12.0 - 2026-09-30

### Changed

- Jerash is now a full race. `/black-iris:jerash` gives 100 entrants the same
  task and a different lane card each, drawn from three decks named for places
  in Jordan, then runs heats: two entrants critique each other, answer and
  revise, and a judge scores both on `jerash/rubric.md`. One entry is left
  holding the lane. `--quick` races 16, `--field N` sets the size, and 100
  entrants is 595 Agent calls in 70 waves of 10, stated before any spawn. A
  rejected answer, with its reason, meets the champion in a blind final.
  "try again" or "bad answer" asks consent before anything runs.
- `jerash/hippodrome.py` keeps the race in one JSON file in the store, so a
  compacted session resumes from disk. It is the one mode with state code,
  and the roadmap now says so.

## 1.11.0 - 2026-09-30

### Added

- Jerash mode, `/black-iris:jerash`, for when an answer was wrong. The answer
  you rejected holds the title and your reason for rejecting it is required.
  Fresh challengers, each written from a different Ideate frame, take it on
  one at a time, and two blind judges with the order swapped decide each
  challenge. The title moves only when both agree. The run stops after two
  defenses in a row or six challengers, at most 18 Agent calls, and keeps its
  ledger in `~/.BLACK_IRIS_AGENTS`. "Try again" earns a one-line offer and
  never starts a run. Named for the hippodrome at Jerash; its icon is the
  track with one petal holding the lane.

## 1.10.0 - 2026-09-30

### Added

- A command per mode. In Claude Code, `/black-iris:deslop`, `/black-iris:gates`,
  `/black-iris:ideate`, `/black-iris:prompt`, `/black-iris:council`,
  `/black-iris:memory`, `/black-iris:context`, `/black-iris:ship`,
  `/black-iris:name` and `/black-iris:review` load that one mode and nothing
  else; `/black-iris:black-iris` still loads everything. Any agent that reads
  Agent Skills gets the same set as `/black-iris-deslop` and so on, and Gemini
  CLI gets matching extension commands. None of them costs context until you
  type it.

- An icon for every mode, and a redrawn logo. Every mark is built from one
  petal shape and coloured from the Jordanian Identity Colors, and the README
  shows each mode's icon next to its command.

### Changed

- The installer scripts link every skill folder, not only `black-iris`,
  because the mode commands read their reference from it.

### Fixed

- Prompt mode no longer tells generated prompts to shout. Its final check
  said "MUST over should, NEVER over avoid", which made current models apply
  rules too rigidly and contradicted its own advice to state instructions
  positively. It now asks for each constraint once, with its reason.
- The Spanish and Arabic READMEs showed no images. They lost their `../../`
  prefix when the docs moved under `docs/<lang>/`.

## 1.9.0 - 2026-09-13

### Added

- Council mode. "council this", "war room this", "pressure-test this",
  "debate this", or a decision with named options and real stakes runs five
  isolated advisors (Contrarian, First Principles, Expansionist, Outsider,
  Executor) in parallel, then an anonymous shuffled peer review, then a
  chairman who commits to one recommendation and one first step. About 11
  Agent calls; the cost is disclosed up front when the mode fires without an
  explicit trigger. After Andrej Karpathy's LLM Council. Ideate makes options;
  Council judges them.

## 1.8.0 - 2026-09-11

### Added

- An update guide, in English, Spanish and Arabic. It covers every install
  route and says plainly that `claude plugin marketplace add` and
  `claude plugin install` will not update an existing install: they print
  "already installed", fetch nothing, and leave you on the old version. The
  Claude Code answer is `claude plugin marketplace update black-iris`, then
  `claude plugin update black-iris`, then restart.

### Changed

- Documentation moved to `docs/en/`, `docs/es/` and `docs/ar/`, with an index
  at `docs/`. `README.md`, `AGENTS.md`, `CLAUDE.md` and `GEMINI.md` stay at the
  repository root because GitHub and the agents read them there. Old links such
  as `INSTALL_ES.md` no longer resolve; use `docs/es/INSTALL.md`.

## 1.7.0 - 2026-09-11

### Fixed

- Replies to an acknowledgement no longer end with a closing offer. "Thanks,
  that worked." used to draw "Noted. Anything else?", which the skill's own Cut
  list forbids. Shape rule 10 demanded an action for the reader, an
  acknowledgement leaves none, and the empty slot got filled with a closer. The
  rule now says to end on what changed and stop.
- The Codex and OpenAI interface description said "Eleven disciplines". It says
  twelve, matching every other manifest since the Context mode shipped.

### Changed

- The README names all three hooks rather than only the session-start one, and
  links the roadmap, the contributing guide, and the Arabic and Spanish install
  guides. Both translated READMEs now point at their own translated install
  guide instead of the English one.

## 1.6.1 - 2026-09-11

### Fixed

- The Claude Code plugin route works. Since 1.0.0 the plugin installed and
  then failed to load with "Duplicate hooks file detected", because the
  manifest declared `hooks/hooks.json`, which Claude Code already loads on its
  own. Anyone on the plugin route got no hook, no always-on injection, and no
  skill. Reinstall with `claude plugin marketplace update black-iris` then
  remove and add the plugin. `claude plugin list` should say enabled, not
  failed to load. The skill-only and other agent routes were never affected.

## 1.6.0 - 2026-09-11

### Added

- An opt-in nudge to harvest memory, Claude Code only. Create
  `~/.BLACK_IRIS_AGENTS/memory-nudge` and, once per session, a stop where the
  project has uncommitted work and the store has no memory index adds one line
  asking whether anything is worth recording. It never blocks and says nothing
  once an index exists.

### Changed

- The skill description now says when black-iris should stay out: small talk, a
  one-line answer, a trivial edit, fiction and verse. The description is the
  only text an agent reads before deciding whether to load the skill, so this
  is what stops it firing on an unrelated turn.

## 1.5.0 - 2026-09-11

### Added

- An opt-in brake for gates, Claude Code only. Create
  `~/.BLACK_IRIS_AGENTS/gates-stop` and a stop is refused while the project's
  gate ledger still lists unmet gates, with their ids named. Without the flag
  nothing changes. It never judges whether a gate should have passed, an
  abandoned gate never counts as unmet so a handoff still stops cleanly, and it
  blocks at most once per ledger state per session, so it cannot trap a turn.

## 1.4.0 - 2026-09-11

### Added

- Install routes for three more agents: Oh My Pi (`omp`), Kiro, and GitHub
  Copilot in JetBrains. Each names the vendor doc it came from. Copilot in
  JetBrains is a snippet route, because GitHub documents instruction files
  there and not Agent Skills, so the modes needing a reference file do not
  work in it.

## 1.3.0 - 2026-09-11

### Changed

- The always-on hook costs about 11 KB per session instead of about 94 KB. It
  injects the router and your project's memory index, and no longer pastes all
  ten reference files into every session start, resume, clear, and compaction.
  The model opens a reference when the mode that needs it fires. If you relied
  on every mode being pre-loaded without invoking the skill, run
  `/black-iris` once in a session to get the old behaviour.

## 1.2.0 - 2026-09-11

### Added

- A Context mode, for tasks that analyze, count, filter, parse, or search bulk
  data. The agent names the answer before fetching the thing that contains it,
  turns the question into a script, and prints the value it needs in place of
  the corpus it came from. When a sandbox tool family is present in the
  session, such as the `ctx_*` tools from the separate context-mode MCP
  server, bulk work routes through it. When none is present the same
  discipline applies with ordinary shell and file tools, so nothing has to be
  installed for the mode to work.

## 1.1.0 - 2026-09-11

### Changed

- Memory now records how well each entry was checked. An episode is what
  happened on one dated occasion, a semantic entry is the claim that outlived
  the occasion, and a playbook is written only after you have run its steps
  and a check passed. A claim moves up a level on a second sighting, so one
  guess can no longer end up filed as a procedure that a later session runs.
- Memory is harvested when the knowledge appears: after a check passes, after
  a user correction, after a decision closes. The previous end-of-session
  harvest lost that detail to compaction before anything was written.
- Entries written before this release carry no class. The consolidation pass
  adds one the next time it runs over them. Nothing migrates a store on its
  own, and no entry is deleted for lacking a class.

## 1.0.0 - 2026-09-10

### Added

- Eleven modes in one skill: Shape, Build, Deslop, Gates, Ideate, Prompt,
  Memory, Ship, Name, Review, Diagram, routed from a 200-line `SKILL.md`.
- A lite, full, deep dial for reply length that never trims the work.
- Claude Code SessionStart hook, gated by `~/.BLACK_IRIS_AGENTS/always-on`,
  that re-injects the skill, its references, and the project's memory index.
- On invocation the skill reads all nine references at once, so every mode
  is fully loaded for the session.
- Per-project store at `~/.BLACK_IRIS_AGENTS/projects/<slug>/` for gate
  ledgers, memory, backups, and scratch. Nothing is written into the repo.
- Lint and installer in Python, bash, and PowerShell under
  `skills/black-iris/scripts/`.
- Manifests for Claude Code, Codex, Kimi, Qwen, Gemini, Antigravity, and Pi.
- `INSTALL.md` covering more than thirty agents and harnesses.

### Changed

- Memory and gate files live outside `~/.claude` and outside the repo, in
  `~/.BLACK_IRIS_AGENTS`. The memory automation uses Stop and SessionStart,
  because PreCompact has no channel to the model. Deslop pattern ids are
  stable and lint-checked.

### Security

- The skill grants itself Read, Grep, Glob, and Agent only. Bash, Write, and
  Edit go through the harness permission prompt.
