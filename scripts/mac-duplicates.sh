#!/usr/bin/env bash
# Duplicados: DUP|MB|ruta1|ruta2|...
set -uo pipefail
if [ -f "$HOME/MacOptimizer/.env" ]; then set -a; . "$HOME/MacOptimizer/.env"; set +a; fi
ROOT="${1:-$HOME}"
MINKB="${2:-1024}"
tmp=$(mktemp)
find "$ROOT" -type f -size +"${MINKB}k" 2>/dev/null \
  ! -path "*/Library/*" ! -path "*/.Trash/*" \
  -print0 | xargs -0 -r du -k 2>/dev/null | sort -nr > "$tmp"
awk '{print $1}' "$tmp" | uniq -d | while read -r size; do
  files=$(awk -v s="$size" '$1==s{sub($1"[[:space:]]*","");print}' "$tmp")
  n=$(echo "$files" | wc -l)
  [ "$n" -lt 2 ] && continue
  echo "DUP|$((size/1024))|$(echo "$files" | tr '\n' '|' | sed 's/|$//')"
done
rm -f "$tmp"