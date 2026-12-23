#!/usr/bin/env bash
# Monitor de salud de almacenamiento: interno, iCloud, Disco Externo, symlinks
set -uo pipefail
if [ -f "$HOME/MacOptimizer/.env" ]; then set -a; . "$HOME/MacOptimizer/.env"; set +a; fi

ROOT="$HOME/MacOptimizer"
EXT="$($HOME/MacOptimizer/scripts/mac-ext-path.sh 2>/dev/null)"
LOG="$ROOT/logs/health-$(date '+%Y%m%d-%H%M%S').log"
ALERTS=""

log() { echo "[$(date '+%H:%M:%S')] $*" | tee -a "$LOG"; }
alert() { ALERTS="${ALERTS}$1\n"; log "ALERTA: $1"; }
fmt() { echo "$1" | sed -E 's/([0-9])G([^a-zA-Z]|$)/\1GB\2/g; s/([0-9])M([^a-zA-Z]|$)/\1MB\2/g; s/([0-9])K([^a-zA-Z]|$)/\1KB\2/g'; }

# 1. Disco interno
INT_PCT=$(df /System/Volumes/Data | awk 'NR==2{gsub("%","");print $5}')
INT_FREE=$(fmt "$(df -H /System/Volumes/Data | awk 'NR==2{print $4}')")
log "Interno: ${INT_PCT}% usado, ${INT_FREE} libres"
echo "$(date '+%Y-%m-%d %H:%M'),${INT_PCT}" >> "$ROOT/reports/disk-history.csv"
if [ "$INT_PCT" -ge 80 ]; then alert "Disco interno casi lleno (${INT_PCT}%). Ejecuta macopt optimize."; fi

# historial de RAM (disponible / usada)
RAM_DATA=$(python3 - <<'PY'
import subprocess,re
try:
    out=subprocess.check_output(['vm_stat'],text=True)
    d={}
    for k,v in re.findall(r'Pages ([^:]+):\s+(\d+)\.',out): d[k.replace(' ','_')]=int(v)
    ps=16384/1e9
    a=(d.get('free',0)+d.get('inactive',0)+d.get('speculative',0)+d.get('purgeable',0))*ps
    u=(d.get('active',0)+d.get('wired_down',0)+d.get('occupied_by_compressor',0))*ps
    print(f"{a:.1f},{u:.1f}")
except Exception:
    print("0,0")
PY
)
echo "$(date '+%Y-%m-%d %H:%M'),${RAM_DATA}" >> "$ROOT/reports/ram-history.csv"
# umbral RAM: disponible < 1 GB o swap > 500 MB
AVAIL=$(echo "$RAM_DATA" | cut -d, -f1)
SWAP_MB=$(sysctl -n vm.swapusage 2>/dev/null | sed 's/.*used = //;s/,.*//' | tr -d 'M')
awk -v a="$AVAIL" 'BEGIN{exit !(a<1.0)}' && alert "RAM disponible baja (${AVAIL} GB). Cierra apps pesadas."
if [ -n "$SWAP_MB" ]; then awk -v s="$SWAP_MB" 'BEGIN{exit !(s>500)}' && alert "Swap alto (${SWAP_MB} MB)."; fi

# 2. Disco Externo
if [ -d "$EXT" ]; then
  EL_PCT=$(df "$EXT" | awk 'NR==2{gsub("%","");print $5}')
  EL_FREE=$(fmt "$(df -H "$EXT" | awk 'NR==2{print $4}')")
  log "Disco Externo: ${EL_PCT}% usado, ${EL_FREE} libres"
  if [ "$EL_PCT" -ge 90 ]; then alert "Disco Externo casi lleno (${EL_PCT}%)."; fi
  if [ ! -w "$EXT/MacOptimizer" ]; then alert "Disco Externo no es escribible."; fi
else
  alert "Disco Externo NO está montado. Los symlinks no funcionarán."
fi

# 3. iCloud
ICLOUD="${MACOPT_ICLOUD_BASE:-$HOME/Library/Mobile Documents/com~apple~CloudDocs}"
if [ -d "$ICLOUD" ]; then
  log "iCloud Drive: presente"
  if brctl status 2>/dev/null | grep -qi "error\|failed\|corrupt"; then
    alert "iCloud reporta errores. Revisa 'brctl status'."
  fi
else
  alert "iCloud Drive no encontrado."
fi

# 4. Symlinks
for link in "$HOME/.android/avd" "$HOME/.lmstudio/models/lmstudio-community/DeepSeek-R1-Distill-Llama-8B-GGUF/DeepSeek-R1-Distill-Llama-8B-Q3_K_L.gguf"; do
  if [ -L "$link" ]; then
    if [ -e "$link" ]; then log "Symlink OK: $link"; else alert "Symlink roto: $link (Disco Externo no montado?)"; fi
  elif [ -e "$link" ]; then log "Existe (no symlink): $link"; else log "No existe: $link"; fi
done

if [ -z "$ALERTS" ]; then
  log "Todo OK. Sin alertas."
  osascript -e 'display notification "Almacenamiento OK: interno '"${INT_FREE}"' libres" with title "MacOptimizer Health"' 2>/dev/null || true
else
  log "ALERTAS DETECTADAS:"
  printf "%b" "$ALERTS" | tee -a "$LOG"
  if [ "$(cat "$ROOT/config/alert-sound.txt" 2>/dev/null)" = "on" ]; then
    osascript -e 'display notification "Revisa alertas de almacenamiento" with title "MacOptimizer Health" sound name "Basso"' 2>/dev/null || true
  else
    osascript -e 'display notification "Revisa alertas de almacenamiento" with title "MacOptimizer Health"' 2>/dev/null || true
  fi
fi

echo "----"
echo "Log: $LOG"