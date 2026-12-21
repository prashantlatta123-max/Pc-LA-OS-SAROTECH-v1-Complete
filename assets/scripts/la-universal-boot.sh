#!/usr/bin/env bash
# LA OS Universal Hardware Auto-Tuning (DDR3 2GB/HDD -> DDR5/SSD)
set -euo pipefail

RAM_KB=$(awk '/MemTotal/ {print $2}' /proc/meminfo)
RAM_MB=$((RAM_KB / 1024))

ROOT_SRC=$(findmnt -n -o SOURCE / 2>/dev/null || echo "")
ROOT_DEV=$(lsblk -no PKNAME "${ROOT_SRC}" 2>/dev/null | head -n1 || echo "")
IS_HDD="0"
if [ -n "${ROOT_DEV}" ] && [ -f "/sys/block/${ROOT_DEV}/queue/rotational" ]; then
  IS_HDD=$(cat "/sys/block/${ROOT_DEV}/queue/rotational" 2>/dev/null || echo "0")
fi

if [ "${RAM_MB}" -le 4200 ] || [ "${IS_HDD}" = "1" ]; then
  PROFILE="lite"
  ZRAM_PERCENT=60
  SWAPPINESS=15
elif [ "${RAM_MB}" -le 8500 ]; then
  PROFILE="balanced"
  ZRAM_PERCENT=40
  SWAPPINESS=10
else
  PROFILE="ultra"
  ZRAM_PERCENT=25
  SWAPPINESS=5
fi

if [ "$(id -u)" -eq 0 ]; then
  if [ -f /etc/default/zramswap ]; then
    sed -i "s/^PERCENT=.*/PERCENT=${ZRAM_PERCENT}/" /etc/default/zramswap || true
    systemctl restart zramswap 2>/dev/null || true
  fi
  sysctl -w vm.swappiness="${SWAPPINESS}" >/dev/null 2>&1 || true
  mkdir -p /run/la-os
  cat << EOF > /run/la-os/hardware.env
RAM_MB=${RAM_MB}
IS_HDD=${IS_HDD}
PROFILE=${PROFILE}
ZRAM_PERCENT=${ZRAM_PERCENT}
EOF
  exit 0
fi

CONFIG_DIR="${HOME}/.config/la-os"
mkdir -p "${CONFIG_DIR}"
SAVED_THEME="normal"
if [ -f "${CONFIG_DIR}/active_theme" ]; then
  SAVED_THEME=$(cat "${CONFIG_DIR}/active_theme" 2>/dev/null || echo "normal")
fi

if [ -x /usr/local/bin/la-theme-switch.sh ]; then
  /usr/local/bin/la-theme-switch.sh "${SAVED_THEME}" >/dev/null 2>&1 || true
fi

if [ -x /usr/local/bin/la-bridge-mounts.sh ]; then
  /usr/local/bin/la-bridge-mounts.sh >/dev/null 2>&1 || true
fi
