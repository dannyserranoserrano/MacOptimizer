#!/usr/bin/env bash
# Busca archivos grandes y permite moverlos a Disco Externo (cuarentena)
set -uo pipefail
if [ -f "$HOME/MacOptimizer/.env" ]; then set -a; . "$HOME/MacOptimizer/.env"; set +a; fi
ROOT="$HOME/MacOptimizer"
THRESHOLD="${1:-500M}"   # tamaño mínimo (ej: 100M, 500M, 1G)
MODE="${2:-list}"        # list | move
QUARANTINE="$($HOME/MacOptimizer/scripts/mac-ext-path.sh 2>/dev/null)/MacOptimizer/archive/quarantine"

echo "=== Archivos > $THRESHOLD en \$HOME (excl. Library caches) ==="
find "$HOME" -type f -size +"$THRESHOLD" 2>/dev/null \
  ! -path "*/Library/Caches/*" \
  ! -path "*/.Trash/*" \
  -print0 | xargs -0 du -h 2>/dev/null | sort -hr | head -40

if [ "$MODE" = "move" ]; then
  if [ ! -d "$($HOME/MacOptimizer/scripts/mac-ext-path.sh 2>/dev/null)" ]; then echo "Disco Externo no montado."; exit 1; fi
  mkdir -p "$QUARANTINE"
  echo
  echo "Modo move: los archivos listados se moverán a $QUARANTINE"
  echo "Ejecuta manualmente: mv <archivo> $QUARANTINE/"
fi