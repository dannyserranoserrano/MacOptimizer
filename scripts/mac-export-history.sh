#!/usr/bin/env bash
# Exporta los históricos de disco y RAM a un CSV en el Escritorio
set -uo pipefail
if [ -f "$HOME/MacOptimizer/.env" ]; then set -a; . "$HOME/MacOptimizer/.env"; set +a; fi
OUT="$HOME/Desktop/MacOptimizer_Historicos_$(date '+%Y%m%d_%H%M').csv"
{
  echo "fecha,tipo,disco_usado_pct,ram_disponible_gb,ram_usada_gb"
  awk -F, 'NF>=2{print $1",disco,"$2",,"}' $HOME/MacOptimizer/reports/disk-history.csv 2>/dev/null
  awk -F, 'NF>=3{print $1",ram,,"$2","$3}' $HOME/MacOptimizer/reports/ram-history.csv 2>/dev/null
} | sort > "$OUT"
echo "CSV generado: $OUT"
open "$OUT"