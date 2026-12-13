# Multi-environment values

`values.yaml` holds what is the same everywhere; `values-<env>.yaml` only what differs (image
fields written by CI, replicas, resources, HPA bounds, hosts, flags). An env file over ~100
lines is duplicating defaults. The Application lists both under `spec.source.helm.valueFiles`.

N instances in one env (per customer or sandbox): an `instances:` map in the env file and a
`{{- range $name, $cfg := .Values.instances }}` loop that names each
`{{ $.Release.Name }}-{{ $name }}` in `$cfg.namespace`. Use `$` for root context inside it.

Second region: add `values-<env>-<region>.yaml` after `values-<env>.yaml`, only when it opens.

CI writes image fields with `yq -i '.image.tag = "1.5.0" | .image.digest = "sha256:..."'
values-prod.yaml` and commits with `[skip ci]`.

Ship `values.schema.json` so a misnamed key fails render; constrain `image.digest` with
`"pattern": "^sha256:[a-f0-9]{64}$|^$"`.

Avoid per-env charts (a forked schema) and branch-per-env (hotfixes merge across branches).
