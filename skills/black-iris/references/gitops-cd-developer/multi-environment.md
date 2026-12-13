# Multi-environment values layout

Load when designing the per-env override scheme or debugging "why did prod render with the
wrong value".

## What goes where

`values.yaml` holds what is the same everywhere: the image field schema, probe paths and
ports, service shape, strategy. `values-<env>.yaml` holds only what differs: image repo, tag,
and digest (CI writes these), replicas, resources, HPA bounds, hostnames, feature flags, log
level. An env file runs ~20 lines; past 100, it is duplicating defaults.

The Application lists both:

```yaml
spec:
  source:
    helm:
      valueFiles:
        - values.yaml
        - values-prod.yaml
```

## Multi-instance

When one chart deploys N instances within an env (per customer, branch, or sandbox), use an
`instances:` map and range over it, so adding an instance is one entry:

```yaml
# values-dev.yaml
instances:
  alice:
    namespace: tenant-alice
    domain: alice.dev.example.com
    image: { tag: 1.5.0 }
```

```yaml
{{- range $name, $cfg := .Values.instances }}
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ $.Release.Name }}-{{ $name }}
  namespace: {{ $cfg.namespace }}
  labels:
    {{- include "chart.labels" $ | nindent 4 }}
    instance: {{ $name }}
{{- end }}
```

## Multi-region

Add a third file only when the second region opens: `values-<env>-<region>.yaml`, listed
after `values-<env>.yaml` in `valueFiles`.

## CI writes the image fields

```bash
yq -i '
  .image.repository = "registry.example.com/team/my-app" |
  .image.tag        = "1.5.0" |
  .image.digest     = "sha256:abc123..."
' values-prod.yaml
git commit -m "deploy: my-app 1.5.0@sha256:abc123 [skip ci]"
git push
```

## Schema

A `values.schema.json` in the chart makes `helm template` and ArgoCD reject a misnamed key
such as `replicaCounts: 3`:

```json
{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "type": "object",
  "properties": {
    "image": {
      "type": "object",
      "required": ["repository"],
      "properties": {
        "repository": { "type": "string" },
        "tag":        { "type": "string" },
        "digest":     { "type": "string", "pattern": "^sha256:[a-f0-9]{64}$|^$" }
      }
    },
    "replicaCount": { "type": "integer", "minimum": 1, "maximum": 100 }
  }
}
```

## Avoid

- **Per-env charts** (`consumer-chart-dev/`, `consumer-chart-prod/`): a forked schema. One
  chart, env values.
- **Branch-per-env**: hotfixes then merge across branches. Use values files and
  `targetRevision`.
