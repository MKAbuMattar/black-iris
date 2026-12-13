# Make

GNU Makefiles: strict shell, parse-time validated inputs, logging, and confirmation gates
on anything destructive.

## Skeleton

Strict shell flags stop a failed step inside a pipeline or a `;`-joined line from passing
silently (`cd build/; rm -rf *` deletes the wrong tree when `cd` fails). `help` as the
default goal makes bare `make` safe to type. `.DELETE_ON_ERROR` removes a half-built
target; `--warn-undefined-variables` catches typos.

```makefile
SHELL         := /bin/bash
.SHELLFLAGS   := -euo pipefail -c
.DEFAULT_GOAL := help
.DELETE_ON_ERROR:
MAKEFLAGS     += --warn-undefined-variables --no-print-directory

# ---- Configuration --------------------------------------------------
ALLOWED_ENVS := dev staging prod
ENV          ?= dev
ifeq (,$(filter $(ENV),$(ALLOWED_ENVS)))
$(error ENV must be one of: $(ALLOWED_ENVS))
endif

TIMESTAMP := $(shell date +"%Y-%m-%d_%H-%M-%S")
LOG_DIR   := logs/$(ENV)

# ---- Pre-flight -----------------------------------------------------
.PHONY: check-tools
check-tools:
	@command -v terraform >/dev/null 2>&1 || { echo "terraform not installed"; exit 1; }
	@echo "Tools verified"

# ---- Help -----------------------------------------------------------
.PHONY: help
help:  ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
	  awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2}'
```

Adding the strict header to an old Makefile can make passing recipes fail, so run its
main targets after. For a long file, group help with `##@ Section` lines and this awk:

```makefile
	@awk 'BEGIN {FS = ":.*##"; printf "Usage:\n  make \033[36m<target>\033[0m\n"} \
	  /^[a-zA-Z_-]+:.*?##/ { printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2 } \
	  /^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5) }' $(MAKEFILE_LIST)
```

Leave internal `_helper` targets without `##` so they stay out of help.

## Templates

Start from the closest file in `assets/script/make/templates/`: `simple.mk.template`
(lint / build / test), `infrastructure.mk.template` (Terraform multi-env with logging,
state backup, rollback), `helm-deploy.mk.template` (install / upgrade / rollback /
uninstall with timing), `chart-package.mk.template` (lint / package / push to OCI),
`binary-build.mk.template` (cross-platform binary build).
`assets/script/make/examples/terraform-multi-env.mk` is a complete worked file. Wrapping
Helm, kubectl, or Terraform: `references/script/make/helm-kubectl-terraform.md`.

## Patterns

Logging every run with its exit code, per target. `LOG_FILE` uses `=` so it picks up the
`$(eval CMD=...)` each recipe sets:

```makefile
LOG_FILE = $(LOG_DIR)/$(CMD)_$(TIMESTAMP).log

define run_with_log
	@mkdir -p $(LOG_DIR)
	@echo "===== $(CMD) START $(TIMESTAMP) =====" | tee -a $(LOG_FILE)
	@cd $(LAYER); EXIT_CODE=0; \
	$(1) 2>&1 | sed 's/\x1b\[[0-9;]*m//g' | tee -a ../$(LOG_FILE) || EXIT_CODE=$$?; \
	echo "===== $(CMD) END (EXIT: $$EXIT_CODE) =====" | tee -a ../$(LOG_FILE); \
	exit $$EXIT_CODE
endef

plan:
	$(eval CMD=plan)
	$(call run_with_log,terraform plan -out=tf-$(ENV).tfplan)
```

The `sed` strips ANSI codes from the log only.

Optional flags: `VAR_ARGS := $(foreach v,$(VARS),-var $(v))` and `_vf = $(if
$(VALUES),-f $(VALUES))` expand to nothing when unset. Shared multi-step bodies go in a
`define` taking `$(1)`, called from `target: ; $(call body,arg)`.

Multiple axes (`ENV`, `LAYER`, `REGION`): validate each with the same `$(filter ...)`
block, and key plan files, backend config, logs, and state backups by them
(`tf-$(ENV).tfplan`, `backend/$(ENV)/backend.hcl`). When a layer pins `ENV`, print it with
`$(info ...)` so the user does not think their value was ignored. Layered env files:

```makefile
-include .env.sample              # committed defaults
-include .env                     # local, gitignored
ifneq ($(INSTANCE),)
  -include envs/$(INSTANCE).env   # per-instance, later wins
endif
export                            # every variable reaches helm, kubectl, scripts
```

Instances can be discovered by looping over `envs/*.env` with `$(MAKE) deploy-instance
INSTANCE=$$(basename $$f .env)`.

Confirmation gate with an explicit CI bypass:

```makefile
destroy: backup-state
	@[ "$(CI)" = "true" ] || { \
		read -p "Type 'destroy-$(ENV)' to confirm: " confirm; \
		[ "$$confirm" = "destroy-$(ENV)" ] || (echo "Cancelled"; exit 1); \
	}
	terraform destroy
```

The environment in the string stops a habitual `destroy-dev` from passing when `ENV=prod`;
a `sleep` or `[y/N]` gets typed through.

## Done check

`make -n <main targets>` parses cleanly and `bash script/make/validate-makefile.sh
<Makefile>` scores 90% or more (strict shell, `.PHONY`, help, env validation, TAB
indentation, `$$` in recipes, `$(MAKE)`, confirmation gates, portable `sed -i`, `:=`
hygiene, pre-flight target).

## Gotchas

- Recipes are TAB-indented. Spaces give `*** missing separator. Stop.` Set
  `indent_style = tab` for `Makefile` in `.editorconfig`.
- `.SHELLFLAGS` arrived in GNU Make 3.82. Stock macOS `make` is 3.81 and silently
  ignores it, so recipes run without `-euo pipefail`. Use `gmake`, or start critical
  recipes with `set -euo pipefail;`. `/bin/sh` is dash on Debian and Alpine, so pin
  `SHELL := /bin/bash`.
- `$VAR` in a recipe is expanded by Make, usually to empty. Use `$$VAR` for shell
  variables and `$(VAR)` for Make variables; quote both, since Make does not.
- With `-e` in `.SHELLFLAGS`, `cmd; rc=$$?` never reaches the assignment when `cmd`
  fails. Capture with `cmd || rc=$$?`.
- Each logical recipe line is a separate shell: a bare `cd dir` on its own line does not
  carry to the next. Use `cd dir && cmd` or `$(MAKE) -C dir`.
- Declare every non-file target `.PHONY`; a stray file named `deploy` or `clean`
  otherwise makes Make report it up to date and skip it.
- Use `:=` by default. `=` re-expands on every reference, so `TIMESTAMP = $(shell date)`
  changes mid-run; keep `=` for values that depend on a later `$(eval CMD=...)`.
- `$(shell ...)` in an assignment runs at parse time, before any target, even for
  `make help`. Keep side effects out of it.
- Validate enum inputs at parse time with `$(filter ...)` + `$(error ...)`; a recipe
  check runs only after prerequisites have already started. `$(error)` for a missing
  required tool, `$(warning)` for an optional one.
- Secrets: prefix the line with `@`, read them from env vars or a secrets file, pass
  them with `--password-stdin`, and never `echo` them. A Make variable holding a secret
  is printed whenever the recipe line is echoed.
- `$(MAKE)`, not `make`, for sub-invocations, so `-n`, `-j`, and `MAKEFLAGS` propagate.
- `make -j` races targets that share a log or temp file. Mark ordered workflows
  `.NOTPARALLEL:` or give each target its own paths.
- `sed -i` has no spelling that works on both GNU and BSD except a backup suffix:
  `sed -i.bak -e '...' f && rm -f f.bak`. The other GNU-only traps match Bash's
  (`readlink -f`, `date -d`, `find -printf`, `xargs -r`, `grep -P`).
- Windows: `ifeq ($(OS),Windows_NT)` is the reliable check, since `uname` may be absent.
  Set `EXT := .exe` and a path-list separator `;` (`:` elsewhere), as PyInstaller's
  `--add-data src$(SEP)dst` needs. CPU count: `nproc` on Linux, `sysctl -n
  hw.logicalcpu` on macOS.
