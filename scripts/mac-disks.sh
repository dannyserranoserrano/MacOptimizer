#!/usr/bin/env bash
# Gestor de discos: listar, montar/desmontar Disco Externo
set -uo pipefail
if [ -f "$HOME/MacOptimizer/.env" ]; then set -a; . "$HOME/MacOptimizer/.env"; set +a; fi
ACTION="${1:-list}"
VOL="$($HOME/MacOptimizer/scripts/mac-ext-path.sh 2>/dev/null)"

case "$ACTION" in
  list)
    echo "===== VOLUMENES MONTADOS ====="
    df -H | grep -E "^/dev/" | awk '{printf "  %-22s %6s usados %6s libres  %s\n", $1, $3, $4, $9}'
    echo
    if [ -d "$VOL" ]; then echo "Disco Externo: MONTADO"; else echo "Disco Externo: NO montado"; fi
    ;;
  mount)
    if [ -d "$VOL" ]; then echo "Ya está montado."; else
      diskutil mount /dev/disk5s1 2>&1 | head -5
    fi
    ;;
  unmount)
    if [ -d "$VOL" ]; then diskutil unmount "$VOL" 2>&1 | head -5; else echo "No está montado."; fi
    ;;
  eject)
    if [ -d "$VOL" ]; then diskutil eject "$VOL" 2>&1 | head -5; else echo "No está montado."; fi
    ;;
  *) echo "Uso: $0 {list|mount|unmount|eject}" ;;
esac