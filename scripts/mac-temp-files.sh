#!/usr/bin/env bash
# Detector/limpieza de archivos temporales y basura
set -uo pipefail
if [ -f "$HOME/MacOptimizer/.env" ]; then set -a; . "$HOME/MacOptimizer/.env"; set +a; fi
MODE="${1:-list}"
ROOT="${2:-$HOME}"
LOG="$HOME/MacOptimizer/logs/temp-clean-$(date '+%Y%m%d-%H%M%S').log"
total=0

echo "=== Archivos temporales en $ROOT ===" | tee -a "$LOG"
find "$ROOT" -type f \( \
  -name "*.tmp" -o -name "*.temp" -o -name "*.swp" -o -name "*.swo" \
  -o -name "*~" -o -name ".DS_Store" -o -name "Thumbs.db" -o -name "desktop.ini" \
  \) 2>/dev/null ! -path "*/Library/*" ! -path "*/.git/*" -print0 | \
  xargs -0 -r du -k 2>/dev/null | sort -nr | head -40 | while read -r kb f; do
    total=$((total + kb))
    printf "  %8d KB  %s\n" "$kb" "$f" | tee -a "$LOG"
    [ "$MODE" = "clean" ] && rm -f "$f"
  done

echo "Mostrando hasta 40 archivos. Total mostrado: $((total/1024)) MB" | tee -a "$LOG"
[ "$MODE" = "list" ] && echo "Para limpiar: $0 clean" | tee -a "$LOG"

# quarantine xattrs (solo informe)
q=$(find "$ROOT/Downloads" -maxdepth 2 -type f -xattrname com.apple.quarantine 2>/dev/null | wc -l)
echo "Archivos en Downloads con xattr de cuarentena: $q" | tee -a "$LOG"