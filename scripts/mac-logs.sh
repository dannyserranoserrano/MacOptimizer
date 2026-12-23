#!/usr/bin/env bash
# Visor de logs en tiempo real de MacOptimizer
set -uo pipefail
if [ -f "$HOME/MacOptimizer/.env" ]; then set -a; . "$HOME/MacOptimizer/.env"; set +a; fi
ROOT="$HOME/MacOptimizer"
LINES="${1:-40}"

echo "===== LOGS RECIENTES DE MACOPTIMIZER ====="
for f in "$ROOT"/logs/*.log; do
  [ -f "$f" ] || continue
  echo "--- $(basename "$f") ---"
  tail -n "$LINES" "$f"
  echo
done | tail -200