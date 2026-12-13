# Deployment strategies

- RollingUpdate (`maxSurge: 1`, `maxUnavailable: 0`): stateless and API-compatible. StatefulSets
  support only `partition`.
- Recreate: single-replica writer or versions that cannot coexist, downtime acceptable.
- Blue-green (Argo Rollouts): flip atomically after private testing; needs 2x compute.
- Canary (Argo Rollouts): high traffic and a health metric that answers in under a minute.

Ship RollingUpdate first with `rollout.enabled: false` in the schema. Prefer Argo Rollouts over
native blue-green (manual flip, no auto rollback).

## Argo Rollouts

Install from `https://github.com/argoproj/argo-rollouts/releases/download/<tag>/install.yaml`
into namespace `argo-rollouts`, pinning a tag, not `latest`. The plugin gives
`kubectl argo rollouts get|promote|undo <name>`. A `Rollout` is a superset of a Deployment,
so the chart switches `apiVersion: argoproj.io/v1alpha1` / `kind: Rollout` on
`.Values.rollout.enabled`.

Blue-green: `activeService`, `previewService`, `autoPromotionEnabled: false`,
`scaleDownDelaySeconds: 600` (default 30s is too short to roll back), `prePromotionAnalysis`.

Canary: `canaryService`, `stableService`, `trafficRouting` (e.g. `nginx.stableIngress`), and
steps such as `setWeight: 5`, `pause: {duration: 5m}`, an `analysis` with a
`templateName`, then 25, 50, 100. A failed analysis returns traffic to stable;
Inconclusive pauses for a human.

Starting abort thresholds: canary 5xx > 0.5% over 5 min, p99 > 1.5x stable, any pod restarting
more than twice in 10 min, or a business metric drop (conversion > 5%, payment failures > 1%).
