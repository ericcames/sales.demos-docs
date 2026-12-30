#!/usr/bin/env bash
# Render every deck in slides/ into its demo folder under docs/ (#198).
#
#   utilities/render-slides.sh                 # all decks
#   utilities/render-slides.sh f5-read-only    # one deck
#
# Each slides/<deck>.md becomes, beside the demo it belongs to:
#   slides.html  presented in the browser (F = full screen, P = presenter view)
#   slides.pptx  imported into Google Slides; every slide is an image, so edit
#                the Markdown and re-render rather than editing in Slides
#
# The rendered files are committed, so the site build needs neither Marp nor
# Chrome. Re-render after every change to a deck or to the theme.
#
# Needs Node 18+ and Chrome or Chromium (set CHROME_PATH if it is not found).
set -euo pipefail

MARP_VERSION=4.5.1
cd "$(dirname "$0")/.."

# Where each deck is published. One line per deck.
declare -A DEST=(
  [f5-read-only]=docs/demos/network/f5-read-only
)

decks=("$@")
[ ${#decks[@]} -eq 0 ] && decks=("${!DEST[@]}")

for deck in "${decks[@]}"; do
  src="slides/${deck}.md"
  out="${DEST[$deck]:?no destination for deck '$deck' in render-slides.sh}"
  [ -f "$src" ] || { echo "missing $src" >&2; exit 1; }
  for fmt in html pptx; do
    # --no-stdin: without it marp-cli waits for input forever when stdin is not a terminal.
    npx -y "@marp-team/marp-cli@${MARP_VERSION}" --no-stdin \
      --theme slides/theme/aap.css --allow-local-files \
      "$src" -o "${out}/slides.${fmt}"
  done
done
