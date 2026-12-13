# Pre-commit setup

## When

Commit-time hooks for any git repo: format, lint, cheap type checks, secret and large-file
blocking, Conventional Commit messages. Default is the `pre-commit` framework; Husky +
lint-staged + Prettier only for a pure-Node repo whose user asked for Husky by name. Not for
CI pipeline checks (gitops-pipeline-developer).

Goal: a fresh `git commit` formats and lints staged files in under about 10 seconds; slower
checks move to `pre-push` or CI. Leave a working config alone unless asked; show the diff
before replacing one.

## The work

Run `bash pre-commit-setup/detect-languages.sh` (prints tags like `node python shell`) and
configure only what it finds. Start from
`assets/pre-commit-setup/templates/pre-commit-config-multi-language.yaml` (pinned block per
language plus hygiene and secret hooks) and strip it; `pre-commit-config-minimal.yaml` is
universal-only. Install with `pre-commit install`, plus `--hook-type commit-msg` or
`--hook-type pre-push` for those stages.

Add a commit-msg hook only when `git log --oneline -20` already shows Conventional Commits, a
release tool needs them, or the user asked. `commitlint` for Node (Husky `.husky/commit-msg`:
`npx --no-install commitlint --edit "$1"`), `commitizen` for polyglot, `conform` when neither
Node nor Python is wanted, a `local` regex hook for zero deps (loses body and footer rules).

**Done:** `pre-commit run --all-files` passes on its second run (warn first: the first run
reformats files). After three failing rounds, stop and show the failing hooks rather than
loosening them. Tell the user what is blocked and that `git commit --no-verify` or
`SKIP=<id>` is the bypass.

## Husky track

Templates: `assets/pre-commit-setup/templates/husky-pre-commit`, `lintstagedrc.json`,
`prettierrc.json` (only if no Prettier config exists, including a `prettier` key in
`package.json`). Use the lockfile's package manager. `npx husky init` writes
`.husky/pre-commit` and `prepare`. Husky v9 needs no shebang and removed `husky add`: write
hook files directly. Switch to `pre-commit` when a non-JS language appears; lint-staged shares
`node_modules` and cannot isolate `mypy`, `phpstan`, `golangci-lint`.

## Gotchas

- Pin `rev:` to a tag. `pre-commit autoupdate` can pull a breaking major; rerun `--all-files`.
- `tsc`, `mypy`, PHPStan miss cross-file errors per file: `pass_filenames: false`, usually on
  `pre-push`.
- One secret scanner: `gitleaks` (allow with `# gitleaks:allow`) or `detect-secrets` (needs
  `.secrets.baseline`, flags only new findings; suits repos with fixtures).
- `check-yaml` needs `--unsafe` for CI and Kubernetes custom tags. `detect-aws-credentials`
  needs `--allow-missing-credentials`.
- Raise `check-added-large-files` (`--maxkb=2000`) rather than disabling it.
- A `core.hooksPath` from old Husky makes `pre-commit install` refuse:
  `git config --unset-all core.hooksPath`, deliberately.
- Cache `~/.cache/pre-commit/` in CI. `local` hooks use POSIX shell or name the OS they need.
