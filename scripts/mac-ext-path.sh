#!/usr/bin/env bash
# Devuelve la ruta del volumen externo que contiene MacOptimizer/archive
# Funciona aunque se cambie el nombre del disco.
# Config en ~/MacOptimizer/.env: MACOPT_EXTVOL="/Volumes/TU_DISCO"
if [ -f "$HOME/MacOptimizer/.env" ]; then set -a; . "$HOME/MacOptimizer/.env"; set +a; fi
if [ -n "${MACOPT_EXTVOL:-}" ] && [ -d "$MACOPT_EXTVOL" ]; then echo "$MACOPT_EXTVOL"; exit 0; fi
for v in /Volumes/*; do
  [ -d "$v/MacOptimizer/archive" ] && { echo "$v"; exit 0; }
done
exit 1