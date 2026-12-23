#!/usr/bin/env bash
# Datos para el widget: discos configurados + memoria disponible/usada
# Salida:
# DISK|<nombre>|<porcentaje>|<libre>
# MEM|<disponible GB>|<usada GB>
set -uo pipefail
if [ -f "$HOME/MacOptimizer/.env" ]; then set -a; . "$HOME/MacOptimizer/.env"; set +a; fi
CFG="$HOME/MacOptimizer/config/widget-disks.txt"

# config por defecto
if [ ! -f "$CFG" ]; then
  EXT=$($HOME/MacOptimizer/scripts/mac-ext-path.sh 2>/dev/null)
  printf '/System/Volumes/Data\n%s\n' "$EXT" > "$CFG"
fi

while IFS= read -r path || [ -n "$path" ]; do
  [ -z "$path" ] && continue
  [ -d "$path" ] || continue
  pct=$(df "$path" 2>/dev/null | awk 'NR==2{gsub("%","");print $5}')
  free=$(df -H "$path" 2>/dev/null | awk 'NR==2{print $4}')
  [ -z "$pct" ] && continue
  # nombre amigable
  case "$path" in
    /System/Volumes/Data) name="Macintosh HD" ;;
    *) name=$(basename "$path") ;;
  esac
  # si es el disco externo detectado, mostrar nombre amigable
  EXT=$($HOME/MacOptimizer/scripts/mac-ext-path.sh 2>/dev/null)
  [ "$path" = "$EXT" ] && name="Disco Externo"
  echo "DISK|$name|${pct}|${free}"
done < "$CFG"

# memoria: disponible = free+inactive+speculative+purgeable; usada = active+wired+compressor
python3 - <<'PY'
import subprocess,re
try:
    out=subprocess.check_output(['vm_stat'],text=True)
    d={}
    for k,v in re.findall(r'Pages ([^:]+):\s+(\d+)\.',out): d[k.replace(' ','_')]=int(v)
    ps=16384/1e9
    avail=(d.get('free',0)+d.get('inactive',0)+d.get('speculative',0)+d.get('purgeable',0))*ps
    used=(d.get('active',0)+d.get('wired_down',0)+d.get('occupied_by_compressor',0))*ps
    print(f"MEM|{avail:.1f}|{used:.1f}")
except Exception:
    print("MEM|0|0")
PY