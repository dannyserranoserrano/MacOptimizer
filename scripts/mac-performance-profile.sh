#!/usr/bin/env bash
# Perfil de rendimiento: ahorro (low power) vs máximo
set -uo pipefail
if [ -f "$HOME/MacOptimizer/.env" ]; then set -a; . "$HOME/MacOptimizer/.env"; set +a; fi
MODE="${1:-status}"

case "$MODE" in
  status)
    echo "Estado de energía:"
    pmset -g batt 2>/dev/null | head -2
    echo
    echo "Modo de bajo consumo: usa el interruptor 'Ahorro' / 'Máximo' (puede pedir contraseña)."
    echo
    echo "Estado CPU:"
    sysctl -n machdep.cpu.brand_string 2>/dev/null
    uptime
    ;;
  ahorro)
    osascript -e 'do shell script "pmset -a lowpower 1" with administrator privileges' 2>&1 | head -2
    echo "Modo AHORRO activado (lowpower=1)."
    ;;
  maximo)
    osascript -e 'do shell script "pmset -a lowpower 0" with administrator privileges' 2>&1 | head -2
    echo "Modo MÁXIMO activado (lowpower=0)."
    ;;
  *) echo "Uso: $0 {status|ahorro|maximo}" ;;
esac