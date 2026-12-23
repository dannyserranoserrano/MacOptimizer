#!/usr/bin/env bash
# Visualizador de uso de disco (tree por tamaño) para ~/ y Library
set -uo pipefail
if [ -f "$HOME/MacOptimizer/.env" ]; then set -a; . "$HOME/MacOptimizer/.env"; set +a; fi
ROOT="${1:-$HOME}"
DEPTH="${2:-2}"
echo "=== Uso de disco: $ROOT (profundidad $DEPTH) ==="
du -h -d "$DEPTH" "$ROOT" 2>/dev/null | sort -hr | head -40