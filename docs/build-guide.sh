#!/usr/bin/env bash
# Rebuild docs/IT-Engine-Lab-Guide.pdf from docs/GUIDE.md (needs pandoc + xelatex; uses Inter when installed, else a system font).
set -euo pipefail
cd "$(dirname "$0")"
export LANG=C.UTF-8 LC_ALL=C.UTF-8
for t in pandoc xelatex; do command -v "$t" >/dev/null 2>&1 || { echo "build-guide.sh: $t is not installed (macOS: brew install pandoc && brew install --cask mactex-no-gui; Debian: apt install pandoc texlive-xetex)"; exit 2; }; done
have_font() {  # fc-list (Linux/Homebrew) or system_profiler (stock macOS); exact family match
  if command -v fc-list >/dev/null 2>&1; then fc-list : family 2>/dev/null | grep -qix -- "$1\(,.*\)\{0,1\}"
  elif command -v system_profiler >/dev/null 2>&1; then system_profiler SPFontsDataType 2>/dev/null | grep -qi "Family: $1\$"
  else return 1; fi; }
pick_font() { for f in "$@"; do have_font "$f" && { printf '%s' "$f"; return; }; done; printf '%s' "$1"; }
MAIN="$(pick_font "Inter" "Helvetica Neue" "Helvetica" "TeX Gyre Heros" "DejaVu Sans" "Arial")"
MONO="$(pick_font "DejaVu Sans Mono" "Menlo" "JetBrains Mono" "Courier New")"
[ "$MAIN" = Inter ] || echo "build-guide.sh: Inter not installed, using $MAIN (install Inter from https://rsms.me/inter for the release look)"
pandoc GUIDE.md -f markdown+pipe_tables -t pdf --pdf-engine=xelatex --toc --toc-depth=2 \
  -V fontfamily=fontspec -V mainfont="$MAIN" -V sansfont="$MAIN" -V monofont="$MONO" -V monofontoptions="Scale=0.85" \
  -V geometry:margin=20mm -V geometry:a4paper -V colorlinks=true -V linkcolor=navy -V urlcolor=navy -V toccolor=navy \
  -V fontsize=10pt -V documentclass=article -H guide-latex-header.tex -o IT-Engine-Lab-Guide.pdf
echo "built IT-Engine-Lab-Guide.pdf ($MAIN / $MONO)"
