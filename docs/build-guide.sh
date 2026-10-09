#!/usr/bin/env bash
# Rebuild docs/IT-Harness-Definitive-Guide.pdf from docs/GUIDE.md (needs pandoc + xelatex + Inter/DejaVu fonts).
set -euo pipefail
cd "$(dirname "$0")"
export LANG=C.UTF-8 LC_ALL=C.UTF-8
pandoc GUIDE.md -f markdown+pipe_tables -t pdf --pdf-engine=xelatex --toc --toc-depth=2 \
  -V fontfamily=fontspec -V mainfont="Inter" -V sansfont="Inter" -V monofont="DejaVu Sans Mono" -V monofontoptions="Scale=0.85" \
  -V geometry:margin=20mm -V geometry:a4paper -V colorlinks=true -V linkcolor=navy -V urlcolor=navy -V toccolor=navy \
  -V fontsize=10pt -V documentclass=article -H guide-latex-header.tex -o IT-Harness-Definitive-Guide.pdf
echo "built IT-Harness-Definitive-Guide.pdf"
