#!/usr/bin/env bash
# Gestor de ítems de inicio con nombres comerciales
set -uo pipefail
if [ -f "$HOME/MacOptimizer/.env" ]; then set -a; . "$HOME/MacOptimizer/.env"; set +a; fi
friendly() {
  case "$1" in
    *synergy*|*symless*) echo "Synergy" ;;
    *dropbox*) echo "Dropbox" ;;
    *google*|*keystone*) echo "Google Updater" ;;
    *istat*) echo "iStat Menus" ;;
    *rustdesk*) echo "RustDesk" ;;
    *anydesk*) echo "AnyDesk" ;;
    *logi*) echo "Logitech Options" ;;
    *microsoft*|*update*) echo "Microsoft Update" ;;
    *paloalto*|*pan*) echo "Palo Alto GlobalProtect" ;;
    *zoom*) echo "Zoom Updater" ;;
    *macoptimizer*) echo "MacOptimizer" ;;
    *) echo "$1" | sed 's/\.plist$//;s/\.agent$//;s/com\.//g;s/\./ /g' ;;
  esac
}
echo "=== LaunchAgents de usuario (~/Library/LaunchAgents) ==="
for f in ~/Library/LaunchAgents/*.plist; do
  [ -f "$f" ] || continue
  n=$(basename "$f")
  case "$n" in com.apple*) continue;; esac
  printf "  %-28s %s\n" "$(friendly "$n")" "$n"
done
echo
echo "=== LaunchAgents de sistema de terceros ==="
for f in /Library/LaunchAgents/*.plist; do
  [ -f "$f" ] || continue
  n=$(basename "$f")
  case "$n" in com.apple*) continue;; esac
  printf "  %-28s %s\n" "$(friendly "$n")" "$n"
done
echo
echo "Para desactivar: launchctl unload <plist>"
echo "Para reactivar:  launchctl load <plist>"