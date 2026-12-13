# Module anatomy

What goes in each file once the scaffolder has written the skeletons from
`assets/terraform-module-developer/templates/terraform/`. The entry file holds the rules
and their reasons; this file holds the shapes.

## Naming

| Element             | Pattern                        | Example                       |
| ------------------- | ------------------------------ | ----------------------------- |
| Module path         | `modules/<service>/<resource>` | `modules/iam/role-policy`     |
| Variable prefix     | `<service>_<resource>_*`       | `iam_role_policy_*`           |
| Iterator name       | `<block>_cfg`                  | `rule_cfg`, `exp_cfg`         |
| Output names        | `<prefix>_<attribute>`         | `vpc_subnet_id`               |

## variables.tf

Order: `<prefix>_create` (bool, default `true`), `<prefix>_region` (default `null`),
`<prefix>_name`, other required (alphabetical), optional (alphabetical), `<prefix>_tags`
(`map(string)`, default `{}`), `<prefix>_timeouts`, dynamic-block variables (alphabetical).

Descriptions are heredocs because terraform-docs, IDE tooltips, and plan errors show them
verbatim. First line states type and constraints in the registry's own words:

```hcl
variable "<prefix>_<argument>" {
  description = <<-EOT
    (Required|Optional, <Type>[, ForceNew]) Specifies the <argument>.

    <full sentence from the provider registry>
  EOT
  type    = <type>
  default = <default>
}
```

- A block variable's description lists every field with Required/Optional.
- Leave out `optional()` on an optional object field and Terraform rejects any input that
  omits it.
- Use `null` or no default for a required string the provider rejects as `""`.
- Add a `validation` block for strict valid-value lists; it fires at plan, before any API
  call. `expect_failures` in a test covers it (`module-testing.md`).
- Timeouts: one object of `optional(string)` `create`/`update`/`delete`, default `{}`; the
  inline default lives in `main.tf`: `create = try(var.<prefix>_timeouts.create, "10m")`
  (`update` 10m, `delete` 3m).

## main.tf

Nested blocks the consumer may set zero-to-many times:

```hcl
dynamic "lifecycle_rule" {
  iterator = rule_cfg
  for_each = can(length(var.<prefix>_lifecycle_rule)) ? var.<prefix>_lifecycle_rule : []

  content {
    name    = rule_cfg.value.name                      # required: direct reference
    enabled = lookup(rule_cfg.value, "enabled", null)  # optional: lookup, null default

    dynamic "expiration" {                             # optional single nested object
      iterator = exp_cfg
      for_each = can(rule_cfg.value.expiration) ? [rule_cfg.value.expiration] : []
      content {
        days = lookup(exp_cfg.value, "days", null)
      }
    }
  }
}
```

- `null` lets the provider's default apply; use a non-null default only when the module
  has its own opinion.
- A single optional object is wrapped as `[var.x]`; a nested list uses
  `can(length(...)) ? ... : []`.
- Sibling blocks (ingress and egress) may reuse one iterator name; each `dynamic` has its
  own scope.
- A fixed-shape block the consumer always sets is written inline, not as `dynamic`.

## outputs.tf

Every output: heredoc description ending `Type: <Type>`, value
`try(element(concat(<res>.this.*.<attr>, [<default>]), 0), <fallback>)`.

| Attribute type | Default | Fallback |
| -------------- | ------- | -------- |
| String         | `[""]`  | `""`     |
| List           | `[[]]`  | `[]`     |
| Map            | `[{}]`  | `{}`     |
| Object         | `[null]`| `null`   |
| Number         | `[0]`   | `0`      |
| Bool           | `[false]`| `false` |

Output at least `<prefix>_id`, `_name`, `_region`; add the provider's canonical identifier
(`_arn`, `_self_link`, `_urn`), status, timestamps, tags, and anything consumers wire to
other resources (endpoints, subnet or security-group IDs). Shape transformations
(a constructed URL) go in the output, not `main.tf`. Prefer this chain over `one()`: it
also handles null attributes and attributes missing on older providers.

## wrappers/

```hcl
module "wrapper" {
  source   = "../"
  for_each = var.items

  <prefix>_create   = try(each.value.<prefix>_create, var.defaults.<prefix>_create, true)
  <prefix>_region   = try(each.value.<prefix>_region, var.defaults.<prefix>_region, null)
  <prefix>_timeouts = try(each.value.<prefix>_timeouts, var.defaults.<prefix>_timeouts, {})
  <prefix>_<block>  = try(each.value.<prefix>_<block>, var.defaults.<prefix>_<block>, [])
}
```

- Lookup order: item, then `defaults`, then a fallback of the variable's type (`""`, `null`,
  `{}`, `[]`, `true`/`false`, `0`; a nullable object falls back to `null`).
- `variables.tf` declares exactly `defaults = object({...})` and
  `items = map(object({...}))`, the same field set in both, every field `optional(<type>)`,
  both `default = {}`. `items` is a map because map keys are stable `each.key`s; a list's
  are not.
- Mirror a complex root type verbatim and wrap it in one outer `optional(...)`; inner
  `optional()` markers stay where they were. When a root nested object changes, the mirror
  changes with it.
- `outputs.tf` is `output "wrapper" { value = module.wrapper }`, singular; consumers read
  `module.x.wrapper["key"].<prefix>_id`. `versions.tf` is identical to root.

## When the module is simple

Keep all 8 `.tf` files and the wrappers anyway; an `outputs.tf` with only the standard
outputs is fine.
