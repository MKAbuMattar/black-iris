# Image security levels

Load when configuring the signing and encryption stages. `SECURITY_LEVEL` picks one of four
levels; `auto` (the default) derives it from the branch per the entry file's table, with
`sign-only` for any branch not listed. Never ship `none` as the site-wide default: unsigned
images reach production.

| Level | After Build Image | Cluster needs |
|---|---|---|
| `none` | push plain | nothing |
| `sign-only` | push plain, `cosign sign` with a Vault/KMS key | Kyverno (or similar) `verifyImages` |
| `encrypt-only` | JWE-encrypt layers, push ciphertext | node-level ocicrypt + a `SecretProviderClass` with the private key |
| `sign-and-encrypt` | encrypt, push, then sign | both |

The pipeline produces; the cluster's admission policy enforces. `encrypt-only` proves nothing
about origin: an attacker with registry access can't read the image but can swap in their own
encrypted one, so pair encryption with signing.

The mapping lives in `vars/computeSecurityLevel.groovy` and the matching `script {}` block in
`Jenkinsfile.template`. Override per build from the parameterized build dialog (for example
`SECURITY_LEVEL=none` to skip Vault while debugging the pipeline), not as a pinned job
parameter, which persists across re-runs and overrides the branch default.

## Stages

1. **Encrypt** (if `IMG_DO_ENCRYPT`): `skopeo copy --encryption-key jwe:pub.pem` to
   `encrypted-oci/`, then wipe `oci-out/`.
2. **Push**: `skopeo copy` from `oci:encrypted-oci` or `oci:oci-out`. Plain images use
   `--format v2s2`, since some registries reject OCI indexes with attestations. Encrypted
   images push as OCI with no `--format`: v2s2 defines no media type for
   `vnd.oci.image.layer.v1.tar+gzip+encrypted`. `vars/pushImage.groovy` handles this given
   `encrypted: true`.
3. **Sign** (if `IMG_DO_SIGN`): `cosign sign --yes --key hashivault://... <image>@<digest>`,
   then `cosign attest` the SBOM.

## Vault

| Capability | Path | Used by |
|---|---|---|
| Transit key | `transit/keys/<name>` (e.g. `cosign-key`) | Sign step |
| KV `public` | `secret/data/enc-keys/<env>` | Encrypt step |
| KV `private` | `secret/data/enc-keys/<env>` | Cluster decrypt only |

The pipeline's service account trades its projected JWT for a short-lived token via
`auth/kubernetes/login`; its role reads transit and the KV public key only. The private key
never crosses the pod boundary: the cluster's CSI Vault provider mounts it on the node at pull
time.

## Optional per-commit override

To force a stronger level for one release, read a commit footer in Compute Version:

```bash
if git log -1 --pretty=%B | grep -qE '^Security-Level: '; then
    LEVEL=$(git log -1 --pretty=%B | grep -E '^Security-Level: ' | head -1 | awk '{print $2}')
    echo "Commit footer overrides security level -> $LEVEL"
    export SECURITY_LEVEL="$LEVEL"
fi
```

Opt-in only; the branch default is enough for most teams.
