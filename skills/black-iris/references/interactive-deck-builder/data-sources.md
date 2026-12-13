# Data sources

Collect numbers with a script, not by hand. Preset: `interactive-deck-builder/discover-cluster.sh`
(read-only Kubernetes facts). Otherwise a `set -euo pipefail` script in the deck's `scripts/`
printing `metric: value`; files under `data/` parsed at build time; APIs via `curl -fsSL | jq`
at build time, with baked values as fallback for any runtime fetch (CORS, outages). Run all
discovery at once, date it in `p.source`, and rerun before each delivery.
