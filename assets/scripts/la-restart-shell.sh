#!/usr/bin/env bash
# Safe Crash/Freeze Recovery: Restarts UI shell without closing apps
set -euo pipefail

openbox --reconfigure 2>/dev/null || true
pkill -x picom 2>/dev/null || true
pkill -x tint2 2>/dev/null || true

CONFIG_DIR="${HOME}/.config/la-os"
TINT_DIR="${HOME}/.config/tint2"

[ -f "${CONFIG_DIR}/picom.conf" ] && picom --config "${CONFIG_DIR}/picom.conf" -b || true
[ -f "${TINT_DIR}/tint2-top.conf" ] && tint2 -c "${TINT_DIR}/tint2-top.conf" >/dev/null 2>&1 &
[ -f "${TINT_DIR}/tint2-dock.conf" ] && tint2 -c "${TINT_DIR}/tint2-dock.conf" >/dev/null 2>&1 &

command -v notify-send >/dev/null 2>&1 && notify-send "LA OS Shell" "Desktop Shell safely reloaded." || true
