#!/usr/bin/env bash
# Render every slide deck under docs/ (#198, #202).
#
#   utilities/render-slides.sh                                      # every deck
#   utilities/render-slides.sh docs/demos/network/load-balancers/f5/slides/read-only-intro.marp.md
#
# A deck is any docs/**/<name>.marp.md. It renders beside itself to:
#   <name>.html  presented in the browser (F = full screen, P = presenter view)
#   <name>.pptx  imported into Google Slides; every slide is an image, so edit
#                the Markdown and re-render rather than editing in Slides
#
# mkdocs.yml excludes *.marp.md from the site build, so the source is not
# published as a page. The rendered files are committed, so the site build
# needs neither Marp nor Chrome. Re-render after every change to a deck or to
# the shared theme in utilities/slides/aap.css.
#
# Needs Node 18+ and Chrome or Chromium (set CHROME_PATH if it is not found).
set -euo pipefail

MARP_VERSION=4.5.1
cd "$(dirname "$0")/.."

if [ $# -gt 0 ]; then
  decks=("$@")
else
  mapfile -t decks < <(find docs -name '*.marp.md' | sort)
fi
[ ${#decks[@]} -gt 0 ] || { echo "no *.marp.md decks under docs/" >&2; exit 1; }

for src in "${decks[@]}"; do
  [ -f "$src" ] || { echo "missing $src" >&2; exit 1; }
  base="${src%.marp.md}"
  for fmt in html pptx; do
    # --no-stdin: without it marp-cli waits for input forever when stdin is not a terminal.
    npx -y "@marp-team/marp-cli@${MARP_VERSION}" --no-stdin \
      --theme utilities/slides/aap.css --allow-local-files \
      "$src" -o "${base}.${fmt}"
  done
done
