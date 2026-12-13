# Replacement conventions

Placeholder (`<cloud-provider>`) when the value is the consumer's choice; illustrative list
("e.g., `<X>`, `<Y>`, `<Z>`") in prose; worked value (`acme`, `webapp`, `appdb`,
`team@example.com`) where angle brackets would look broken in code. Drop non-load-bearing
details (home paths, "in our cluster", credit lines).

| Slot | Use |
|---|---|
| Cloud provider | `<Cloud Provider>` in prose, `<cloud-provider>` in code |
| Region | `<region>`, or another cloud's region; never another region of the same vendor |
| Org, repo | `<your-org>`, `acme`, `<your-org>/<repo>` |
| Domain, email | RFC-2606: `example.com`, `*.test`, `*.invalid`; `user@example.com` |
| IP | RFC-5737: `192.0.2.x`, `198.51.100.x`, `203.0.113.x` |
| Phone | `+15555550100` |
| Account ID | `<account-id>` or `123456789012` |
| Secret | `<your-api-key>` or `xxxxx`; a realistic fake reads as real |
| Registry | `registry.example.com/<your-org>/<image>:<tag>` |

A branded product becomes its role ("the CDN", "the CI system"). A fake URL for a real vendor
only moves the leak; a real company as a customer stand-in is a new leak.
