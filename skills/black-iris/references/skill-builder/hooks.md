# Auto-suggest hook (`task-tracker.py`)

Load when installing, tuning, or debugging the "asked three times, offer a skill" hook. It is a
Claude Code `UserPromptSubmit` hook (https://code.claude.com/docs/en/hooks).

## How it decides

Each prompt is tokenized (lowercase, no punctuation, stopwords, or short tokens, light
stemming) and compared with past prompts in `~/.claude/skill-builder-history.jsonl` by
overlap coefficient, `|A & B| / min(|A|, |B|)`. When enough recent prompts pass the threshold,
it emits a `<system-reminder>` with the count, a kebab-case name seed from the shared tokens,
and an instruction to ask the user before scaffolding. A 30-minute cooldown stops repeat
nags. History rotates at 5,000 lines. Any exception exits 0, so it never blocks a prompt.

## Install

`bash skill-builder/install-hook.sh` writes the entry to `~/.claude/settings.json`, backs up
the old file to `settings.json.bak`, keeps other hooks, and upgrades in place on rerun. Flags:
`--dry-run`, `--uninstall`, `--repeats N`, `--history PATH`, `--project`. Restart the session
afterwards: settings load once at session start, which is why the entry's self-monitor covers
the current one.

By hand, the `command` needs an absolute path, because Claude Code does not expand `~` or
`$HOME` there: `python3 /abs/path/skill-builder/task-tracker.py`.

## Tuning

Environment variables on the hook command:

| Variable | Default | Effect |
|---|---|---|
| `TASK_TRACKER_REPEATS` | `3` | Similar prompts, current included, before it fires. `2` while curating skills. |
| `TASK_TRACKER_THRESHOLD` | `0.3` | Overlap needed. Never fires: try `0.2`-`0.25`. Fires on unrelated prompts: `0.4`-`0.5`. |
| `TASK_TRACKER_WINDOW` | `30` | History window in days. |
| `TASK_TRACKER_HISTORY` | `~/.claude/skill-builder-history.jsonl` | Prompt log. `/dev/null` disables persistence. |
| `TASK_TRACKER_DEBUG` | unset | `1` logs tokens, overlaps, and tracebacks to `~/.claude/skill-builder-debug.log`. |

Test without Claude Code by piping `{"prompt":"..."}` to `python3 skill-builder/task-tracker.py`
three times with similar prompts; the third prints the reminder. Reset with
`rm ~/.claude/skill-builder-history.jsonl`.

The history is plain text on disk. On a shared machine, or if prompts hold secrets, set the
history to `/dev/null`.

### Gotcha: project-scope hook erased after a permission auto-grant

With `--project`, Claude Code may rewrite `./.claude/settings.local.json` when it auto-grants
a permission mid-session and drop keys it does not manage, such as `hooks`. Symptom: the
`hooks` block vanishes while `permissions.allow` grows. User scope is not auto-rewritten, so
install there unless the user accepts that risk.
