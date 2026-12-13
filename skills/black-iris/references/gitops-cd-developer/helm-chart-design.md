# Designing the shareable Helm chart

Load when designing the template chart's value schema, its helpers, or a schema version bump.
The starter is `assets/gitops-cd-developer/templates/chart/`.

## Shape

- **An application chart, not a library chart.** Teams want the chart to render the
  resources; `type: library` shares only helpers. When every team writes the same
  `deployment.yaml`, lift it into one shared application chart.
- **One runtime-agnostic chart**, not `chart-nodejs/` and `chart-php/`. Runtimes differ only
  in values:

| | Node.js | PHP | Java | Static (Nginx) |
|---|---|---|---|---|
| Health path | `/health` | `/health` | `/actuator/health` | `/` |
| Min memory | 256Mi | 128Mi | 512Mi | 64Mi |
| Startup | 5-10s | 10-30s | 30-60s | < 1s |
| Probe `initialDelaySeconds` | 5 | 10 | 60 | 0 |

- **Safe defaults, optional parts off.** Setting `image.repository` and `image.tag` alone
  yields a healthy Deployment; HPA, Ingress, HTTPRoute, ConfigMap, and Secrets sit behind
  `enabled: false`, and the consumer turns on Ingress or Gateway API HTTPRoute to match the
  cluster. An empty `image.tag` falls back to `appVersion`.
- **Deployment and StatefulSet** behind mutually exclusive `deployment.enabled` and
  `statefulset.enabled`.
- **Helpers compute names, labels, and image refs only**, never which subchart to enable.
  `tpl` on values makes consumers learn Go templating; use it rarely.

## Helpers

`_helpers.tpl` ships `chart.name`, `chart.fullname`, `chart.labels`
(`app.kubernetes.io/{name,instance,managed-by,version}`, `helm.sh/chart`),
`chart.selectorLabels`, `chart.serviceAccountName`, and `chart.image`.
`chart.selectorLabels` omits version and managed-by: they change on upgrade, and a selector is
immutable. The image ref:

```yaml
image: "{{ .Values.image.repository }}{{ if .Values.image.digest }}@{{ .Values.image.digest }}{{ else }}:{{ .Values.image.tag | default .Chart.AppVersion }}{{ end }}"
```

## Probes

Readiness is what keeps users off a bad rollout; tune it aggressively. Liveness restarts the
pod, so keep it sparse: a flapping liveness probe is a self-inflicted outage. A `startupProbe`
with `failureThreshold: 30` and `periodSeconds: 10` gives a slow JVM 5 minutes before the
others start, so Kubernetes does not kill it mid-boot.

## Versions

`version` bumps on any chart change; `appVersion` when the default image changes. Both SemVer:
an incompatible value-schema change is MAJOR, a new optional field MINOR, a fix PATCH. Renaming
a value field either keeps the old name as an alias for one version or is a MAJOR bump.

## Consumer chart

The consumer pins the dependency exactly and nests its overrides under the dependency's name;
a top-level `image:` in the consumer's values never reaches the subchart.

```yaml
# Chart.yaml
dependencies:
  - name: chart-template
    version: 0.4.2
    repository: "oci://registry.example.com/charts"
```

```yaml
# values-prod.yaml
chart-template:
  image:
    repository: registry.example.com/team/my-service
    tag: 1.5.0
    digest: sha256:...
```

The chart README answers, in order: what it deploys, the minimum values, per-runtime examples,
common overrides, and upgrade notes with breaking changes.
