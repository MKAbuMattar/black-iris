# Script

## When

Write, review, or harden a script or small CLI in Bash, Python, JavaScript (Node),
TypeScript, Go, or a GNU Makefile: a one-off tool, an automation, a batch file processor,
a cron job, a make target, a single-binary CLI, or "harden this .sh". The first word can
pick the language: `/black-iris:script go ...`. Not for a web server, a library package,
a framework app, a notebook, or a CI pipeline file.

Floors: Bash 4+, Python 3.9+, Node.js 20+, TypeScript 5.4+, Go 1.22+, GNU Make 3.82+.

## Pick the language

A first word that names one wins (`bash`/`sh`, `python`/`py`, `javascript`/`js`/`node`,
`typescript`/`ts`, `go`/`golang`, `make`/`makefile`); else the ask or file decides; else
ask once, naming the two likeliest. Then load the start file: templates, gotchas, check.

| Language | Start here |
|---|---|
| Bash | `references/script/bash.md` |
| Python | `references/script/python.md` |
| JavaScript | `references/script/javascript.md` |
| TypeScript | `references/script/typescript.md` |
| Go | `references/script/go.md` |
| Make | `references/script/make.md` |

Each start file names its templates under `assets/script/` and its validator under
`script/`.

## What every script gets

- Arguments validated before any work, with a usage line on bad input.
- Diagnostics to stderr, output to stdout. Colors only on a TTY with `NO_COLOR` unset.
- One exit code per failure mode, listed in help: 0 ok, 1 generic, 2 bad input, 3+
  named failures, 130 SIGINT, 143 SIGTERM. Stay within 0-255. Never a silent 0.
- Interrupts clean up temp files; partial output never survives as if whole.
- Atomic writes: temp file in the target's own directory, then rename (a temp file on
  another filesystem makes the rename fail).
- Untrusted input never reaches a shell string (`eval`, `bash -c`, `shell=True`); pass
  an argument list.
- Destructive steps get a confirmation prompt with a `--yes` or `CI=true` bypass.
- Editing an existing script: its style, layout, and dependencies win.

Packages: the lockfile picks the manager. Two lockfiles: say so before picking. None:
use a preference saved in memory, else ask once and save it.

Cross-platform: temp and home dirs from the language API, never literal `/tmp`, `~`, or
`$HOME`. Pin LF with `.gitattributes` (`* text eol=lf`); CRLF breaks shebangs and
Makefiles. Windows never delivers SIGTERM; register it on POSIX only. A platform claim
needs a run there or a named reason. Linux variant check:

    docker run --rm -v "$PWD:/work" -w /work alpine:3.20 sh -c 'apk add --no-cache bash && bash script.sh'

## Reference docs

A script others run gets a man-page doc, inline or a sibling `<script>.md` (`README.md`
for a packaged tool): Description, Synopsis, Options (short/long, type, default),
Arguments, Environment variables, Exit codes (all), Platforms with versions,
Prerequisites, runnable Examples, Files, See also. No `TODO` left. `--help` is the short
form: usage, one line per option, two examples, exit codes. A throwaway gets a five-line
header comment.

## Done when

The language's validator scores 90% or more and the script runs once on a real or
fixture input (validators score structure, not behavior). After three fix rounds, report
any remaining failure with why it is deliberate.

## Gotchas

- Subcommands plus a config file plus plugins is an application. Say so and ask.
- A "quick" script run on production data still gets full error handling.
