# Data sources

Real numbers make a deck credible. Collect them with a script before writing slides;
hand-typed numbers go stale without anyone noticing.

- **CLI tools**: the shipped preset is `interactive-deck-builder/discover-cluster.sh`
  (read-only Kubernetes facts, printed as headed sections). For other tools write a small
  `set -euo pipefail` script in the deck's `scripts/` that prints `metric: value` lines.
- **Files** (CSV, JSON, YAML): parse at build time and write the values into the HTML,
  or `fetch("./data/<file>")` at runtime when the data is the subject. Keep the file in
  `data/` so the deck stays self-contained.
- **APIs**: `curl -fsSL "$URL" | jq '{...}'` at build time. A runtime fetch needs CORS
  for your origin and fails mid-talk if the API is down; bake values into the HTML as the
  fallback.

Values go in a `data` slide (`p.stat` for the headline number, `dl.tiles` for the rest)
or a scene's `[data-stat]` tiles. Put the date in `p.source`. Run every discovery at
once, since tiles from different windows contradict each other, and rerun before each
delivery.
