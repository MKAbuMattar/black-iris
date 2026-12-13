# Script

## When

Write, review, or harden a script or small CLI in Bash, Python, JavaScript (Node),
TypeScript, Go, or a GNU Makefile: a one-off tool, an automation, a batch file processor,
a cron job, a make target, a single-binary CLI, or "harden this .sh". The first word can
pick the language: `/black-iris:script go ...`. Not for a web server, a library package,
a framework app, a notebook, or a CI pipeline file.

Needs, per language: Bash 4+, Python 3.9+, Node.js 20+, TypeScript 5.4+, Go 1.22+, or
GNU Make 3.82+, on Linux, macOS, or Windows.

## Pick the language

1. A first word that names one wins: `bash`, `python`, `javascript`, `typescript`, `go`,
   or `make` (`sh`, `py`, `js`, `node`, `ts`, `golang`, `makefile` mean the same).
2. Otherwise the ask or the file decides: "harden this .py", a target for a Makefile, a
   repo whose scripts are all TypeScript.
3. Otherwise ask once, naming the two most likely. A wrong guess costs a rewrite.

Then load the start file. It holds the skeleton, templates, gotchas, and the done check.

| Language | Start here |
|---|---|
| Bash | `references/script/bash.md` |
| Python | `references/script/python.md` |
| JavaScript | `references/script/javascript.md` |
| TypeScript | `references/script/typescript.md` |
| Go | `references/script/go.md` |
| Make | `references/script/make.md`, plus `references/script/make/helm-kubectl-terraform.md` when wrapping those tools |

## What every script gets

These hold in every language, so the language files do not repeat them.

- Arguments are validated before any work starts, with a usage line on bad input, so a
  typo never half-runs a job.
- Diagnostics go to stderr and real output to stdout, so the script composes in a pipe.
  Colors only when the stream is a TTY and `NO_COLOR` is unset; CI logs and pipes get
  plain text.
- One exit code per failure mode, listed in the help: 0 success, 1 generic, 2 bad input,
  3 and up for named failures, 130 SIGINT, 143 SIGTERM. Stay within 0-255; a higher code
  is truncated. A failure is never a silent 0.
- Interrupts clean up: temp files go, and partial output does not survive as if whole.
- Writes are atomic where a half-written file would hurt: write a temp file in the
  target's own directory, then rename. A temp file elsewhere can sit on another
  filesystem, where the rename fails.
- Untrusted input never reaches a shell string (`eval`, `bash -c`, `shell=True`, `exec`):
  that is command injection. Pass an argument list.
- Destructive steps (`rm -rf`, destroy, prod deploy) get a confirmation prompt with an
  explicit `--yes` or `CI=true` bypass for non-interactive callers.
- The repo's conventions win. When editing an existing script, match its style, layout,
  and dependencies even where the reference prefers otherwise.

Third-party packages: the repo's lockfile picks the manager. Two lockfiles mean a
confused repo; say so before picking. With none, use a preference saved in memory, else
ask once and save the answer.

Cross-platform: get temp and home directories from the language's API, never a literal
`/tmp`, `~`, or `$HOME` (Windows has neither). Write LF and pin it with `.gitattributes`
(`* text eol=lf`), since a CRLF checkout breaks shebangs and Makefiles. Windows never
delivers SIGTERM; register it on POSIX only. A claim that the script runs on a platform
needs a run there or a named reason it is safe. For Linux variants, a container run is
cheap: `docker run --rm -v "$PWD:/work" -w /work alpine:3.20 sh -c 'apk add --no-cache bash && bash script.sh'`.

## Reference docs

A script others will run gets a man-page-style doc: inline at the top or a sibling
`<script>.md` (`README.md` for a packaged tool with a `bin`). Sections: Description,
Synopsis (`<required>`, `[optional]`), Options (short and long form, type, default),
Arguments, Environment variables (required or optional, default), Exit codes (every one),
Supported platforms with versions, Prerequisites (in the chosen package manager's
syntax), runnable Examples with realistic input, Files read or written, See also. Fill
every section; no `TODO` or `<...>` left. `--help` is the condensed form: usage, one line
per option, two examples, the exit codes. A throwaway script for one person gets a
five-line header comment instead.

## Done when

The language's validator, named in its start file, scores 90% or more, and the script
runs once on a real or fixture input. The validators score structure, not behavior, so
the run is what proves it works. Fix what they flag; after two rounds, report any
remaining failure with the reason it is deliberate.

## Gotchas

- A script that grows subcommands, a config file, and a plugin system has become an
  application. Say so and ask before building it as a script.
- A "quick" script the user will run on production data still gets the full error
  handling. Quick describes the size, not the care.
