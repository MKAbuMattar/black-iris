# Script

## When

Write, review, or harden a production-ready script or small CLI tool in Bash, Python, JavaScript (Node), TypeScript, Go, or a GNU Makefile: validated arguments, diagnostics on stderr, distinct exit codes, clean interrupt handling, and Linux, macOS, and Windows support. Use this skill whenever the user asks for a script, a one-off tool, an automation, a batch file processor, a cron job, a make target, or a single-binary CLI, with phrasings like "write a script that ...", "automate this in python", "a quick shell script for my server", "make me a go CLI", "add a make target", "a node script to parse this", or "harden this .sh". Pick the language with the first word: `/black-iris:script go ...`. Not for a web server, a library package, a framework app, a notebook, or a CI pipeline file.

Needs: Per language: Bash 4+, Python 3.9+, Node.js 20+, TypeScript 5.4+, Go 1.22+, or GNU Make 3.82+, on Linux, macOS, or Windows.

One skill for every script language. The language decides the skeleton, the idioms,
and the done check; the goal is the same in each: a script someone else can run, read,
and trust at 3am.

## Pick the language

1. **A first word that names one** wins: `bash`, `python`, `javascript`, `typescript`,
   `go`, or `make` (`sh`, `py`, `js`, `node`, `ts`, `golang`, `makefile` mean the same).
2. **Otherwise the ask or the file decides**: "harden this .py", "add a target" to a
   Makefile, a repo whose scripts are all TypeScript.
3. **Otherwise ask once**, naming the two most likely. A wrong guess costs a rewrite.

Then load `references/script/<language>.md` and follow it. Each one holds that language's
skeleton, workflow, templates, and gotchas, and points at its own deeper references.

| Language | Start here | Deeper, when the start file points there |
|---|---|---|
| Bash | `references/script/bash.md` | `references/script/bash/anti-patterns.md`, `references/script/bash/cross-platform.md`, `references/script/bash/documentation.md`, `references/script/bash/patterns.md` |
| Python | `references/script/python.md` | `references/script/python/anti-patterns.md`, `references/script/python/cross-platform.md`, `references/script/python/documentation.md`, `references/script/python/package-managers.md`, `references/script/python/patterns.md` |
| JavaScript | `references/script/javascript.md` | `references/script/javascript/anti-patterns.md`, `references/script/javascript/cross-platform.md`, `references/script/javascript/documentation.md`, `references/script/javascript/package-managers.md`, `references/script/javascript/patterns.md`, `references/script/javascript/runtimes.md` |
| TypeScript | `references/script/typescript.md` | `references/script/typescript/anti-patterns.md`, `references/script/typescript/cross-platform.md`, `references/script/typescript/documentation.md`, `references/script/typescript/package-managers.md`, `references/script/typescript/patterns.md`, `references/script/typescript/runtimes-and-build.md` |
| Go | `references/script/go.md` | `references/script/go/anti-patterns.md`, `references/script/go/build-and-distribution.md`, `references/script/go/cross-platform.md`, `references/script/go/documentation.md`, `references/script/go/patterns.md` |
| Make | `references/script/make.md` | `references/script/make/anti-patterns.md`, `references/script/make/cross-platform.md`, `references/script/make/helm-kubectl-terraform.md`, `references/script/make/help-target.md`, `references/script/make/multi-env.md`, `references/script/make/patterns.md` |

## What every script gets

These hold in every language; the reference says how.

- **Arguments are validated before any work starts**, with a usage line on bad input.
- **Diagnostics go to stderr**, real output to stdout, so the script composes in a pipe.
- **One exit code per failure mode**, documented in the help text: 0 success, 1 generic,
  2 bad input, 130 interrupted. A failure is never a silent 0.
- **Interrupts clean up**: temp files go, partial output does not survive as if it were
  whole.
- **Writes are atomic** where a half-written file would hurt: write beside the target,
  then rename.
- **The repo's conventions win.** When editing an existing script, match its style,
  layout, and dependencies even where the reference prefers otherwise.

## Done when

The done check in the language's reference passes (its last workflow step names the
command and the target), and the script runs once on a real or fixture input. Fix what the check flags; after two rounds, report
any remaining failure with the reason it is deliberate.

## Gotchas

- A script that grows subcommands, a config file, and a plugin system has become an
  application. Say so and ask before building it as a script.
- The validators score structure, not behavior. A passing score with no real run proves
  only that the file looks right.
- A "quick" script the user will run on production data still gets the full error
  handling. Quick describes the size, not the care.
- Cross-platform claims need a run on the platform or a named reason it is safe;
  each reference lists that language's Windows and macOS traps.
