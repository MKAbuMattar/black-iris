# Decision matrix

The verdict depends on the role a term plays in its sentence. Take the first branch that fits:

1. Inclusive list of three or more, the user's stack not first: keep.
2. Illustrative example ("e.g., X, Y, Z"): keep.
3. Subject of the artifact (removing it changes the topic): keep, but still mask account IDs,
   regions, and hosts inside the topic. The skill's own name and siblings are not leaks.
4. Claims or anchors the user's stack ("we use X", "runs on X", a region default, a hardcoded
   URL): mask.
5. Unsure: mask, except a branch-3 subject.

Open-source tools follow the same branches. Specs, RFCs, languages, and patterns stay.

- Trigger phrases in a skill description stay, unless every one names the same vendor; then
  broaden.
- Standard ports, 30s timeouts, semver, `prod`/`staging`, round replica counts are defaults.
  Odd sizes (22, 92), real public IPs, internal service names are fingerprints.
