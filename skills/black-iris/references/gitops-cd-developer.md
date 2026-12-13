# GitOps CD Developer

## When

GitOps continuous delivery: an App-of-Apps tree (ArgoCD, or Flux 2 with `Kustomization` +
`HelmRelease`), a shareable Helm chart, per-environment values, a rollout strategy, sync
waves and self-heal, a chart pushed to an OCI registry. Not for the CI side (images,
Jenkinsfiles, GitHub Actions, SemVer tags, image scanning): that is
`references/gitops-pipeline-developer.md`.

Targets ArgoCD 2.10+, Helm 3.14+, Kubernetes 1.27+; optional Argo Rollouts and Gateway API.
CI writes tag and digest into a `values-<env>.yaml`; a root Application renders child
Applications; each child renders the shared chart with that env's values. No `kubectl apply`
from a pipeline. Extend an existing ArgoCD or Flux setup rather than adding a parallel one.

The user's GitOps repo holds an app-of-apps folder (`projects.yaml`, `root-application.yaml`,
one chart per env whose `values.yaml` lists the apps), the shared chart (published to OCI),
and a consumer chart (pinned dependency plus `values-<env>.yaml`).

## The work

Templates: `assets/gitops-cd-developer/templates/argocd/` (`appproject`, `root-application`,
`child-application`, `values-env`, each `.yaml.template`) and `templates/chart/` (rename
`chart-template`). Worked example: `assets/gitops-cd-developer/examples/sample-app/`. Notes:

- `references/gitops-cd-developer/projects-rbac.md`: AppProjects, RBAC, secrets tools.
- `references/gitops-cd-developer/app-of-apps.md`: depth, ApplicationSet, bootstrap.
- `references/gitops-cd-developer/deployment-strategies.md`: strategy, Argo Rollouts.
- `references/gitops-cd-developer/multi-environment.md`: env files, `instances:`, schema.

Chart: one runtime-agnostic application chart (not `type: library`, not one per runtime).
Setting `image.repository` and `image.tag` alone yields a healthy Deployment; HPA, Ingress,
HTTPRoute, ConfigMap, Secrets sit behind `enabled: false`; empty `image.tag` falls back to
`appVersion`. `chart.selectorLabels` omits version and managed-by (selectors are immutable).
Keep liveness sparse; a `startupProbe` with `failureThreshold: 30`, `periodSeconds: 10` covers
a slow JVM. Renaming a value is a MAJOR bump unless the old name stays an alias one version.
The consumer nests overrides under the dependency name (`chart-template: image: ...`); a
top-level `image:` never reaches the subchart.

Sync: templates carry `prune`, `selfHeal`, `CreateNamespace=true`, `PruneLast=true`,
`PrunePropagationPolicy=foreground`, `ServerSideApply=true`, and retry limit 5 with backoff
5s x2 to 3m. Add only for a reason: `RespectIgnoreDifferences=true` with `ignoreDifferences`
(`jqPathExpressions` for transforms), `SkipDryRunOnMissingResource=true` when a CRD and its
CRs share a sync, `FailOnSharedResource=true`, `ApplyOutOfSyncOnly=true` for huge apps.
Custom health for an unknown CRD is a Lua block on the AppProject.

Rollout default: RollingUpdate `maxSurge: 1, maxUnavailable: 0`; Recreate for a
single-instance writer; Argo Rollouts only when traffic shaping is needed.

Publish with `bash gitops-cd-developer/package-and-push.sh` (lint, package, push to OCI,
optional cosign).

Done when `helm lint` and `helm template ... -f values.yaml -f values-<env>.yaml` render
cleanly for every env, and `argocd app diff` (or `argocd app sync --dry-run --prune` when
removing anything) shows only the intended changes. If a render or diff still fails after
three rounds of fixes, stop and show the user the error.

## Gotchas

- Child Applications are never `kubectl apply`d by hand; only AppProjects and the root, once.
- `prune: true` deletes what leaves git, and a first sync against an empty repo deletes
  existing state. Preview with `--dry-run --prune`; mark irreplaceable resources
  `argocd.argoproj.io/sync-options: Prune=false`.
- `allowEmpty: false` on the root, true on children, so a root rendering zero children fails.
- Server-side apply, not `Replace=true`: with an HPA, the chart's `replicas` fights it. Use
  `ignoreDifferences` on `/spec/replicas`. The first SSA sync on an existing cluster conflicts
  on client-side annotations; resolve once with `--force-conflicts`.
- Keep `selfHeal: true` on shared envs; turn it off only per app for an incident patch.
- Production pins by digest: the chart renders `repo@digest` when `image.digest` is set.
- Pin chart dependencies exactly, not `^0.4`.
- Env files do not layer: prod is `values.yaml` + `values-prod.yaml`. Helm replaces arrays.
- Sync waves order within one Application only; cross-app order comes from tree levels.
- No plaintext secrets in the repo, and an encryption key in the same repo counts as plaintext.
- Workload teams never get the `default` project, `sourceRepos: ["*"]`, or a `*`
  cluster-resource whitelist.
- Cap retries: `limit: -1` on a persistent failure clogs the controller queue.
- A missing values key renders empty, not an error: render every env and ship
  `values.schema.json`.
