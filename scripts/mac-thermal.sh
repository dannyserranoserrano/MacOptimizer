#!/usr/bin/env bash
# Monitor térmico y de carga (sin sudo)
set -uo pipefail
if [ -f "$HOME/MacOptimizer/.env" ]; then set -a; . "$HOME/MacOptimizer/.env"; set +a; fi
echo "=== Thermal status ==="
pmset -g therm 2>/dev/null || echo "(pmset no disponible)"
echo
echo "=== Carga CPU ==="
uptime
echo
echo "=== Top 5 por CPU ==="
ps aux -r | head -6
echo
echo "=== Batería (si aplica) ==="
pmset -g batt 2>/dev/null | head -3
echo
echo "=== Ventilador / sensores (requiere sudo powermetrics) ==="
echo "Ejecuta: sudo powermetrics --samplers smc -n 1"