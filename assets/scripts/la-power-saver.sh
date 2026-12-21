#!/usr/bin/env bash
# LA OS Battery Guard / Power Saver Toggle
set -euo pipefail

STATE_FILE="${HOME}/.config/la-os/power_saver"
mkdir -p "${HOME}/.config/la-os"

MODE="${1:-toggle}"
CURRENT="off"
[ -f "${STATE_FILE}" ] && CURRENT=$(cat "${STATE_FILE}" 2>/dev/null || echo "off")

if [ "${MODE}" = "toggle" ]; then
  [ "${CURRENT}" = "on" ] && MODE="off" || MODE="on"
fi

echo "${MODE}" > "${STATE_FILE}"

if [ "${MODE}" = "on" ]; then
  command -v brightnessctl >/dev/null 2>&1 && brightnessctl set 45% >/dev/null 2>&1 || true
  command -v notify-send >/dev/null 2>&1 && notify-send "LA OS Battery Guard" "Power Saver ON (Brightness 45%)" || true
else
  command -v brightnessctl >/dev/null 2>&1 && brightnessctl set 80% >/dev/null 2>&1 || true
  command -v notify-send >/dev/null 2>&1 && notify-send "LA OS Battery Guard" "Power Saver OFF (Balanced)" || true
fi
