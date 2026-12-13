# Worked example: `modules/storage/bucket/`

Prefix `storage_bucket`. Shows plain arguments, a list block with a nested optional block,
a single optional object block, and the matching wrapper edits.

## main.tf

```hcl
resource "<provider>_storage_bucket" "this" {
  count = var.storage_bucket_create ? 1 : 0

  name   = var.storage_bucket_name
  region = var.storage_bucket_region
  tags   = merge(var.storage_bucket_tags, { Name = var.storage_bucket_name })

  dynamic "lifecycle_rule" {
    iterator = rule_cfg
    for_each = can(length(var.storage_bucket_lifecycle_rule)) ? var.storage_bucket_lifecycle_rule : []

    content {
      name    = rule_cfg.value.name
      enabled = lookup(rule_cfg.value, "enabled", true)

      dynamic "expiration" {
        iterator = exp_cfg
        for_each = can(rule_cfg.value.expiration) ? [rule_cfg.value.expiration] : []
        content {
          days = lookup(exp_cfg.value, "days", null)
        }
      }
    }
  }

  dynamic "logging" {
    iterator = log_cfg
    for_each = var.storage_bucket_logging != null ? [var.storage_bucket_logging] : []
    content {
      target_bucket = log_cfg.value.target_bucket
      target_prefix = lookup(log_cfg.value, "target_prefix", null)
    }
  }
}
```

Sibling blocks of the same shape (ingress and egress rules) each get their own variable,
not a shared one; the iterator name can repeat because each `dynamic` has its own scope.

## variables.tf (excerpt)

```hcl
variable "storage_bucket_region" {
  description = <<-EOT
    (Optional, String, ForceNew) The region of the bucket. If omitted, the provider-level
    region is used.
  EOT
  type        = string
  default     = null
}

variable "storage_bucket_lifecycle_rule" {
  description = <<-EOT
    The lifecycle rules. Each rule supports:
    - name - (Required, String) The rule name.
    - enabled - (Optional, Bool) Whether the rule is enabled. Default: true.
    - expiration - (Optional, Object) Expiration policy.
      - days - (Optional, Number) Days until objects expire.
  EOT
  type = list(object({
    name       = string
    enabled    = optional(bool)
    expiration = optional(object({ days = optional(number) }))
  }))
  default = []
}

variable "storage_bucket_logging" {
  description = <<-EOT
    The logging configuration: target_bucket (Required, String), target_prefix
    (Optional, String).
  EOT
  type = object({
    target_bucket = string
    target_prefix = optional(string)
  })
  default = null
}
```

## outputs.tf (one of each)

```hcl
output "storage_bucket_id" {
  description = <<-EOT
    The bucket ID.

    Type: String
  EOT
  value       = try(element(concat(<provider>_storage_bucket.this.*.id, [""]), 0), "")
}
```

## wrappers/

Every root variable appears in both typed objects with its root type wrapped in one outer
`optional(...)`, and gets one `try()` line in `main.tf`. Lists fall back to `[]`, nullable
objects to `null`.

```hcl
# wrappers/variables.tf (items repeats the same fields inside map(object({...})))
variable "defaults" {
  description = "Map of default values which will be used for each item."
  type = object({
    storage_bucket_create = optional(bool)
    storage_bucket_name   = optional(string)
    storage_bucket_lifecycle_rule = optional(list(object({
      name       = string
      enabled    = optional(bool)
      expiration = optional(object({ days = optional(number) }))
    })))
    storage_bucket_logging = optional(object({
      target_bucket = string
      target_prefix = optional(string)
    }))
  })
  default = {}
}

# wrappers/main.tf
module "wrapper" {
  source   = "../"
  for_each = var.items

  storage_bucket_create         = try(each.value.storage_bucket_create, var.defaults.storage_bucket_create, true)
  storage_bucket_name           = try(each.value.storage_bucket_name, var.defaults.storage_bucket_name, "")
  storage_bucket_lifecycle_rule = try(each.value.storage_bucket_lifecycle_rule, var.defaults.storage_bucket_lifecycle_rule, [])
  storage_bucket_logging        = try(each.value.storage_bucket_logging, var.defaults.storage_bucket_logging, null)
}
```
