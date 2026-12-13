# Security scanning

Three layers: tflint (lint), tfsec or trivy (misconfiguration), checkov (compliance).
`terraform-module-developer/setup-tooling.sh` installs them. Templates:
`assets/terraform-module-developer/templates/configs/tflint.hcl` and
`pre-commit-fragment.yaml` (pre-commit-terraform `v1.96.1`, tfsec `v1.28.11`).

## tflint

The template pins `tflint-ruleset-aws` 0.32.0, `-azurerm` 0.27.0, `-google` 0.30.0; keep
only the providers the repo uses. HuaweiCloud, OCI, DigitalOcean, and Cloudflare had no
first-party ruleset as of late 2025; the base `terraform` plugin still applies. Run
`tflint --init` after editing `.tflint.hcl`, then `tflint --recursive` (or
`--chdir=<module>`). In pre-commit the config path is
`--args=--config=__GIT_WORKING_DIR__/.tflint.hcl`.

## tfsec / trivy

tfsec is being merged into `trivy config`; new repos use trivy, which also scans
Dockerfiles, Helm, and Kubernetes manifests.

```bash
tfsec modules/ --minimum-severity=HIGH
trivy config --severity HIGH,CRITICAL modules/
```

trivy has no upstream pre-commit hook; use a `repo: local` hook with
`entry: trivy config --severity HIGH,CRITICAL .`, `language: system`,
`pass_filenames: false`, `types: [terraform]`.

## checkov

For compliance frameworks (SOC2, PCI-DSS, HIPAA, ISO 27001, CIS):
`pipx install checkov`, then `checkov -d modules/ --framework terraform`. Pre-commit:
`bridgecrewio/checkov` rev `3.2.255`, args `-d modules --framework terraform --quiet`.

Most findings overlap with tfsec. Run one scanner in pre-commit and, if both are wanted,
the other in CI; two in pre-commit show developers every finding twice.

## Triage

Fix every `CRITICAL` (public exposure, plaintext credentials). Fix `HIGH` or ignore it
inline with the reason, because a bare ignore is unmaintainable:

```hcl
# tfsec:ignore:AWS017 # bucket encryption handled at the org level
```

Defer `MEDIUM`/`LOW` to a tracked issue with `--minimum-severity=HIGH` rather than
disabling the scanner. In CI (`aquasecurity/tfsec-action@v1.0.3`,
`terraform-linters/setup-tflint@v4`) keep `soft_fail: false`; a scanner that cannot fail
the PR is noise. CI is the contract even when pre-commit runs the same hooks.
