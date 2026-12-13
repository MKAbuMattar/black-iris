# AppProjects, ArgoCD RBAC, and secrets

Load when laying out projects for a multi-team or multi-tenant cluster, or wiring secrets into
the chart. The starting AppProject is
`assets/gitops-cd-developer/templates/argocd/appproject.yaml.template`.

## Project shape

| Shape | Use when |
|---|---|
| Per-team | < 10 teams, single tenant |
| Per-tenant | SaaS multi-tenancy; pair with per-tenant resource quotas |
| Per-env | Small org, one app, many envs |

Production setups mostly use per-team or per-tenant. Per-env alone separates envs but not
teams within an env, and the team is usually the blast-radius boundary.

## Fields that carry the boundary

- `sourceRepos`: list each repo. OCI sources must match exactly; `oci://registry.example.com/*`
  works only in newer ArgoCD.
- `destinations`: each cluster API URL and namespace; `backend-*` covers instance namespaces.
  Cluster credentials come from Secrets in the `argocd` namespace.
- `clusterResourceWhitelist`: workload teams get `[]`. CRDs, StorageClasses, IngressClasses,
  PriorityClasses, and webhook configurations belong to the platform team's project, because a
  workload team's webhook could intercept other teams' API calls.
- `namespaceResourceBlacklist`: e.g. `ResourceQuota`, which only the platform team sets.

## Roles and sync windows

```yaml
spec:
  roles:
    - name: ci-bot
      policies:
        - p, proj:backend-team:ci-bot, applications, sync, backend-team/*, allow
        - p, proj:backend-team:ci-bot, applications, get,  backend-team/*, allow
  syncWindows:
    - kind: deny
      schedule: "0 0 * * *"
      duration: 1h
      applications: ["*"]
      manualSync: true       # humans may still sync; false blocks them too
```

Issue a token for `ci-bot` only if CI must trigger a sync; ArgoCD's poll loop is the simpler
default.

Cluster-wide RBAC lives in `argocd-rbac-cm` `policy.csv` (`p, role:dev-readonly, applications,
sync, env-dev/*, allow`; `g, acme:developers, role:dev-readonly`). ArgoCD allows an action if
either a project role or a cluster role allows it, so scope workload teams in projects and keep
cluster roles for org-wide reads and the platform team.

## Secrets: pick one tool org-wide

Mixing tools across projects means every rotation and incident follows a different path.

| Tool | Strength | Cost |
|---|---|---|
| Bitnami Sealed Secrets (`kubeseal`) | Ciphertext decrypts only on its cluster; simple | Per-cluster keys; rotating the key invalidates every SealedSecret |
| SOPS (`sops --encrypt --age <pubkey>`) | Portable; age, AWS/GCP KMS, PGP backends | Needs a plugin in ArgoCD (`kustomize-sops` or `argocd-vault-plugin`) |
| External Secrets Operator | External store is the source of truth; rotation is automatic | ESO plus a SecretStore to run |
| Vault Secrets Operator | Dynamic secrets with leases (`VaultStaticSecret`, `VaultDynamicSecret`) | Vault only |

ESO's CR is `external-secrets.io/v1beta1` `ExternalSecret`, with `secretStoreRef`, `target`,
and `data[].remoteRef`.

Whichever tool creates the Secret, the chart only references it:

```yaml
# values.yaml
secrets:
  fromSecretRef:
    - name: db-pass
      keys: [password]
```

```yaml
# templates/deployment.yaml
env:
  {{- range .Values.secrets.fromSecretRef }}
  {{- $secretName := .name }}
  {{- range .keys }}
  - name: {{ . | upper }}
    valueFrom:
      secretKeyRef:
        name: {{ $secretName }}
        key: {{ . }}
  {{- end }}
  {{- end }}
```
