# AppProjects, RBAC, secrets

Start from `assets/gitops-cd-developer/templates/argocd/appproject.yaml.template`. Use one
project per team or per tenant (per-env alone does not separate teams).

- `sourceRepos`: list each repo; an OCI wildcard works only in newer ArgoCD.
- `destinations`: cluster URL plus namespace (`backend-*` covers instance namespaces).
- `clusterResourceWhitelist: []` for workload teams. CRDs, StorageClasses, and webhook
  configurations belong to the platform project: a team's webhook could intercept others.
- `namespaceResourceBlacklist`: e.g. `ResourceQuota`.
- `roles`: e.g. `p, proj:backend-team:ci-bot, applications, sync, backend-team/*, allow`; issue
  a token only if CI must trigger a sync.
- `syncWindows`: `kind: deny` with `manualSync: true` still lets humans sync.

Cluster-wide RBAC is `argocd-rbac-cm` `policy.csv`. A project role or a cluster role can allow
an action, so scope teams in projects and keep cluster roles for org-wide reads.

Pick one secrets tool org-wide: Sealed Secrets (per-cluster key; rotating it invalidates every
SealedSecret), SOPS (needs `kustomize-sops` or `argocd-vault-plugin`), External Secrets
Operator (`external-secrets.io/v1beta1` `ExternalSecret`), or Vault Secrets Operator. The chart
only references the Secret: `secrets.fromSecretRef: [{name: db-pass, keys: [password]}]`,
rendered as `env` entries with `valueFrom.secretKeyRef`.
