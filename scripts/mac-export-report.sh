#!/usr/bin/env bash
# Exporta el estado del equipo a PDF en ~/Desktop
set -uo pipefail
if [ -f "$HOME/MacOptimizer/.env" ]; then set -a; . "$HOME/MacOptimizer/.env"; set +a; fi
OUT="$HOME/Desktop/MacOptimizer_Informe_$(date '+%Y%m%d_%H%M').pdf"
TMP=$(mktemp /tmp/macopt-report.XXXXXX.txt)

{
  echo "MACOPTIMIZER - INFORME DEL EQUIPO"
  echo "Generado: $(date)"
  echo "========================================"
  echo
  echo "HARDWARE"
  system_profiler SPHardwareDataType 2>/dev/null | grep -E "Model Name|Chip|Memory|Serial" | sed 's/^ *//'
  echo
  echo "DISCOS (GB decimal)"
  df -H /System/Volumes/Data "$($HOME/MacOptimizer/scripts/mac-ext-path.sh 2>/dev/null)" 2>/dev/null
  echo
  echo "MEMORIA"
  vm_stat | grep -E "Pages free|Pages active|Pages inactive|Pages wired|Pages occupied by compressor"
  sysctl vm.swapusage 2>/dev/null
  echo
  echo "TOP PROCESOS POR MEMORIA"
  ps aux -m | head -12
  echo
  echo "TOP CARPETAS DE HOME"
  du -sh "$HOME"/* 2>/dev/null | sort -hr | head -12
  echo
  echo "AUTOMATIZACIONES (LaunchAgents)"
  launchctl list 2>/dev/null | grep macoptimizer
  echo
  echo "SALUD"
  "$HOME/MacOptimizer/scripts/mac-storage-health.sh" 2>/dev/null | head -20
} > "$TMP"

cupsfilter -m application/pdf "$TMP" > "$OUT" 2>/dev/null
rm -f "$TMP"
echo "PDF generado: $OUT"
open "$OUT"