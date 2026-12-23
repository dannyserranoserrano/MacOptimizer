#!/usr/bin/env bash
# Limpieza total (segura): cachés + snapshots + purga de RAM + verificación
set -uo pipefail
if [ -f "$HOME/MacOptimizer/.env" ]; then set -a; . "$HOME/MacOptimizer/.env"; set +a; fi
ROOT="$HOME/MacOptimizer"
LOG="$ROOT/logs/clean-all-$(date '+%Y%m%d-%H%M%S').log"

echo "===== LIMPIEZA TOTAL =====" | tee -a "$LOG"
echo "1/4 Limpiando cachés..." | tee -a "$LOG"
"$ROOT/scripts/mac-cache-clean.sh" 2>&1 | tail -3 | tee -a "$LOG"
echo "2/4 Purgando snapshots locales..." | tee -a "$LOG"
tmutil thinlocalsnapshots / 999999999999 4 2>&1 | head -5 | tee -a "$LOG"
echo "3/4 Liberando memoria..." | tee -a "$LOG"
"$ROOT/scripts/mac-free-ram.sh" 2>&1 | tail -4 | tee -a "$LOG"
echo "4/4 Verificando salud e integridad..." | tee -a "$LOG"
"$ROOT/scripts/mac-storage-health.sh" 2>&1 | tail -8 | tee -a "$LOG"
"$ROOT/scripts/mac-integrity-check.sh" 2>&1 | tail -4 | tee -a "$LOG"
echo "===== FINALIZADO =====" | tee -a "$LOG"
df -H /System/Volumes/Data | tail -1 | tee -a "$LOG"
osascript -e 'display notification "Limpieza total completada" with title "MacOptimizer"' 2>/dev/null || true