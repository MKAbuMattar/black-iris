# README + terraform-docs

The README is static (Usage with a single and a wrapper example, Examples linking
`../../../examples/<service>/<resource>`, Notes, Provider documentation) around the
markers; `assets/terraform-module-developer/templates/terraform/README.md.tmpl` has it.
terraform-docs replaces only what sits between:

```markdown
<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
```

## `.terraform-docs.yml` (repo root, one for all modules)

The template is `assets/terraform-module-developer/templates/configs/terraform-docs.yml`.
Settings that matter:

- `output.mode: inject`; `replace` overwrites the whole README and wipes the static part.
- `output.template` wraps `{{ .Content }}` in the same two markers the README carries.
- `sort.by: required`, so the inputs a consumer must set come first.
- `settings.escape`, `hide-empty`, `lockfile`, `anchor`, `default`, `description` all
  `true`.

Run: `terraform-docs -c .terraform-docs.yml modules/<service>/<resource>`.

## Pre-commit and CI

```yaml
- repo: https://github.com/terraform-docs/terraform-docs
  rev: v0.19.0
  hooks:
    - id: terraform-docs-go
      args: ["--config=.terraform-docs.yml", "modules/"]
```

The hook regenerates stale READMEs and fails the commit until they are re-staged; that is
intended. terraform-docs does not render modules with `source = "../"`, so the wrapper is
not documented by the root run.

In GitHub Actions use `terraform-docs/gh-actions@v1` with `working-dir: modules`,
`config-file: .terraform-docs.yml`, `git-push: true`. Elsewhere install the binary:

```bash
curl -sSL https://github.com/terraform-docs/terraform-docs/releases/latest/download/terraform-docs-v0.19.0-linux-amd64.tar.gz \
  | tar xz -C /usr/local/bin terraform-docs
```
