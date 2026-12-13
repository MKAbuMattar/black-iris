# Skill Builder

## When

Build, scaffold, fix, or publish an Agent Skill: a folder with a `SKILL.md`, per
https://agentskills.io/specification. Also when the same kind of task has come up three
times and is worth packaging. A single prompt for a named AI tool, with no folder, is the
Prompt mode. Scrubbing org names before publishing is generic-by-design. Running an existing
skill's own task is that skill's job.

Needs bash 4+ and `python3` for the validator.

## Self-monitor

The hook (`skill-builder/task-tracker.py`) fires only in sessions started after install, so
while this entry is loaded, track recurrence yourself. "Same kind" means the same artifact and
workflow shape; three unrelated bug fixes are not a pattern. On the third, finish the task,
then offer `bash skill-builder/new-skill.sh <name> "<description>"`. Create nothing without a
yes; if declined, drop it until a new pattern appears.

## Layout and frontmatter

`<skill-name>/` holds `SKILL.md` (under 500 lines, ~5K tokens), `LICENSE`, `references/`
(one level deep, loaded on demand), `assets/templates/`, `assets/examples/`, `scripts/`.
Body paths are relative to the skill root. Scripts are often the highest-leverage part.

`name`: 1-64 chars, lowercase letters, digits, single hyphens, no leading or trailing hyphen,
equal to the folder name (else installers cannot invoke it). `description`: 1-1024 chars.
Optional: `license`, `compatibility` (1-500 chars), `metadata` (namespace the keys),
`allowed-tools` (experimental).

## Build it

1. Ground it in real material: a finished task and its corrections, runbooks, review
   comments, incident notes. "Best practices for X" restates what the model knows.
2. Write the description as a trigger; load
   `references/skill-builder/description-optimization.md` to tune it.
3. Scaffold: `bash skill-builder/new-skill.sh <skill-name> "<description>"`, or copy
   `assets/skill-builder/templates/SKILL.template.md` (minimal),
   `assets/skill-builder/templates/SKILL-full.template.md` (all sections), and
   `assets/skill-builder/templates/reference.template.md` for references.
   `assets/skill-builder/examples/roll-dice/` is the smallest useful skill.
4. Validate: `bash skill-builder/validate-skill.sh <skill-dir>` (frontmatter, body size,
   license, referenced files exist, every `references/*.md` mentioned). `skills-ref validate
   <dir>` checks the spec alone.
5. Optional hook: `bash skill-builder/install-hook.sh`; load `references/skill-builder/hooks.md`
   to tune or debug it.

## Body rules

- Goal, why, and done criteria, not a numbered script; number steps only where order is
  load-bearing.
- Gotchas inline: concrete corrections to mistakes the agent makes untold ("the `users` table
  soft-deletes; filter `deleted_at IS NULL`"). Cut any line the agent would not get wrong.
- Normal volume: shouting makes current models over-apply a rule. State a hard boundary
  plainly with its reason.
- One final check with a retry limit, no ritual: "`scripts/validate.py out/` exits 0; on
  failure fix what it names, rerun up to 3 times, then report what remains." No scripted
  reasoning scaffolds.
- Defaults, not menus ("use pdfplumber; for scanned PDFs, pdf2image with pytesseract").
- Prescriptive only where fragile ("run exactly `migrate.py --verify --backup`"); templates
  over prose for output formats; plan, validate, execute for batch or destructive work.
- Every reference needs a load trigger: "read `references/api-errors.md` if the API returns
  non-200", never "see references/".
- Overlapping siblings steal triggers: add "Not for ... (use X)" to each.

## Scripts

Non-interactive (a prompt hangs a non-TTY agent shell); input from flags, env, or stdin. Short
`--help` with one example and the exit codes. Data to stdout, diagnostics to stderr.
Idempotent; `--dry-run` and `--confirm` for destructive work. Harnesses truncate past roughly
10-30K chars, so default to a summary with `--limit`/`--output`. Self-contained deps: PEP 723
with `uv run`, Deno `npm:`/`jsr:`, Ruby `bundler/inline`. Pin one-off tools (`uvx ruff@0.8.0`,
`npx eslint@9`).

## Output evals

Cases in `evals/evals.json`: realistic prompt, prose expected output, optional files. Start
with 2-3 and write assertions after seeing outputs. Run each with and without the skill, each
in a fresh context. Assertions are checkable, not vague or exact-phrase. Drop ones that pass
in both configs, fix ones that fail in both; pass-with, fail-without is the skill's value,
weighed against token and time cost. Compare versions with a blind LLM judge. Fix failures
generally, not per case; stop when gains plateau. Read execution traces, not only outputs.

## Done

The validator scores 100% and the evals pass. On a validator failure, fix what it names and
rerun up to 3 times, then report what remains.
