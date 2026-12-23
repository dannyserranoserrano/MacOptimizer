#!/usr/bin/env bash
# Inventario de extensiones de navegadores (solo lectura)
set -uo pipefail
if [ -f "$HOME/MacOptimizer/.env" ]; then set -a; . "$HOME/MacOptimizer/.env"; set +a; fi
echo "===== GOOGLE CHROME ====="
D="$HOME/Library/Application Support/Google/Chrome"
for prof in "$D"/Default "$D"/Profile*; do
  [ -d "$prof/Extensions" ] || continue
  echo "-- $(basename "$prof") --"
  for ext in "$prof/Extensions"/*; do
    [ -d "$ext" ] || continue
    id=$(basename "$ext")
    name=$(find "$ext" -name manifest.json -maxdepth 3 -exec grep -o '"name"[[:space:]]*:[[:space:]]*"[^"]*"' {} \; 2>/dev/null | head -1 | sed 's/.*: *"//;s/"$//')
    [ -z "$name" ] && name="$id"
    printf "  %-45s %s\n" "$name" "$id"
  done
done

echo
echo "===== BRAVE ====="
D="$HOME/Library/Application Support/BraveSoftware/Brave-Browser"
for prof in "$D"/Default "$D"/Profile*; do
  [ -d "$prof/Extensions" ] || continue
  echo "-- $(basename "$prof") --"
  for ext in "$prof/Extensions"/*; do
    [ -d "$ext" ] || continue
    name=$(find "$ext" -name manifest.json -maxdepth 3 -exec grep -o '"name"[[:space:]]*:[[:space:]]*"[^"]*"' {} \; 2>/dev/null | head -1 | sed 's/.*: *"//;s/"$//')
    printf "  %-45s %s\n" "${name:-$(basename "$ext")}" "$(basename "$ext")"
  done
done

echo
echo "===== FIREFOX ====="
D="$HOME/Library/Application Support/Firefox/Profiles"
for prof in "$D"/*; do
  exts="$prof/extensions"
  [ -d "$exts" ] || continue
  echo "-- $(basename "$prof") --"
  ls "$exts" 2>/dev/null | head -30
done

echo
echo "===== SAFARI ====="
echo "Extensiones Safari se gestionan en Ajustes del Sistema > Extensiones."