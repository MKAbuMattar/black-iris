# Skill Builder

## When

Build, scaffold, fix, or publish an Agent Skill: a folder with a `SKILL.md`, per
https://agentskills.io/specification. Also when the same kind of task has come up three
times and is worth packaging. A single prompt for a named AI tool, with no folder, is the
Prompt mode. Scrubbing org names before publishing is generic-by-design. Running an existing
skill's own task is that skill's job.

Needs bash 4+ and `python3` for the validator.

A good skill carries what the model lacks and pushes it off its defaults. Every other line is
tokens paid on each activation.

## Self-monitor

The hook (`skill-builder/task-tracker.py`) fires only in sessions started after install,
because Claude Code reads `settings.json` once per session. So while this entry is loaded,
track recurrence yourself. "Same kind" means the same artifact and workflow shape: three
unrelated bug fixes are not a pattern; "write/add/make a script" for one job is. On the third,
finish the task, then offer to run `bash skill-builder/new-skill.sh <name> "<description>"`.
Create nothing without a yes; the user may not want the skill. If declined, drop it until a
new pattern appears.

## Layout of the user's skill

```
<skill-name>/
+-- SKILL.md          # frontmatter + body, under 500 lines and ~5K tokens
+-- LICENSE
+-- references/       # detail loaded on demand, one level deep
+-- assets/templates/ # copy-edit starting points
+-- assets/examples/  # worked examples
+-- scripts/          # validators, scaffolders, processors
```

Paths in the body are relative to the skill root. The highest-leverage parts are often
scripts: code the agent runs instead of re-deriving, and checks that say when output is right.

Frontmatter: `name` is 1-64 chars of lowercase letters, digits, and single hyphens, no
leading or trailing hyphen, equal to the folder name. `description` is 1-1024 chars.
Optional: `license`, `compatibility` (1-500 chars, runtime needs; most skills omit it),
`metadata` (free-form map; namespace the keys), `allowed-tools` (experimental, client
support varies).

## Build it

Done means the validator scores 100% and the evals below pass. Name and description come
first because the scaffolder takes both.

1. **Ground it in real material**: a completed task and the corrections made during it,
   runbooks, review comments, incident notes, patches. A skill written from "best practices
   for X" restates what the model knows.
2. **Write the description as a trigger.** It is the only text the agent sees when choosing
   to load the skill. Load `references/skill-builder/description-optimization.md` to tune it.
3. **Scaffold**: `bash skill-builder/new-skill.sh <skill-name> "<description>"`, or copy
   `assets/skill-builder/templates/SKILL.template.md` (minimal) or
   `assets/skill-builder/templates/SKILL-full.template.md` (all sections). Reference files
   start from `assets/skill-builder/templates/reference.template.md`.
4. **Write the body** by the rules below. Bundle long templates in `assets/`, executables in
   `scripts/` (script rules below).
5. **Validate**: `bash skill-builder/validate-skill.sh <skill-dir>` checks frontmatter, name,
   description, body size, license, that referenced files exist, and that every
   `references/*.md` is mentioned. The official `skills-ref validate <dir>` checks the spec
   alone.
6. **Eval** triggering (description-optimization) and output quality (below).
7. **Optional hook**: `bash skill-builder/install-hook.sh` wires the tracker into
   `~/.claude/settings.json`. Load `references/skill-builder/hooks.md` to tune or debug it.

`assets/skill-builder/examples/roll-dice/` is the smallest useful skill.

## What to write in the body

- **Goal, why, and done criteria** instead of a numbered script. A script makes the agent
  follow it when the task does not fit. Number steps only where order is load-bearing: a
  migration, an interview whose question order shapes the answers.
- **Gotchas**: concrete corrections to mistakes the agent makes untold ("the `users` table
  soft-deletes; filter `deleted_at IS NULL`"). Keep them inline so they are seen before the
  situation. Each correction you make to the agent belongs here.
- **Cut the obvious.** Ask of each line: would the agent get this wrong without it? Drop
  definitions and advice like "handle errors appropriately".
- **Normal volume.** State each rule once with its reason. Shouting such as "you MUST",
  "NEVER", "CRITICAL", or "be extra careful" makes current models over-apply the rule to
  cases it was never meant for. A hard boundary stays, plainly: "Do not run the migration
  without `--backup`; a failed run cannot be rolled back otherwise."
- **One final check, not a ritual.** Skip "double-check your work" and per-step self-review;
  models check their work unprompted. Give one concrete check, ideally a script, with a retry
  limit: "`scripts/validate.py out/` exits 0; on failure fix what it names, rerun up to 3
  times, then report what remains."
- **No scripted reasoning** ("think step by step", `<thinking>` scaffolds); built-in thinking
  covers it.
- **Say when delegating helps** (parallel independent work, a fresh context for a blind
  review); do not mandate a team of specialist subagents, which costs far more tokens.
- **Defaults, not menus.** "Use pdfplumber; for scanned PDFs, pdf2image with pytesseract"
  beats a list of five libraries.
- **Procedures over answers.** A reusable method (read the schema, join on the `_id`
  convention) outlives one task's specific query.
- **Prescriptive only where fragile**: "run exactly `migrate.py --verify --backup`".
- **Templates over prose** for output formats; agents pattern-match structure.
- **Plan, validate, execute** for batch or destructive work: write an intermediate file,
  check it against the source of truth, then act. Validator errors should name the fix:
  "Field 'signature_date' not found; available: customer_name, signature_date_signed".
- **Every reference needs a load trigger.** "See references/" is never acted on; "read
  `references/api-errors.md` if the API returns non-200" is.

## Scripts

- Non-interactive: agents run in non-TTY shells, so a prompt hangs forever. Input comes from
  flags, env vars, or stdin; a missing flag errors with the valid options and a usage line.
- `--help` with flags and one example; it is how the agent learns the interface, and it
  enters context, so keep it short.
- Errors say what was wrong, what was expected, what to try.
- Data to stdout as JSON or delimited text, diagnostics to stderr.
- Idempotent ("create if not exists"), because agents retry. `--dry-run` and an explicit
  `--confirm` for destructive work. Distinct exit codes per failure, listed in `--help`.
- Harnesses truncate output past roughly 10-30K chars: default to a summary, offer
  `--limit`/`--offset` or `--output <file>`.
- Self-contained deps: Python inline metadata (PEP 723) run with `uv run`; Deno `npm:` or
  `jsr:` imports; Bun auto-installs without `node_modules`; Ruby `bundler/inline`.
- A one-off command for an existing tool pins its version (`uvx ruff@0.8.0`,
  `npx eslint@9`) and states prerequisites. Move it to a script once it is hard to get right
  first try, or when every run reinvents the same helper.

## Output evals

Store cases in `evals/evals.json`: a realistic prompt, a prose expected output, optional
input files. Start with 2-3; you learn what good looks like from the first outputs, so write
assertions after seeing them. Run each case with and without the skill (or the previous
version), each in a fresh context: a subagent where the harness has them, else a new session.

- An assertion is checkable ("valid JSON", "axes labeled", "at least 3 recommendations"),
  not vague ("good") or brittle (an exact phrase).
- A PASS needs concrete evidence; a heading with one vague sentence under it fails.
- Drop assertions that pass in both configs; fix ones that fail in both.
- Pass-with, fail-without is where the skill earns its place. Weigh the delta against cost:
  +50 points for 13 seconds is worth it, 2x tokens for +2 points is not.
- High variance means ambiguous instructions or a flaky eval.
- To compare two versions, give both outputs to a blind LLM judge.
- Human feedback must be specific ("months sorted alphabetically") to act on.

Feed failures, feedback, and transcripts back as general fixes, not patches for one case.
Stop when feedback comes back empty or gains plateau.

## Gotchas

- **`name` must equal the folder name.** `pdf-tools/` with `name: pdf_tools` cannot be
  invoked; installers resolve by path.
- **Overlapping siblings steal triggers.** A one-line "Not for ... (use X)" on each fixes
  most of it.
- **Read execution traces, not only outputs.** Wasted steps come from vague instructions,
  instructions that do not fit the task, or too many options without a default.
- **Scope is a coherent unit.** "Query database + format results" is one skill; adding admin
  operations makes it trigger imprecisely.
