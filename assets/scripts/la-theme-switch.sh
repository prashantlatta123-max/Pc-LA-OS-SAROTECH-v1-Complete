#!/usr/bin/env bash
# LA OS 2-Theme Switcher: normal (Normal Color) | green (Teal Mint Green)
set -euo pipefail

THEME="${1:-normal}"
CONFIG_DIR="${HOME}/.config/la-os"
GTK_DIR="${HOME}/.config/gtk-3.0"
TINT_DIR="${HOME}/.config/tint2"
ROFI_DIR="${HOME}/.config/rofi"
THEME_ROOT="/usr/share/la-os/themes"
WALL_ROOT="/usr/share/la-os/wallpapers"

mkdir -p "${CONFIG_DIR}" "${GTK_DIR}" "${TINT_DIR}" "${ROFI_DIR}"

case "${THEME}" in
  normal)
    THEME_DIR="${THEME_ROOT}/normal-color"
    WALL="${WALL_ROOT}/normal-color.png"
    ;;
  green)
    THEME_DIR="${THEME_ROOT}/teal-mint-green"
    WALL="${WALL_ROOT}/teal-mint-green.png"
    ;;
  *)
    echo "Usage: la-theme-switch.sh {normal|green}"
    exit 1
    ;;
esac

echo "${THEME}" > "${CONFIG_DIR}/active_theme"

[ -f "${THEME_DIR}/gtk.css" ] && cp "${THEME_DIR}/gtk.css" "${GTK_DIR}/gtk.css"
[ -f "${THEME_DIR}/rofi.rasi" ] && cp "${THEME_DIR}/rofi.rasi" "${ROFI_DIR}/config.rasi"
[ -f "${THEME_DIR}/tint2-top.conf" ] && cp "${THEME_DIR}/tint2-top.conf" "${TINT_DIR}/tint2-top.conf"
[ -f "${THEME_DIR}/tint2-dock.conf" ] && cp "${THEME_DIR}/tint2-dock.conf" "${TINT_DIR}/tint2-dock.conf"

cat << 'EOF' > "${CONFIG_DIR}/picom.conf"
backend = "xrender";
vsync = false;
fading = false;
shadow = false;
blur-method = "none";
corner-radius = 10;
inactive-opacity = 0.98;
active-opacity = 1.0;
EOF

if [ -n "${DISPLAY:-}" ]; then
  if command -v feh >/dev/null 2>&1 && [ -f "${WALL}" ]; then
    feh --bg-fill "${WALL}" 2>/dev/null || true
  fi
  pkill -x picom 2>/dev/null || true
  command -v picom >/dev/null 2>&1 && picom --config "${CONFIG_DIR}/picom.conf" -b || true

  pkill -x tint2 2>/dev/null || true
  if command -v tint2 >/dev/null 2>&1; then
    [ -f "${TINT_DIR}/tint2-top.conf" ] && tint2 -c "${TINT_DIR}/tint2-top.conf" >/dev/null 2>&1 &
    [ -f "${TINT_DIR}/tint2-dock.conf" ] && tint2 -c "${TINT_DIR}/tint2-dock.conf" >/dev/null 2>&1 &
  fi
  command -v notify-send >/dev/null 2>&1 && notify-send "LA OS Theme" "Active Theme: ${THEME}" || true
fi

echo "[LA OS] Applied theme: ${THEME}"
