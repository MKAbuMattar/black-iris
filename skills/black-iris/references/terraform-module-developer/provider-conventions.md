# Provider conventions

Mirror each provider's field names; the variable prefix already disambiguates, and
consumers expect the provider-native shape (`ami` on AWS, `source_image` on GCP).

| Provider     | Source                      | Tagging                          | Region var | Scope ID                 |
| ------------ | --------------------------- | -------------------------------- | ---------- | ------------------------ |
| AWS          | `hashicorp/aws`             | `tags`                           | `region`   | n/a (account from auth)  |
| Azure (RM)   | `hashicorp/azurerm`         | `tags`                           | `location` | `subscription_id`        |
| GCP          | `hashicorp/google`          | `labels`                         | `region`   | `project`                |
| HuaweiCloud  | `huaweicloud/huaweicloud`   | `tags`                           | `region`   | `enterprise_project_id`  |
| OCI          | `oracle/oci`                | `freeform_tags` + `defined_tags` | `region`   | `compartment_id`         |
| DigitalOcean | `digitalocean/digitalocean` | `tags` (list)                    | `region`   | n/a                      |
| Cloudflare   | `cloudflare/cloudflare`     | n/a                              | n/a        | `account_id` / `zone_id` |
| Kubernetes   | `hashicorp/kubernetes`      | `metadata.labels`                | n/a        | `namespace`              |
| Helm         | `hashicorp/helm`            | n/a                              | n/a        | `namespace`              |

## Per provider

- **AWS**: output `<prefix>_arn` for every taggable resource. Some resources take
  `availability_zone`, not `region` (EBS volumes). Add a validation block for name limits
  (S3 buckets: 3-63 chars, lowercase and hyphens).
- **Azure**: the variable is `<prefix>_location`. `<prefix>_resource_group_name` is
  required. `subscription_id` / `tenant_id` come from provider config.
- **GCP**: tag with `labels`; GCP's `tags` field means network firewall tags. Some
  resources are zonal (`zone`) or multi-regional (`location`). Output `<prefix>_self_link`.
  A module-level `<prefix>_project` allows cross-project creation.
- **HuaweiCloud**: `enterprise_project_id` optional, default `null`. Some resources take
  tags as a list of `{key, value}` objects; check the registry.
- **OCI**: `defined_tags` is `map(any)` (tag namespaces). `<prefix>_compartment_id` is
  required. `<prefix>_id` is the OCID.
- **DigitalOcean**: tags are `list(string)`, so the merge becomes
  `tags = concat(var.<prefix>_tags, ["Name:${var.<prefix>_name}"])`.
- **Cloudflare**: global, no tags (some resources have `comment`). `<prefix>_zone_id` or
  `<prefix>_account_id` is required.
- **Kubernetes / Helm**: labels live in `metadata`:
  `labels = merge(var.<prefix>_labels, { app = var.<prefix>_name })`.

## Multi-provider modules

Prefer two single-provider modules. When one module must span providers (DNS on Route 53
and Cloudflare), gate each resource with `<prefix>_aws_enabled` /
`<prefix>_cloudflare_enabled` counts, and coalesce outputs:

```hcl
value = coalesce(
  try(aws_route53_record.this.*.id[0], null),
  try(cloudflare_record.this.*.id[0], null),
  "",
)
```

## Version pinning

The `>=` lower bound is the oldest version that has every field the module uses, ideally
at least 6 months old so consumer lock files have caught up, and not `0.x` unless the
provider has nothing else. Consumers pin exact versions in their `.terraform.lock.hcl`.
