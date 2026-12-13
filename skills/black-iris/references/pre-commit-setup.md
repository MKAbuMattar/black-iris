# Pre-commit setup

## When

Commit-time hooks for any git repo: format, lint, cheap type checks, secret and large-file
blocking, Conventional Commit messages. Default is the `pre-commit` framework; Husky +
lint-staged + Prettier only for a pure-Node repo whose user asked for Husky by name. Not for
CI pipeline checks (gitops-pipeline-developer).

Goal: a fresh `git commit` formats and lints the staged files and fails with a readable error,
in under about 10 seconds for a typical change; anything slower moves to `pre-push` or CI.
Leave a working config the user likes alone unless asked, and show the diff before replacing
one.

## The work

Run `bash pre-commit-setup/detect-languages.sh` (prints tags like `node python shell`) and
configure only what it finds. Start from
`assets/pre-commit-setup/templates/pre-commit-config-multi-language.yaml`, which holds a
pinned block per language plus the universal hygiene and secret hooks, and strip it to the
repo; `pre-commit-config-minimal.yaml` is universal-only, for docs, infra, or unknown repos.
Install with `pre-commit install`, adding `--hook-type commit-msg` or `--hook-type pre-push`
for hooks on those stages.

Add a commit-msg hook only when `git log --oneline -20` already shows Conventional Commits, a
release tool (semantic-release, changesets, release-please) needs them, or the user asked;
enforcing a format a team does not use blocks their work. Pick by repo: `commitlint` for Node
(via Husky `.husky/commit-msg`: `npx --no-install commitlint --edit "$1"`), `commitizen` for
polyglot or non-Node, `conform` (a Go binary) when neither Node nor Python is wanted, or a
`local` regex hook for zero dependencies, which loses body and footer rules.

**Done:** `pre-commit run --all-files` passes on its second run. The first run reformats
existing files, so warn the user before it. After three rounds of fixes that still fail, stop
and show the failing hooks rather than loosening them. Then commit the config and tell the
user what is now blocked, and that `git commit --no-verify` (or `SKIP=<id>` for one hook) is
the emergency bypass.

## Husky track

Files: `assets/pre-commit-setup/templates/husky-pre-commit`, `lintstagedrc.json`, and
`prettierrc.json` (only if no Prettier config exists, including a `prettier` key in
`package.json`). Use the package manager the lockfile names. `npx husky init` writes
`.husky/pre-commit` and the `prepare` script. Husky v9 needs no shebang and removed
`husky add`: create hook files directly. Typecheck and tests on every commit only when the
user asks; they blow the time budget. Switch to `pre-commit` when the repo gains a non-JS
language or CI runs without Node.

## Gotchas

- **Husky fights polyglot repos.** lint-staged shares the project's `node_modules` and has no
  isolation for `mypy`, `phpstan`, `golangci-lint`; `pre-commit` gives each hook its own
  environment.
- **Pin `rev:` to a tag**, not `main` or `HEAD`, or upstream changes break the hook.
  `pre-commit autoupdate` can pull a breaking major, so rerun `--all-files` after it.
- **Type checkers are project-scoped.** `tsc`, `mypy`, PHPStan miss cross-file errors when run
  per file; run them as a `pass_filenames: false` hook, usually on `pre-push`.
- **Pick one secret scanner.** `gitleaks` flags any match (allow one with a
  `# gitleaks:allow` comment); `detect-secrets` needs a `.secrets.baseline` and flags only new
  findings, which suits a repo already holding test fixtures.
- **`check-yaml` needs `--unsafe`** for CI and Kubernetes files with custom tags; it still
  catches syntax errors. `detect-aws-credentials` needs `--allow-missing-credentials` or it
  errors on machines with no AWS config.
- **Raise `check-added-large-files`** (`--maxkb=2000`) for repos with fixtures rather than
  disabling it; large binaries belong in Git LFS.
- **`core.hooksPath`** set by an old Husky or org config makes `pre-commit install` refuse.
  Unset it deliberately (`git config --unset-all core.hooksPath`).
- **"files were modified by this hook"** is a formatter doing its job: re-stage and commit.
- **CI without a cache** for `~/.cache/pre-commit/` re-clones every hook each build.
- **Custom hooks run on Windows, macOS, and Linux**, so prefer a framework hook; a `local`
  one uses POSIX shell or names the OS and binary it needs.
- **Hooks live in the committed config**, not local git config the team cannot review.
