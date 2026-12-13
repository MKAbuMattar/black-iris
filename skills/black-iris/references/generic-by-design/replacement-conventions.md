# Replacement conventions

Use the canonical shape when one exists: consistent placeholders make a scrubbed artifact
recognizable to the next reader. Pick one of three strategies:

1. **Placeholder** (`<cloud-provider>`, `registry.example.com`) when the value is the
   consumer's choice and the artifact is a template.
2. **Illustrative list** ("an ingress controller (e.g., `<X>`, `<Y>`, `<Z>`)") in prose
   where naming the class helps the reader recognize it.
3. **Worked value** (`acme`, `webapp`, `appdb`, `appuser`, `team@example.com`) where code
   would look broken with angle brackets, or the reader would over-replace a placeholder.

Drop the line instead when the detail is not load-bearing: a home path, "in our cluster",
a credit line.

## Canonical placeholders

| Slot | Use |
|---|---|
| Cloud provider | `<Cloud Provider>` in prose, `<cloud-provider>` in code |
| Region | `<region>`, or a different cloud's region; never another region of the same vendor |
| Org, repo | `<your-org>`, `acme`, `<your-org>/<repo>` |
| Domain, email | `example.com`, `.org`, `.net`, `*.example`, `*.test`, `*.invalid` (RFC-2606); `user@example.com` |
| IP | `192.0.2.x`, `198.51.100.x`, `203.0.113.x` (RFC-5737, never route) |
| Phone | `+15555550100` (NANP reserved) |
| Account ID | `<account-id>` or `123456789012` |
| Secret, API key | `<your-api-key>` or `xxxxx`; a realistic fake reads as a real key |
| Service, namespace, bucket, database | `<service-name>`/`web-api`, `<namespace>`/`default`, `<bucket-name>`, `<database>`/`appdb` |

Branded product becomes its role: "the payments provider", "the CDN", "the ingress
controller", "the observability platform", "the CI system", "the secrets manager", and so
on for each category. A realistic fake URL for a real vendor only moves the leak, and a
real company name as a stand-in for a customer is a new leak; use `acme`.
