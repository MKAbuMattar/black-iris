# Data sources

Real numbers make a deck credible ("4,217 customers, 38 Fortune-500" beats "many
customers"). Discover them before authoring slides, from a script, never by hand: hand-typed
numbers go stale silently.

- **CLI tools** (kubectl, psql, git, redis-cli): the one shipped preset is
  `interactive-deck-builder/discover-cluster.sh` (read-only Kubernetes facts). For anything
  else write a small `set -euo pipefail` script in the deck's own `scripts/discover/` that
  echoes `metric: value` lines, e.g. `psql -t -A -c "SELECT count(*) FROM users"`.
- **Files** (CSV, JSON, YAML): parse at build time and bake the values into the HTML, or,
  when the data is the subject, `fetch("./data/<file>")` at runtime and fill the tiles. Keep
  the file in `data/` so the deck stays self-contained.
- **REST APIs**: `curl -fsSL "$URL" | jq '{...}'` at build time. A runtime fetch needs the
  API to allow your origin (`localhost:8765` in dev) through CORS, and shows "Loading..." if
  the API is down mid-talk; bake the values into the HTML as the fallback.

Display with `.dashboard` holding `.dash-tile`s (`.dash-value`, `.dash-label`, `.dash-sub`);
`styles.css` lays them out.

Freshness: run every discovery together and date-stamp the section (`Discovered: <date>`),
since tiles from different windows contradict each other. For a deck given more than once,
re-run discovery before each delivery (a `make refresh` target or a reminder).
