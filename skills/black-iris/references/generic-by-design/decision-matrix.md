# Decision matrix

The verdict depends on the role a term plays in its sentence, not on the term. Take the
first branch that fits:

1. **Inclusive list** the reader picks from, three or more items, the user's stack not
   featured first: keep.
2. **Illustrative example**, "e.g., X, Y, Z" or "for example X": keep.
3. **Subject of the artifact**: keep. Test: would removing the term make the artifact
   about a different topic? A PayLink webhook skill names PayLink everywhere, but still
   masks the account ID, region, and webhook host inside the topic. The skill's own name
   and sibling-skill references are not leaks either.
4. **Claims or anchors on the user's stack**, "we use X", "our X", "runs on X", a region
   default, a hardcoded URL: mask.
5. **Unsure**: mask. An over-cautious mask costs a slightly abstract example; a missed leak
   makes the artifact unshareable. The exception is branch 3: masking the subject silently
   changes what the artifact is about.

Open-source tool names follow the same branches: list member keep, topic keep, "we use X"
mask. Spec names, RFC numbers, languages, and patterns are shared vocabulary and stay.

## Cases that need a second look

- **Trigger phrases in a skill description** are what the user might say, not stack
  claims. Keep them, unless every phrase names the same single vendor; then broaden
  ("make our ingress generic").
- **Numbers.** Standard ports (8080, 3000), 30s timeouts, semver, `prod`/`staging`, and
  round replica counts (3, 5, 10) are defaults. Odd cluster sizes, unusual replica counts,
  real public IPs, and internal service names are fingerprints. Round numbers read as
  examples; 22 and 92 read as data.
