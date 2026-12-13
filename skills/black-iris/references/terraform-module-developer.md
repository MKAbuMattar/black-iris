# Terraform Module Developer

## When

Create, review, or refactor a Terraform (1.3+) or OpenTofu (1.6+) module for any provider,
or wire terraform-docs, tflint, scanners, and module tests around it. Not for running
plan/apply against live infrastructure, Helm charts, or CI pipelines.

Shape: `modules/<service>/<resource>/` with `main.tf`, `variables.tf`, `outputs.tf`,
`versions.tf`, the same four under `wrappers/`, and a `README.md` with terraform-docs
markers; optional `tests/`. Examples in a peer `examples/<service>/<resource>/basic/`.
A repo with a different consistent shape: follow it and say where it departs.

## Workflow

1. Ask provider and version if unclear. Prefix is `<service>_<resource>`, hyphens as
   underscores (`vpc_subnet`).
2. `bash terraform-module-developer/scaffold-module.sh <service> <resource> <provider>
   <provider-version>` fills `assets/terraform-module-developer/templates/terraform/*.tmpl`
   and refuses to overwrite. Repo-root configs (`terraform-docs.yml`, `tflint.hcl`,
   `pre-commit-fragment.yaml`) are in `assets/terraform-module-developer/templates/configs/`;
   copy them to the repo root as `.terraform-docs.yml` and `.tflint.hcl`.
   `terraform-module-developer/setup-tooling.sh` installs the tools system-wide: ask first.
3. Read the resource's Registry page: every argument, nested block, exported attribute.
   Descriptions mirror registry wording.
4. Tests if asked: `references/terraform-module-developer/module-testing.md`.
5. Done check, from the module dir and again from `wrappers/` (a separate root):
   `terraform fmt -recursive && terraform init -backend=false && terraform validate`, then
   `bash terraform-module-developer/validate-module.sh <module-path>` at 100% (14 checks),
   then `terraform-docs -c .terraform-docs.yml <module-path>`. Same check failing after
   three fix rounds: stop and show the error.

Worked example: `assets/terraform-module-developer/examples/storage-bucket.md`.

## Conventions

- Every variable prefixed, wrappers too. Order: `_create` (bool, true), `_region`
  (null), `_name`, required, optional, `_tags` (`map(string)`, `{}`), `_timeouts`,
  dynamic-block vars. Heredoc descriptions starting
  `(Required|Optional, <Type>[, ForceNew])`; block vars list every field.
- `count = var.<prefix>_create ? 1 : 0` first, resource labelled `"this"`; `for_each` only
  in wrappers.
- Outputs: `try(element(concat(<res>.this.*.<attr>, [<default>]), 0), <fallback>)` with
  default/fallback `""`, `[]`, `{}`, `null`, `0`, `false` by type; survives `count = 0`,
  nulls, and attributes missing on the lower-bound provider. Description ends
  `Type: <Type>`. At least `_id`, `_name`, `_region` plus the canonical id (`_arn`,
  `_self_link`, `_urn`) and anything consumers wire on.
- No `any` types anywhere: `list(object({...}))` with `optional()`. An optional object
  field without `optional()` rejects input that omits it.
- One `_timeouts` object of `optional(string)`, default `{}`; defaults inline:
  `try(var.<prefix>_timeouts.create, "10m")` (update 10m, delete 3m).
- `data` and `locals` fold into `main.tf` (extra files break the 9-file count). Take IDs
  as inputs; `data` only for what the consumer cannot know.
- `>=` provider lower bound (validator rejects `~>`): oldest version with every field
  used, ideally 6+ months old.
- Region `null`; scope IDs (`enterprise_project_id`, `compartment_id`) optional. No
  `provider` blocks. Secrets `sensitive = true`. Tags merge a `Name` tag.
- Validation blocks for strict value lists. Required strings the provider rejects as
  `""` get no default or `null`.
- Wrappers: `module "wrapper" { source = "../", for_each = var.items }`, each arg
  `try(each.value.X, var.defaults.X, <type fallback>)`. Variables are exactly `defaults =
  object({...})` and `items = map(object({...}))`, same fields, all `optional`, both
  `default = {}`; complex root types mirrored verbatim in one outer `optional(...)`.
  Output is `output "wrapper" { value = module.wrapper }`. Keep wrappers even when unused.

## Providers

Mirror provider names: AWS `tags`/`region` (output `_arn`; EBS takes
`availability_zone`); Azure `location`, required `_resource_group_name`; GCP `labels`
(GCP `tags` are firewall tags), output `_self_link`; HuaweiCloud optional
`enterprise_project_id`, some tags are `{key, value}` lists; OCI `freeform_tags` +
`defined_tags` (`map(any)` allowed), required `_compartment_id`; DigitalOcean tags are
`list(string)`: `concat(var.<prefix>_tags, ["Name:${var.<prefix>_name}"])`; Cloudflare no
tags, required `_zone_id` or `_account_id`; Kubernetes/Helm labels in `metadata`.
Multi-provider: prefer two modules, else `_aws_enabled`-style counts and `coalesce` outputs.

## Docs and scanning

- `.terraform-docs.yml` at repo root: `output.mode: inject` (`replace` wipes the static
  README), `sort.by: required`. README needs `<!-- BEGIN_TF_DOCS -->` /
  `<!-- END_TF_DOCS -->` or terraform-docs appends or no-ops. It does not render
  `source = "../"`, so wrappers go undocumented. Hook: `terraform-docs-go` v0.19.0; CI:
  `terraform-docs/gh-actions@v1`.
- tflint: `tflint --init` after editing `.tflint.hcl`, then `tflint --recursive`;
  pre-commit arg `--args=--config=__GIT_WORKING_DIR__/.tflint.hcl`. Rulesets exist only
  for aws, azurerm, google.
- tfsec is merging into trivy: `trivy config --severity HIGH,CRITICAL modules/`; no
  upstream hook, use `repo: local`. checkov for compliance:
  `checkov -d modules/ --framework terraform`. One scanner in pre-commit, the other in CI.
- Fix every `CRITICAL`; `HIGH` fixed or ignored inline with a reason
  (`# tfsec:ignore:AWS017 # <reason>`). CI keeps `soft_fail: false`.

## Gotchas

- Dynamic blocks need `iterator = <name>_cfg`; guard with
  `can(length(var.x)) ? var.x : []`, not `!= null`. A single optional object is `[var.x]`.
- A new or renamed root variable needs two wrapper edits: a field in both objects in
  `wrappers/variables.tf` and a `try()` line in `wrappers/main.tf`. Neither fails
  `validate`.
- `terraform test` with `command = apply` creates real resources.
