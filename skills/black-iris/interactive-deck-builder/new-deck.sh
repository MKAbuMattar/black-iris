#!/usr/bin/env bash
#
# new-deck.sh, Scaffold a new deck folder by copying the framework templates.
#
# Usage:
#     new-deck.sh <topic-name>
#         creates ./<topic-name>-presentation/ with the framework files,
#         a starter index.html, README, OUTLINE skeleton, and code-examples/.

set -euo pipefail

if [ -t 1 ]; then
    GREEN='\033[0;32m'; YELLOW='\033[1;33m'; NC='\033[0m'
else
    GREEN=''; YELLOW=''; NC=''
fi

if [ $# -ne 1 ]; then
    echo "usage: $0 <topic-name>" >&2
    echo "       e.g. $0 terraform-fundamentals" >&2
    exit 2
fi

TOPIC="$1"
DECK_DIR="${TOPIC}-presentation"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATES="${SCRIPT_DIR}/../assets/interactive-deck-builder/templates"

if [ -d "$DECK_DIR" ]; then
    echo "error: $DECK_DIR already exists" >&2
    exit 1
fi

mkdir -p "$DECK_DIR/code-examples" "$DECK_DIR/assets"

# Copy framework files
cp "${TEMPLATES}/styles.css"       "${DECK_DIR}/styles.css"
cp "${TEMPLATES}/presentation.js"  "${DECK_DIR}/presentation.js"
cp "${TEMPLATES}/scenes.js"        "${DECK_DIR}/scenes.js"
cp "${TEMPLATES}/demo.js"          "${DECK_DIR}/demo.js"
cp "${TEMPLATES}/index.html" "${DECK_DIR}/index.html"

# Minimal README
cat > "${DECK_DIR}/README.md" <<EOF
# ${TOPIC}, Presentation

Serve the parent directory, then open the deck:

    python3 -m http.server 8765
    # http://localhost:8765/${DECK_DIR}/

Press \`?\` in the deck for the keys.

| File | Purpose |
|------|---------|
| index.html       | Slides, one <section class="slide"> each |
| styles.css       | Stage, layouts, themes |
| presentation.js  | Navigation, steps, overview, notes, presenter window |
| scenes.js        | three.js scenes, keyed by data-scene |
| demo.js          | Terminal playback (D) |
| OUTLINE.md       | Section map |
| SPEAKER-GUIDE.md | Notes per slide, generated |
EOF

cat > "${DECK_DIR}/OUTLINE.md" <<EOF
# ${TOPIC}, Outline

1. Opening (teal)
2. The problem (red)
3. The idea (amber)
4. How it works (green)
5. Proof (blue)
6. Closing (teal)
EOF

printf "${GREEN}PASS${NC} created ${DECK_DIR}/\n"
printf "${YELLOW}next${NC}: edit ${DECK_DIR}/index.html, then\n"
printf "        cd ${DECK_DIR%/*}\n"
printf "        python3 -m http.server 8765\n"
