#!/usr/bin/env bash
# Programador visual de tareas MacOptimizer (launchd)
set -uo pipefail
if [ -f "$HOME/MacOptimizer/.env" ]; then set -a; . "$HOME/MacOptimizer/.env"; set +a; fi
ACTION="${1:-list}"
LABEL="${2:-}"
PREFIX="$HOME/Library/LaunchAgents/com.danielserrano.macoptimizer."
LABELS="audit health monthly"

label_path() { echo "$PREFIX$1.plist"; }

case "$ACTION" in
  list)
    echo "Tareas programadas MacOptimizer:"
    for l in $LABELS; do
      p=$(label_path "$l")
      if [ -f "$p" ]; then
        st=$(launchctl list 2>/dev/null | grep -c "com.danielserrano.macoptimizer.$l")
        if [ "$st" -gt 0 ]; then s="ACTIVA"; else s="DESACTIVADA"; fi
        printf "  %-12s %s\n" "$s" "$l"
      fi
    done
    echo
    echo "Frecuencias: health=cada 24h · audit=cada 7 días · monthly=día 1, 10:00"
    ;;
  enable)
    p=$(label_path "$LABEL"); [ -f "$p" ] && launchctl load "$p" && echo "Activada: $LABEL" || echo "No encontrada: $LABEL"
    ;;
  disable)
    p=$(label_path "$LABEL"); [ -f "$p" ] && launchctl unload "$p" && echo "Desactivada: $LABEL" || echo "No encontrada: $LABEL"
    ;;
  run)
    case "$LABEL" in
      health) $HOME/MacOptimizer/scripts/mac-storage-health.sh ;;
      audit) $HOME/MacOptimizer/scripts/mac-optimizer-agent.sh audit ;;
      monthly) $HOME/MacOptimizer/scripts/mac-clean-all.sh ;;
      *) echo "Tarea desconocida" ;;
    esac
    ;;
  *) echo "Uso: $0 {list|enable|disable|run} [audit|health|monthly]" ;;
esac