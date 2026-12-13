# Deployment strategies

Load when choosing a strategy beyond the RollingUpdate default, or adding Argo Rollouts to a
chart.

## Pick one

| Strategy | Use when | Avoid when |
|---|---|---|
| RollingUpdate (`maxSurge: 1`, `maxUnavailable: 0`) | Stateless, several replicas, new version API-compatible with old | Data migration that breaks the old version |
| Recreate | Single-replica writer, or old and new cannot coexist, and downtime is acceptable | User-facing prod; with replicas it gains nothing |
| Blue-green (Argo Rollouts) | Test the new version privately, then flip atomically; 1% of bad requests is too many (payments); 2x compute is affordable | Compute cannot double |
| Canary (Argo Rollouts) | High traffic, so 1% is signal; metrics answer "is the canary healthy" in under a minute | Low traffic, no weight-capable ingress or mesh, or the signal is not observable |

StatefulSets support only `partition` in `rollingUpdate`, not `maxSurge` or `maxUnavailable`.
Raise `maxSurge` to 25% once the cluster has headroom. Ship RollingUpdate first with
`rollout.enabled: false` in the schema; add canary when its absence has hurt.

## Native blue-green

Two Deployments selected by `color`, and the Service's `selector.color` flipped from `blue`
to `green`. Simple, but the flip is manual, there is no automatic rollback, and open
connections go stale during the flip. Prefer Argo Rollouts.

## Argo Rollouts

Install, pinning the release tag instead of `latest` in production:

```bash
kubectl create namespace argo-rollouts
kubectl apply -n argo-rollouts -f \
  https://github.com/argoproj/argo-rollouts/releases/latest/download/install.yaml
```

The `kubectl-argo-rollouts` plugin gives `kubectl argo rollouts get|promote|undo <name>`.

A `Rollout` spec is a superset of a Deployment's, so the chart switches with a `kind:` toggle:

```yaml
{{- if .Values.rollout.enabled }}
apiVersion: argoproj.io/v1alpha1
kind: Rollout
{{- else }}
apiVersion: apps/v1
kind: Deployment
{{- end }}
```

Blue-green fields: `activeService`, `previewService`, `autoPromotionEnabled: false` (require
an explicit promote), `scaleDownDelaySeconds: 600` (the default is 30s, too short to roll
back), `prePromotionAnalysis` against the preview service.

Canary:

```yaml
strategy:
  canary:
    canaryService: my-app-canary
    stableService: my-app-stable
    trafficRouting:
      nginx:
        stableIngress: my-app-stable
    steps:
      - setWeight: 5
      - pause: { duration: 5m }
      - analysis:
          templates:
            - templateName: success-rate
          args:
            - name: service-name
              value: my-app-canary
      - setWeight: 25
      - pause: { duration: 10m }
      - setWeight: 50
      - pause: { duration: 10m }
      - setWeight: 100
```

A failed analysis aborts: traffic returns to stable and the canary ReplicaSet is removed.
An `AnalysisTemplate` returns Pass, Fail, or Inconclusive; Inconclusive pauses for a human.

## Abort criteria

Set per Application. Starting thresholds:

| Signal | Abort when |
|---|---|
| HTTP 5xx | > 0.5% over 5 min on canary while stable stays under 0.5% |
| p99 latency | > 1.5x stable's p99 |
| Crash loops | any pod restarts > 2 times in 10 min |
| Business | conversion drop > 5%, payment failures > 1% |

## Rollback cost

RollingUpdate and Recreate keep old ReplicaSets at zero replicas up to
`revisionHistoryLimit`. Blue-green runs 2x pods for `scaleDownDelaySeconds`. Canary keeps old
and canary ReplicaSets until the next deploy or cleanup.
