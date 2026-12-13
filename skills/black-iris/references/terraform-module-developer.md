# Terraform Module Developer

## When

Create, review, or refactor a Terraform (1.3+) or OpenTofu (1.6+) module for any provider,
or wire terraform-docs, tflint, scanners, and module tests around it. Not for running
plan/apply against live infrastructure, Helm charts, or CI pipelines.

One module shape for every provider: 4 root files (`main.tf`, `variables.tf`, `outputs.tf`,
`versions.tf`), the same 4 under `wrappers/`, and a `README.md` whose tables terraform-docs
injects. A consumer who has used one module can use any of them, and the validator can
check the shape. When the repo already has a different but consistent shape, follow the
repo and say where it departs from this one; mixing the two is worse than either.

```
modules/<service>/<resource>/
+-- main.tf            # resource "..." "this", count = var.<prefix>_create ? 1 : 0
+-- variables.tf       # all vars prefixed <prefix>_, heredoc descriptions
+-- outputs.tf         # try/element/concat for every output
+-- versions.tf        # required_version + required_providers (>= lower bound)
+-- README.md          # static intro + BEGIN_TF_DOCS / END_TF_DOCS markers
+-- tests/             # optional *.tftest.hcl; the validator ignores it
+-- wrappers/
    +-- main.tf        # module "wrapper" { for_each = var.items, ... }
    +-- variables.tf   # typed `defaults` + `items` only
    +-- outputs.tf     # output "wrapper" { value = module.wrapper }
    +-- versions.tf    # identical to root
```

Repo-root tooling, set up once: `.terraform-docs.yml`, `.tflint.hcl`, the pre-commit
fragment (templates in `assets/terraform-module-developer/templates/configs/`). Working
examples live in a peer tree, `examples/<service>/<resource>/basic/`.

## Workflow

1. Ask the provider and version if unclear. The prefix is `<service>_<resource>`, hyphens
   as underscores (`vpc_subnet`).
2. Scaffold: `bash terraform-module-developer/scaffold-module.sh <service> <resource>
   <provider> <provider-version>`. It fills `assets/terraform-module-developer/templates/terraform/*.tmpl`
   and refuses to overwrite a module.
3. Read the resource's Terraform Registry page; capture every argument, nested block, and
   exported attribute. Variable descriptions mirror the registry wording.
4. Fill the files with `references/terraform-module-developer/module-anatomy.md`; provider
   quirks in `references/terraform-module-developer/provider-conventions.md`.
5. Docs, scanning, tests as asked: `references/terraform-module-developer/readme-and-terraform-docs.md`,
   `references/terraform-module-developer/security-scanning.md`,
   `references/terraform-module-developer/module-testing.md`.
   `terraform-module-developer/setup-tooling.sh` installs the tools.
6. Done check, from the module directory and again from `wrappers/` (a separate root, so a
   typo there is invisible from the module root):
   `terraform fmt -recursive && terraform init -backend=false && terraform validate`, then
   `bash terraform-module-developer/validate-module.sh <module-path>` at 100% (14 checks),
   then `terraform-docs -c .terraform-docs.yml <module-path>` fills the tables. If the same
   check still fails after three rounds of fixes, stop and show the user the error.

Worked examples: `assets/terraform-module-developer/examples/{simple-module,dynamic-blocks,multi-block,module-test}.md`.

## Conventions and why

Reviewing a module means checking it against this list.

- **Prefix every variable** (`vpc_subnet_name`, not `name`): consumers compose many
  modules, and unprefixed names collide. Wrapper fields use the same prefixed names.
- **`count = var.<prefix>_create ? 1 : 0`** first in the resource, labelled `"this"`;
  `for_each` only at the wrapper layer. Terraform rejects both on one resource.
- **Outputs use `try(element(concat(<res>.this.*.<attr>, [<default>]), 0), <fallback>)`**,
  which survives `count = 0`, null attributes, and attributes missing on the lower-bound
  provider version. A direct `.this.id` breaks when the resource is disabled.
- **No `list(any)` / `map(any)` / `type = any`**, wrappers included. Use
  `list(object({...}))` with `optional()`, so a typo or wrong type fails at plan time
  instead of being silently ignored.
- **One `<prefix>_timeouts` object**, not three timeout variables.
- **`data` and `locals` fold into `main.tf`**; extra root `.tf` files break the 9-file count.
- **Take IDs as inputs, not `data` lookups**: a `data` block that picks "the right" subnet
  hides a decision that is the consumer's. Keep `data` for what the consumer cannot know
  (current account ID, tenant, latest image by filter).
- **Provider versions use a `>=` lower bound**, not `~>`; the validator rejects `~>`.
- **Region defaults to `null`** and account-scoping fields (`enterprise_project_id`,
  `compartment_id`) stay optional, so the provider-level config wins and no author's
  environment leaks into a reusable module.
- **Tags merge a `Name` tag** from `<prefix>_name` into consumer tags.
- **Modules never declare `provider` blocks**, only `required_providers`; the consumer
  configures providers.
- **Secret inputs and outputs set `sensitive = true`.**
- **terraform-docs owns the tables** between the markers (`mode: inject`); one
  `.terraform-docs.yml` at the repo root. Hand-written tables go stale.
- **Keep `wrappers/` even with no batch use today**; the validator counts it.

## Gotchas

- **Dynamic blocks need `iterator = <name>_cfg`.** Without it the block name shadows the
  variable and `rules.value` is ambiguous.
- **`for_each = var.x != null ? var.x : []` is the wrong guard**; use
  `can(length(var.x)) ? var.x : []`.
- **Every new or renamed root variable needs two wrapper edits**: a field in both typed
  objects in `wrappers/variables.tf` and a `try()` line in `wrappers/main.tf`. Missing the
  first rejects the field; missing the second makes it unreachable. Neither fails
  `validate`. Then rerun terraform-docs.
- **Provider field names differ** (`region` vs `location`, `tags` vs `labels`, DigitalOcean
  tags are `list(string)`); mirror the provider, don't normalize.
- **`terraform test` with `command = apply` creates real resources**; keep it to a
  sandbox account, gated in CI, and use `mock_provider` for plan-only tests on PRs.
- **README markers missing** means terraform-docs appends or no-ops instead of injecting.
