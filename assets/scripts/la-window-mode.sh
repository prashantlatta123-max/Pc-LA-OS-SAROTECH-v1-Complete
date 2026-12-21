#!/usr/bin/env bash
# LA OS Window Orientation & Display Mode Controller
# Usage: la-window-mode.sh {max|wide|portrait|left|right}
set -euo pipefail

MODE="${1:-wide}"

if ! command -v wmctrl >/dev/null 2>&1; then
  exit 0
fi

RES=$(xrandr 2>/dev/null | awk '/\*/ {print $1; exit}')
SW="${RES%x*}"
SH="${RES#*x}"
SW="${SW:-1366}"
SH="${SH:-768}"

wmctrl -r :ACTIVE: -b remove,maximized_vert,maximized_horz 2>/dev/null || true

case "${MODE}" in
  max)
    wmctrl -r :ACTIVE: -b add,maximized_vert,maximized_horz 2>/dev/null || true
    ;;
  wide)
    W=$((SW * 86 / 100))
    H=$((SH * 80 / 100))
    X=$(((SW - W) / 2))
    Y=48
    wmctrl -r :ACTIVE: -e "0,${X},${Y},${W},${H}" 2>/dev/null || true
    ;;
  portrait)
    W=420
    H=$((SH - 120))
    [ "${H}" -lt 520 ] && H=520
    X=$(((SW - W) / 2))
    Y=44
    wmctrl -r :ACTIVE: -e "0,${X},${Y},${W},${H}" 2>/dev/null || true
    ;;
  left)
    W=$((SW / 2 - 12))
    H=$((SH - 115))
    wmctrl -r :ACTIVE: -e "0,8,44,${W},${H}" 2>/dev/null || true
    ;;
  right)
    W=$((SW / 2 - 12))
    H=$((SH - 115))
    X=$((SW / 2 + 4))
    wmctrl -r :ACTIVE: -e "0,${X},44,${W},${H}" 2>/dev/null || true
    ;;
  *)
    echo "Usage: la-window-mode.sh {max|wide|portrait|left|right}"
    exit 1
    ;;
esac
