# ArgoCD sync policies

Load when wiring sync options beyond the template set or debugging "why did ArgoCD do
that". The hard rules on prune, `allowEmpty`, self-heal, server-side apply, and retries are
in the entry's Gotchas.

The templates carry `prune`, `selfHeal`, `CreateNamespace=true`,
`PrunePropagationPolicy=foreground`, `PruneLast=true` (prune after creates, so a Service is
not deleted while pods still serve), `ServerSideApply=true`, and
`retry: {limit: 5, backoff: {duration: 5s, factor: 2, maxDuration: 3m}}`. Raise the limit to
10 for a chart that waits on an init job. Options to add only for a reason:

- `ApplyOutOfSyncOnly=true`: Applications with hundreds of resources that sync slowly.
- `RespectIgnoreDifferences=true`: pairs with `ignoreDifferences`, for fields another
  controller writes (`/spec/replicas` under an HPA, a Service's `/spec/clusterIP`). Use
  `jqPathExpressions` for shape transforms such as `.spec.dnsNames | sort`.
- `SkipDryRunOnMissingResource=true`: a CRD and its CRs land in the same sync.
- `FailOnSharedResource=true`: fail when two Applications claim one resource.
- `Replace=true`: rare; it drops fields other controllers own.
- `Validate=false`: only for a specific CRD-ordering problem.

Custom health for a CRD ArgoCD does not know (Argo Rollouts, Knative) is a Lua block on the
AppProject, so every Application deploying it shares the logic.
