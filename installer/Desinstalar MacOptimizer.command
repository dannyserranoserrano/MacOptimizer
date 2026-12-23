#!/bin/bash
# Desinstala las apps y las tareas programadas de MacOptimizer.
# Las herramientas de ~/MacOptimizer NO se borran (pregunta antes).
set -uo pipefail

echo "===== MacOptimizer: desinstalación ====="

for n in com.danielserrano.macoptimizer.health com.danielserrano.macoptimizer.audit \
         com.danielserrano.macoptimizer.monthly com.danielserrano.macoptimizer.desktop; do
  pl="$HOME/Library/LaunchAgents/$n.plist"
  if [ -f "$pl" ]; then
    launchctl unload "$pl" 2>/dev/null
    rm -f "$pl"
    echo "Tarea eliminada: $n"
  fi
done

for app in "MacOptimizerPro.app" "MacOptimizerDesktop.app"; do
  [ -d "/Applications/$app" ] && rm -rf "/Applications/$app" && echo "App eliminada: /Applications/$app"
done

if [ -d "$HOME/MacOptimizer" ]; then
  read -r -p "¿Borrar también las herramientas y logs de ~/MacOptimizer? [s/N] " r
  case "$r" in
    s|S|si|sí) mv "$HOME/MacOptimizer" "$HOME/.Trash/MacOptimizer-$(date +%Y%m%d-%H%M%S)" && echo "Movida a la Papelera." ;;
    *) echo "Se conserva ~/MacOptimizer." ;;
  esac
fi

echo "===== Desinstalación completada ====="
