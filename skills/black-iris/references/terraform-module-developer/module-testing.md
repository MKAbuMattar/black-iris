# Module testing

Two layers: a peer `examples/<service>/<resource>/{basic,complete}/` tree that calls the
module as a consumer would (`source = "../../../modules/<service>/<resource>"`), and
`tests/*.tftest.hcl` inside the module for the native test framework (Terraform 1.6+).
`assets/terraform-module-developer/examples/module-test.md` is a full worked set.

## tftest files

`tests/basic.tftest.hcl` (plan-only), `tests/validation.tftest.hcl`,
`tests/integration.tftest.hcl` (apply against a sandbox).

```hcl
run "create_disabled" {
  command = plan
  variables {
    <prefix>_create = false
    <prefix>_name   = "test-<resource>"
  }
  assert {
    condition     = length(<provider>_<service>_<resource>.this) == 0
    error_message = "expected zero <resource> when create=false"
  }
}

run "rejects_empty_name" {
  command = plan
  variables { <prefix>_name = "" }
  expect_failures = [var.<prefix>_name]   # passes when the validation block fires
}

run "mocked" {
  command   = plan
  providers = { <provider> = mock_provider <provider> }   # no credentials needed
}
```

`command = apply` creates real resources. Namespace names per run
(`"test-${run.name}-..."`) so parallel runs don't collide, and rely on the framework's
auto-cleanup.

```bash
cd modules/<service>/<resource>
terraform init -test-directory=tests
terraform test -test-directory=tests -filter=tests/basic.tftest.hcl
```

## CI

- Plan tests (mocked) on every PR touching `modules/**/*.tf` or `**/*.tftest.hcl`.
- `terraform init -backend=false && terraform plan -input=false` on every example, with
  `TF_VAR_region` injected.
- Apply tests only from the repo, not forks
  (`if: github.event.pull_request.head.repo.full_name == github.repository`), under an
  `environment:` with sandbox credentials as environment secrets; or on a schedule or
  post-merge, since they are slow and flaky on every PR.

## terratest

Reach for `github.com/gruntwork-io/terratest/modules/terraform` only when the native
assertions can't express the check (HTTP probes, retries). Point `TerraformDir` at an
example, `defer terraform.Destroy(t, opts)`, then `terraform.InitAndApply` and
`terraform.Output`.
