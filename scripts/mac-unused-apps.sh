#!/usr/bin/env bash
# Detecta apps sin usar (por última apertura según Spotlight)
set -uo pipefail
if [ -f "$HOME/MacOptimizer/.env" ]; then set -a; . "$HOME/MacOptimizer/.env"; set +a; fi
DAYS="${1:-90}"
echo "=== Apps sin usar en los últimos $DAYS días ==="
echo "(según kMDItemLastUsedDate de Spotlight; puede ser impreciso en apps poco usadas)"
echo
for app in /Applications/*.app; do
  [ -d "$app" ] || continue
  name=$(basename "$app" .app)
  last=$(mdls -name kMDItemLastUsedDate -raw "$app" 2>/dev/null)
  if [ -z "$last" ] || [ "$last" = "(null)" ]; then
    printf "  NUNCA       %s\n" "$name"
  else
    epoch=$(date -j -f "%Y-%m-%d %H:%M:%S %z" "$last" +%s 2>/dev/null || echo 0)
    now=$(date +%s)
    [ "$epoch" = "0" ] && { printf "  NUNCA       %s\n" "$name"; continue; }
    age=$(( (now - epoch) / 86400 ))
    if [ "$age" -gt "$DAYS" ]; then
      printf "  %4d días   %s\n" "$age" "$name"
    fi
  fi
done | sort -n