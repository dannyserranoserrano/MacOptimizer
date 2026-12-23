#!/usr/bin/env bash
# Monitor WiFi: red actual, señal, canales y contraseñas guardadas
set -uo pipefail
if [ -f "$HOME/MacOptimizer/.env" ]; then set -a; . "$HOME/MacOptimizer/.env"; set +a; fi
echo "===== RED ACTUAL ====="
networksetup -getairportnetwork en0 2>/dev/null || echo "(no disponible)"
echo
echo "===== DETALLES ====="
system_profiler SPAirPortDataType 2>/dev/null | grep -E "SSID|BSSID|Channel|Signal|Noise|Tx Rate|PHY Mode|Security|Status|Interfaces" | sed 's/^ *//' | head -25
echo
echo "===== CALIDAD DE SEÑAL ====="
RSSI=$(system_profiler SPAirPortDataType 2>/dev/null | awk -F': ' '/Signal \/ Noise/{print $2; exit}' | tr -d ' ')
echo "RSSI: ${RSSI:-no disponible} dBm"
if [ -n "$RSSI" ]; then
  if [ "$RSSI" -ge -50 ]; then Q="EXCELENTE"; elif [ "$RSSI" -ge -60 ]; then Q="BUENA"; elif [ "$RSSI" -ge -70 ]; then Q="REGULAR"; else Q="DÉBIL"; fi
  echo "Calidad: $Q"
fi
echo
echo "===== CONTRASEÑAS GUARDADAS (requiere permiso del llavero) ====="
security find-generic-password -D "AirPort network password" 2>&1 | grep -E '"acct"|"svce"' | head -20 || echo "(no se pudo leer; el llavero puede pedir contraseña)"