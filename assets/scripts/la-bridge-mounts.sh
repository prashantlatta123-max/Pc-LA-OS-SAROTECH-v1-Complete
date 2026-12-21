#!/usr/bin/env bash
# Shared User Folders across Linux, Wine (.exe) and Waydroid (.apk)
set -euo pipefail

USER_HOME="${HOME}"
WINE_DRIVE="${USER_HOME}/.wine/drive_c/users/${USER}"
WAYDROID_MEDIA="${USER_HOME}/.local/share/waydroid/data/media/0"

mkdir -p "${USER_HOME}/Downloads" "${USER_HOME}/Pictures" "${USER_HOME}/Documents"

if [ -d "${WINE_DRIVE}" ]; then
  for dir in Downloads Pictures Documents; do
    TARGET="${WINE_DRIVE}/${dir}"
    if [ ! -L "${TARGET}" ]; then
      rm -rf "${TARGET}"
      ln -s "${USER_HOME}/${dir}" "${TARGET}"
    fi
  done
fi

if [ -d "${WAYDROID_MEDIA}" ] && [ -w "${WAYDROID_MEDIA}" ]; then
  mkdir -p "${WAYDROID_MEDIA}/LA-Shared"
  for dir in Downloads Pictures Documents; do
    [ ! -L "${WAYDROID_MEDIA}/LA-Shared/${dir}" ] && ln -s "${USER_HOME}/${dir}" "${WAYDROID_MEDIA}/LA-Shared/${dir}" 2>/dev/null || true
  done
fi
