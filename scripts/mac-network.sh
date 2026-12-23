#!/usr/bin/env bash
# Analizador de redes: interfaces, WiFi, conexiones, puertos
set -uo pipefail
if [ -f "$HOME/MacOptimizer/.env" ]; then set -a; . "$HOME/MacOptimizer/.env"; set +a; fi
echo "===== INTERFACES ====="
ifconfig -a 2>/dev/null | grep -E "^[a-z0-9]+:|inet |inet6 " | head -40
echo
echo "===== WiFi ACTUAL ====="
networksetup -getairportnetwork en0 2>/dev/null || echo "(no disponible)"
echo
echo "===== CONEXIONES ESTABLECIDAS ====="
netstat -an -p tcp 2>/dev/null | grep ESTABLISHED | head -20
echo
echo "===== PUERTOS EN ESCUCHA ====="
lsof -nP -iTCP -sTCP:LISTEN 2>/dev/null | head -25
echo
echo "===== DNS ====="
scutil --dns 2>/dev/null | grep "nameserver" | head -5
echo
echo "===== PRUEBA DE CONECTIVIDAD ====="
ping -c 2 -t 3 1.1.1.1 2>/dev/null | tail -3 || echo "(sin conectividad)"
echo
echo "===== VELOCIDAD DE CONEXIÓN (networkQuality) ====="
networkQuality 2>&1 | head -12 || echo "(networkQuality no disponible)"
