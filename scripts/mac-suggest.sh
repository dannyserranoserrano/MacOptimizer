#!/usr/bin/env bash
# Sugerencias inteligentes: archivos grandes no usados recientemente
set -uo pipefail
if [ -f "$HOME/MacOptimizer/.env" ]; then set -a; . "$HOME/MacOptimizer/.env"; set +a; fi
ROOT="$HOME/MacOptimizer"
DAYS="${1:-90}"
MINMB="${2:-100}"

echo "=== Sugerencias: archivos > ${MINMB}MB no accedidos en ${DAYS} días ==="
echo "(en \$HOME, excl. Library, .Trash)"
echo
find "$HOME" -type f -size +"${MINMB}M" 2>/dev/null \
  ! -path "*/Library/*" ! -path "*/.Trash/*" \
  -atime +"$DAYS" -print0 2>/dev/null | \
  xargs -0 stat -f "%z %Sm %N" -t "%Y-%m-%d" 2>/dev/null | \
  sort -rn | head -30 | while read -r size date path; do
    hsize=$(echo "$size" | awk '{printf "%.0f MB", $1/1048576}')
    echo "  $hsize  (último acceso $date)  $path"
  done

echo
echo "=== Carpetas de proyecto inactivas (> ${DAYS} días sin modificar) ==="
for d in "$HOME"/*/; do
  [ -d "$d" ] || continue
  name=$(basename "$d")
  case "$name" in Library|Desktop|Documents|Downloads|Pictures|Music|Movies|Public|Applications|MacOptimizer) continue;; esac
  lastmod=$(stat -f "%m" "$d" 2>/dev/null)
  now=$(date +%s)
  age=$(( (now - lastmod) / 86400 ))
  if [ "$age" -gt "$DAYS" ]; then
    size=$(du -sh "$d" 2>/dev/null | cut -f1)
    echo "  ${size}  (sin cambios hace ${age} días)  $d"
  fi
done