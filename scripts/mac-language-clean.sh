#!/usr/bin/env bash
# Lista/limpia idiomas innecesarios en apps (mantiene es y en)
set -uo pipefail
if [ -f "$HOME/MacOptimizer/.env" ]; then set -a; . "$HOME/MacOptimizer/.env"; set +a; fi
MODE="${1:-list}"   # list | clean
APP="${2:-}"

if [ -n "$APP" ]; then
  APPS=("/Applications/$APP.app")
else
  APPS=(/Applications/*.app)
fi

total=0
for app in "${APPS[@]}"; do
  [ -d "$app" ] || continue
  name=$(basename "$app" .app)
  res="$app/Contents/Resources"
  [ -d "$res" ] || continue
  langs=$(find "$res" -maxdepth 1 -type d -name "*.lproj" 2>/dev/null)
  count=$(echo "$langs" | grep -c . || true)
  if [ "$count" -le 2 ]; then continue; fi
  remove=()
  for l in $langs; do
    base=$(basename "$l" .lproj)
    case "$base" in es|en|Base) ;; *) remove+=("$l");; esac
  done
  if [ "${#remove[@]}" -eq 0 ]; then continue; fi
  size=0
  for r in "${remove[@]}"; do
    s=$(du -sk "$r" 2>/dev/null | cut -f1)
    size=$((size + s))
    [ "$MODE" = "clean" ] && rm -rf "$r"
  done
  total=$((total + size))
  printf "  %-35s %2d idiomas, %d a quitar (%d MB)\n" "$name" "$count" "${#remove[@]}" "$((size/1024))"
done

echo "Total: $((total/1024)) MB ${MODE:+(modo $MODE)}"
[ "$MODE" = "list" ] && echo "Para limpiar: $0 clean [NombreApp]"