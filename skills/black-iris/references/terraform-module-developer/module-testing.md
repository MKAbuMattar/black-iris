# Module testing

Two layers: peer `examples/<service>/<resource>/{basic,complete}/` calling
`source = "../../../modules/<service>/<resource>"`, and `tests/*.tftest.hcl` (Terraform
1.6+; `mock_provider` 1.7+): `basic` (plan-only), `validation`, `integration` (apply in a sandbox).

```hcl
run "create_disabled" {
  command = plan
  variables { <prefix>_create = false }
  assert {
    condition     = length(<provider>_<service>_<resource>.this) == 0
    error_message = "expected zero when create=false"
  }
}

run "rejects_empty_name" {
  command = plan
  variables { <prefix>_name = "" }
  expect_failures = [var.<prefix>_name]
}

mock_provider "<provider>" {
  alias = "fake"
}

run "mocked" {
  command   = plan
  providers = { <provider> = <provider>.fake }
}
```

Apply runs: namespace names per run (`"test-${run.name}-..."`).

```bash
terraform init -test-directory=tests
terraform test -test-directory=tests -filter=tests/basic.tftest.hcl
```

CI: mocked plan tests on every PR touching `modules/**/*.tf` or `**/*.tftest.hcl`;
`terraform init -backend=false && terraform plan -input=false` per example. Apply tests
never from forks (`if: github.event.pull_request.head.repo.full_name ==
github.repository`), under an `environment:` with sandbox secrets, or scheduled. Terratest
only when native asserts cannot express it (HTTP probes, retries).
