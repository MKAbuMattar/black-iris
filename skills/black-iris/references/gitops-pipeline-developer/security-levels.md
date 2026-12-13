# Image security levels

`SECURITY_LEVEL` picks a level; `auto` (default) derives it from the branch per the entry
table, `sign-only` for unlisted branches. Never ship `none` as the site-wide default.

| Level | After Build Image | Cluster needs |
|---|---|---|
| `none` | push plain | nothing |
| `sign-only` | push plain, `cosign sign` with a Vault/KMS key | Kyverno (or similar) `verifyImages` |
| `encrypt-only` | JWE-encrypt layers, push ciphertext | node-level ocicrypt + a `SecretProviderClass` with the private key |
| `sign-and-encrypt` | encrypt, push, then sign | both |

`encrypt-only` proves nothing about origin; pair it with signing. Mapping:
`vars/computeSecurityLevel.groovy` and `Jenkinsfile.template`. Override per build from the
build dialog, not a pinned job parameter (it persists and beats the branch default).

## Stages

1. **Encrypt** (`IMG_DO_ENCRYPT`): `skopeo copy --encryption-key jwe:pub.pem` to
   `encrypted-oci/`, then wipe `oci-out/`.
2. **Push**: plain images with `--format v2s2` (some registries reject OCI indexes with
   attestations); encrypted images as OCI with no `--format`, since v2s2 has no media type for
   encrypted layers. `vars/pushImage.groovy` handles this given `encrypted: true`.
3. **Sign** (`IMG_DO_SIGN`): `cosign sign --yes --key hashivault://... <image>@<digest>`, then
   `cosign attest` the SBOM.

## Vault

Transit key `transit/keys/<name>` signs; KV `secret/data/enc-keys/<env>` holds `public`
(Encrypt step) and `private` (cluster decrypt only). The service account logs in via
`auth/kubernetes/login`; its role reads transit and the public key only. The CSI Vault provider
mounts the private key on the node at pull time, so it never enters the pod.

Opt-in per-commit override: read a `Security-Level: <level>` footer from
`git log -1 --pretty=%B` in Compute Version and export it as `SECURITY_LEVEL`.
