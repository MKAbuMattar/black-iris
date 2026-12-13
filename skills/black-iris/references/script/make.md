# Make

Templates in `assets/script/make/templates/`: `simple.mk.template`,
`infrastructure.mk.template` (Terraform multi-env, `run_with_log`, state backup,
rollback), `helm-deploy.mk.template` (install/upgrade/rollback, stuck-release recovery),
`chart-package.mk.template` (lint/package/push to OCI), `binary-build.mk.template`.
Worked example: `assets/script/make/examples/terraform-multi-env.mk`.

Header: `SHELL := /bin/bash`, `.SHELLFLAGS := -euo pipefail -c`,
`.DEFAULT_GOAL := help`, `.DELETE_ON_ERROR:`,
`MAKEFLAGS += --warn-undefined-variables --no-print-directory`. Adding it to an old
Makefile can fail passing recipes; run its main targets after. Help greps `## ` comments;
group with `##@ Section`; `_helper` targets get no `##`.

## Patterns

- Enum inputs validated at parse time:
  `ifeq (,$(filter $(ENV),$(ALLOWED_ENVS)))` / `$(error ...)`. Key plan files, backend
  config, logs, and backups by each axis (`tf-$(ENV).tfplan`). Print a pinned value with
  `$(info ...)`.
- `LOG_FILE = ...` uses `=` so it sees each recipe's `$(eval CMD=...)`; strip ANSI from
  the log only.
- Optional flags: `_vf = $(if $(VALUES),-f $(VALUES))` expands to nothing when unset.
- Env layering: `-include .env.sample`, `-include .env`, `-include envs/$(INSTANCE).env`,
  then bare `export`.
- Confirmation: `[ "$(CI)" = "true" ] ||` read and require `destroy-$(ENV)`; the env in
  the string stops a habitual `destroy-dev` passing on prod.

## Terraform, Helm, kubectl

- Plan to `-out=tf-$(ENV).tfplan`, apply that file; `apply` errors if it is missing.
  `apply` and `destroy` depend on `backup-state` (`terraform state pull` to a timestamped
  file); `rollback` pushes the latest with `terraform state push` after a typed confirm.
- S3-compatible backends (MinIO, Ceph, R2, Wasabi): AWS env vars from a secrets file
  plus `AWS_ENDPOINT_URL_S3`, and `AWS_RESPONSE_CHECKSUM_VALIDATION=when_required` and
  `AWS_REQUEST_CHECKSUM_CALCULATION=when_required` because those backends lack headers
  Terraform 1.11+ validates. Drop both for real S3. Run the export with `@`.
- A release in `pending-install`, `pending-upgrade`, or `failed` blocks every upgrade;
  `helm uninstall` it before `helm upgrade --install ... --rollback-on-failure --wait
  --timeout 10m --cleanup-on-fail`. `--wait` without `--timeout` waits forever.
- Wedged upgrade where rollback cannot drain: scale Deployments and StatefulSets to 0,
  `kubectl delete pod --force --grace-period=0 --ignore-not-found` on non-Running pods,
  then `helm rollback $(RELEASE) $(REV) -n $(NS) --no-hooks --timeout 3m`. Purging PVCs
  destroys data: backup and confirmation gate first.
- Registry login: `echo "$$PASS" | helm registry login -u "$$USER" --password-stdin`.
- Idempotent kubectl: `get ns || create ns`; secrets via
  `create secret ... --dry-run=client -o yaml | kubectl apply -f -`.

## Done check

`make -n <main targets>` parses and `bash script/make/validate-makefile.sh <Makefile>`
scores 90% or more.

## Gotchas

- TAB indentation, or `*** missing separator`.
- Stock macOS make is 3.81 and silently ignores `.SHELLFLAGS`; use `gmake` or start
  critical recipes with `set -euo pipefail;`. `/bin/sh` is dash on Debian and Alpine.
- `$$VAR` for shell variables, `$(VAR)` for Make; quote both.
- Under `-e`, `cmd; rc=$$?` never assigns; use `cmd || rc=$$?`.
- Each recipe line is its own shell: `cd dir && cmd` or `$(MAKE) -C dir`.
- `.PHONY` every non-file target. `:=` by default; `TIMESTAMP = $(shell date)` changes
  mid-run. `$(shell)` in assignments runs at parse time, even for `make help`.
- Secrets: `@`-prefixed lines, `--password-stdin`, never echoed.
- `$(MAKE)` not `make`. `make -j` races shared logs; `.NOTPARALLEL:` or separate paths.
- Portable sed: `sed -i.bak -e '...' f && rm -f f.bak`; GNU-only traps as in Bash.
  BSD `xargs` already skips empty input.
- Windows: `ifeq ($(OS),Windows_NT)`, `EXT := .exe`, path separator `;`. CPUs: `nproc`,
  or `sysctl -n hw.logicalcpu` on macOS.
