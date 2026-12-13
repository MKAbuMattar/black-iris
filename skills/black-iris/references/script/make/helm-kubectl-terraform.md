# Helm, kubectl, Terraform recipes

Make targets that wrap these tools, for the rough edges: stuck releases, state backups,
S3-compatible backends, wedged pods. `run_with_log` and the confirmation gate are in
`references/script/make.md`.

## Terraform

Plan to a file, then apply that file. `apply -auto-approve` against the live config runs
whatever changed since review; the plan file is what was reviewed.

```makefile
PLAN_FILE   := tf-$(ENV).tfplan
BACKEND_HCL := backend/$(ENV)/backend.hcl

init: check-tools check-env
	$(eval CMD=init)
	$(call run_with_log,terraform init -reconfigure -backend-config=$(BACKEND_HCL))

plan: check-tools check-env
	$(eval CMD=plan)
	$(call run_with_log,terraform plan -out=$(PLAN_FILE) -var="env=$(ENV)" $(VAR_ARGS) $(TARGET_ARG))

apply: check-tools check-env backup-state
	$(eval CMD=apply)
	@[ -f "$(LAYER)/$(PLAN_FILE)" ] || { echo "Run 'make plan ENV=$(ENV)' first"; exit 1; }
	$(call run_with_log,terraform apply $(PLAN_FILE))
```

`apply` and `destroy` both depend on `backup-state`, so a bad change can be reverted:

```makefile
backup-state: check-env
	@mkdir -p $(LAYER)/state/$(ENV)
	@cd $(LAYER) && if terraform state pull > /dev/null 2>&1; then \
		terraform state pull > state/$(ENV)/terraform.tfstate.backup.$(TIMESTAMP); \
	else echo "State not initialized"; fi

rollback: check-env
	@LATEST=$$(ls -t $(LAYER)/state/$(ENV)/terraform.tfstate.backup.* 2>/dev/null | head -1); \
	[ -n "$$LATEST" ] || { echo "No backups"; exit 1; }; \
	read -p "Type 'rollback' to confirm: " c; [ "$$c" = "rollback" ] || exit 1; \
	cd $(LAYER) && terraform state push ../$$LATEST
```

`state-show`, `state-rm`, and `import` check `RESOURCE` (and `ID`) at the top of the
recipe; Terraform's own message for a missing address is confusing.

S3-compatible backends (MinIO, Ceph, R2, OBS, Wasabi) take AWS-style env vars plus a
custom endpoint. Read the keys from a secrets file and run the line with `@` or through
`run_with_log` so the export is not echoed:

```makefile
S3_CREDS_EXPORT := export AWS_ACCESS_KEY_ID=$$(yq '.s3.access_key' secrets.yaml) && \
	export AWS_SECRET_ACCESS_KEY=$$(yq '.s3.secret_key' secrets.yaml) && \
	export AWS_ENDPOINT_URL_S3="$(S3_ENDPOINT)" && \
	export AWS_RESPONSE_CHECKSUM_VALIDATION=when_required && \
	export AWS_REQUEST_CHECKSUM_CALCULATION=when_required
```

The two `*_CHECKSUM_*=when_required` vars work around backends that do not return the
checksum headers Terraform v1.11+ validates. Drop them for real AWS S3.

## Helm

```makefile
deploy-app: check-tools check-env
	@_s=$$(helm status $(RELEASE) -n $(NAMESPACE) -o json 2>/dev/null | yq '.info.status' || true); \
	if echo "$$_s" | grep -qE "^(pending-install|pending-upgrade|failed)$$"; then \
		helm uninstall $(RELEASE) -n $(NAMESPACE) || true; fi
	helm upgrade --install $(RELEASE) charts/$(CHART) --namespace $(NAMESPACE) \
	  -f $(GEN_VALUES_FILE) --rollback-on-failure --wait --timeout 10m --cleanup-on-fail
```

A release left `pending-upgrade` (a Ctrl-C'd `--wait`, a hung CSI mount) blocks every
later upgrade; uninstalling it first is safe because a fresh `--install` follows.
`--timeout` bounds `--wait`, which otherwise waits forever.

When an upgrade wedges on a stuck pod, `helm rollback` also times out because it cannot
drain. `helm-recover` (needs `RELEASE`, `NS`, `REV`) breaks the deadlock: scale the
release's Deployments and StatefulSets to 0, force-delete pods not `Running` or
`Completed` (`kubectl delete pod --force --grace-period=0 --ignore-not-found`), then
`helm rollback $(RELEASE) $(REV) -n $(NS) --no-hooks --timeout 3m`.

`helm-purge` for an unrecoverable release force-deletes stuck pods, runs `helm uninstall
--wait --timeout 5m --ignore-not-found`, and deletes the release's PVCs. That last step
destroys data for stateful workloads; it needs a backup first and a confirmation gate.

Push a chart to an OCI registry without the password on the command line:

```makefile
push: package
	@USER=$$(yq '.registry.username' $(CREDENTIALS)); PASS=$$(yq '.registry.password' $(CREDENTIALS)); \
	echo "$$PASS" | helm registry login -u "$$USER" --password-stdin $(REGISTRY); \
	helm push $(OUTPUT_DIR)/$(CHART_NAME)-$(VERSION).tgz oci://$(REGISTRY)/$(REGISTRY_PATH)
```

## kubectl

- `--force --grace-period=0` skips graceful termination; use it only on pods already
  wedged. `--ignore-not-found` keeps the recipe idempotent.
- Namespace: `kubectl get ns $(NS) >/dev/null 2>&1 || kubectl create ns $(NS)`.
- Secrets, created or updated alike: `kubectl create secret docker-registry ...
  --dry-run=client -o yaml | kubectl apply -f -` (same for `secret tls`).
- `xargs -r` in these pipelines is GNU-only; on macOS, BSD `xargs` already skips empty
  input.
