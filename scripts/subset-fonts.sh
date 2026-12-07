#!/usr/bin/env bash
# Regenerates src/assets/fonts from inter-ui (text) and jetbrains-mono (code), the upstream
# builds, keeping only the characters the blog uses.
# Needs fonttools and brotli: pip install fonttools brotli
# (on NixOS: nix-shell -p python3Packages.fonttools python3Packages.brotli --run 'bun run fonts')
set -euo pipefail
cd "$(dirname "$0")/.."

# Basic Latin, Latin-1, a few extra Latin letters, spacing accents, general punctuation
# (dashes, quotes, ellipsis), euro, trademark, arrows (↗) and minus.
UNICODES="U+0020-007E,U+00A0-00FF,U+0131,U+0152-0153,U+02C6,U+02DA,U+02DC,U+2010-2027,U+2030-203A,U+20AC,U+2122,U+2190-2199,U+2212"

for pair in 300:Light 400:Regular 500:Medium; do
  pyftsubset "node_modules/inter-ui/web/Inter-${pair#*:}.woff2" \
    --unicodes="$UNICODES" --layout-features='*' --flavor=woff2 \
    --output-file="src/assets/fonts/inter-${pair%%:*}.woff2"
done

# Code also gets box drawing, for trees and tables in terminal output.
for pair in normal:Regular italic:Italic; do
  pyftsubset "node_modules/jetbrains-mono/fonts/webfonts/JetBrainsMono-${pair#*:}.woff2" \
    --unicodes="$UNICODES,U+2500-257F" --layout-features='*' --flavor=woff2 \
    --output-file="src/assets/fonts/jetbrains-mono-400-${pair%%:*}.woff2"
done
