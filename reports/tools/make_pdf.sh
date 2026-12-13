#!/bin/sh
# Build reports/final/report.pdf from reports/final/report.md:
# pandoc -> HTML (figures embedded) -> Chrome print-to-PDF.
# Usage: reports/tools/make_pdf.sh   (run from anywhere)
set -e
TOOLS="$(cd "$(dirname "$0")" && pwd)"
cd "$TOOLS/../final"
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
TMP="$(mktemp -d)"
pandoc report.md -s --embed-resources --css "$TOOLS/report.css" \
       --metadata pagetitle="ECE 260A Lab 3" -o "$TMP/report.html"
"$CHROME" --headless --disable-gpu --no-pdf-header-footer \
          --print-to-pdf="$PWD/report.pdf" "$TMP/report.html" 2>/dev/null
rm -rf "$TMP"
echo "wrote $PWD/report.pdf"
