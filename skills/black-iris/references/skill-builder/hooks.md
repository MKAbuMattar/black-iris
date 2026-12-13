# Auto-suggest hook (`task-tracker.py`)

Load when installing, tuning, or debugging the "asked three times, offer a skill" hook, a Claude
Code `UserPromptSubmit` hook (https://code.claude.com/docs/en/hooks).

It tokenizes each prompt and compares it with `~/.BLACK_IRIS_AGENTS/skill-builder/history.jsonl` by
overlap coefficient `|A & B| / min(|A|, |B|)`. Enough recent matches emit a reminder with a
name seed and an instruction to ask before scaffolding. 30-minute cooldown; history rotates at
5,000 lines; any exception exits 0.

## Install

`bash skill-builder/install-hook.sh` (user-run) writes `~/.claude/settings.json`, backs up to
`settings.json.bak`, keeps other hooks, upgrades on rerun. Flags: `--dry-run`, `--uninstall`,
`--repeats N`, `--history PATH`, `--project`. Restart the session after. By hand, `command`
needs an absolute path; Claude Code does not expand `~` or `$HOME` there.

## Tuning

Env vars on the command: `TASK_TRACKER_REPEATS` (3), `TASK_TRACKER_THRESHOLD` (0.3; never
fires: 0.2-0.25, fires on unrelated: 0.4-0.5), `TASK_TRACKER_WINDOW` (30 days),
`TASK_TRACKER_HISTORY` (`/dev/null` disables; use it on shared machines or if prompts hold
secrets), `TASK_TRACKER_DEBUG=1` (logs to `~/.BLACK_IRIS_AGENTS/skill-builder/debug.log`).

Test: pipe `{"prompt":"..."}` to `python3 skill-builder/task-tracker.py` three times with
similar prompts; the third prints the reminder. Reset with
`rm ~/.BLACK_IRIS_AGENTS/skill-builder/history.jsonl`.

### Gotcha: project-scope hook erased after a permission auto-grant

With `--project`, Claude Code may rewrite `./.claude/settings.local.json` on a
permission auto-grant and drop the `hooks` block. User scope is not rewritten; prefer it.
