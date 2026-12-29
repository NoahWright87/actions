#!/usr/bin/env bash
# Stands in for a real build (npm run build): pages in, example/dist out.
set -euo pipefail
cd "$(dirname "$0")"
rm -rf dist
mkdir dist
for page in index second; do
  text="$(< "$page.html")"
  printf '%s\n' "${text//@GREETING@/"${GREETING:-GREETING was not set}"}" > "dist/$page.html"
done
cp style.css dist/
