#!/usr/bin/env bash
# Estado de batería, ciclos y salud
set -uo pipefail
if [ -f "$HOME/MacOptimizer/.env" ]; then set -a; . "$HOME/MacOptimizer/.env"; set +a; fi
echo "===== BATERÍA ====="
pmset -g batt 2>/dev/null
echo
echo "===== SALUD / CICLOS ====="
system_profiler SPPowerDataType 2>/dev/null | grep -iE "Cycle Count|Condition|Maximum Capacity|State of Charge|Full Charge|Serial" | sed 's/^ *//'
echo
echo "===== FUENTE DE ALIMENTACIÓN ====="
pmset -g ps 2>/dev/null | head -2