#!/usr/bin/env bash
# LA OS Smart Horizontal Installer & Launcher (.apk | .exe/.msi | .deb | .AppImage)
set -euo pipefail

FILE="${1:-}"
MODE="${2:-ask}"

if [ -z "${FILE}" ] || [ ! -f "${FILE}" ]; then
  if command -v zenity >/dev/null 2>&1 && [ -n "${DISPLAY:-}" ]; then
    FILE=$(zenity --file-selection --title="LA OS Installer — .apk, .exe, .deb या .AppImage चुनें" 2>/dev/null || true)
  fi
fi

[ -z "${FILE}" ] && exit 0
[ ! -f "${FILE}" ] && exit 1

BASENAME=$(basename "${FILE}")
EXT_LOWER=$(echo "${BASENAME##*.}" | tr '[:upper:]' '[:lower:]')
SHORT_NAME="${BASENAME%.*}"
DESKTOP_DIR="${HOME}/.local/share/applications"
mkdir -p "${DESKTOP_DIR}"

ask_mode() {
  local default_mode="$1"
  if [ "${MODE}" != "ask" ]; then
    echo "${MODE}"
    return
  fi
  if command -v zenity >/dev/null 2>&1 && [ -n "${DISPLAY:-}" ]; then
    local picked
    local w_flag="FALSE"
    local m_flag="FALSE"
    local p_flag="FALSE"
    [ "${default_mode}" = "wide" ] && w_flag="TRUE"
    [ "${default_mode}" = "max" ] && m_flag="TRUE"
    [ "${default_mode}" = "portrait" ] && p_flag="TRUE"
    picked=$(zenity --list --radiolist \
      --title="LA OS Display Mode" \
      --text="ऐप '${SHORT_NAME}' किस स्क्रीन मोड में खोलना है?" \
      --column="चुनें" --column="मोड" --column="विवरण" \
      "${w_flag}" "wide" "Wide Screen (16:9 लैपटॉप व्यू)" \
      "${m_flag}" "max" "Maximize (पूरी स्क्रीन)" \
      "${p_flag}" "portrait" "Portrait (मोबाइल / खड़ा व्यू)" \
      --width=420 --height=260 2>/dev/null || echo "${default_mode}")
    echo "${picked:-$default_mode}"
  else
    echo "${default_mode}"
  fi
}

create_shortcut() {
  local badge="$1"
  local exec_cmd="$2"
  local safe_id
  safe_id=$(echo "${SHORT_NAME}" | tr -cd '[:alnum:]_-')
  cat << EOF > "${DESKTOP_DIR}/la-user-${safe_id}.desktop"
[Desktop Entry]
Type=Application
Name=[${badge}] ${SHORT_NAME}
Exec=${exec_cmd}
Icon=application-x-executable
Terminal=false
Categories=Utility;
EOF
  chmod +x "${DESKTOP_DIR}/la-user-${safe_id}.desktop"
}

case "${EXT_LOWER}" in
  deb)
    if command -v lxterminal >/dev/null 2>&1; then
      lxterminal -e "bash -c 'echo "[LA OS Open-Source Installer] Installing ${BASENAME}..."; sudo apt-get update && sudo apt-get install -y "${FILE}"; read -p "Done. Press Enter to close..."'"
    else
      pkexec apt-get install -y "${FILE}"
    fi
    ;;

  appimage)
    chmod +x "${FILE}"
    CHOSEN=$(ask_mode "wide")
    create_shortcut "LNX" "/usr/local/bin/la-app-runner.sh \"${FILE}\" ${CHOSEN}"
    "${FILE}" &
    sleep 2
    /usr/local/bin/la-window-mode.sh "${CHOSEN}" || true
    ;;

  exe|msi)
    if ! command -v wine >/dev/null 2>&1; then
      if command -v zenity >/dev/null 2>&1; then
        if zenity --question --title="Windows Bridge (Wine)" --text="Windows (.exe) चलाने के लिए Wine अभी इंस्टॉल नहीं है। क्या आप इसे अभी सेटअप करना चाहते हैं?"; then
          lxterminal -e "bash -c 'sudo dpkg --add-architecture i386 && sudo apt-get update && sudo apt-get install -y wine; read -p "Wine तैयार है! Enter दबाएँ..."'"
        fi
      fi
      exit 0
    fi
    CHOSEN=$(ask_mode "wide")
    create_shortcut "WIN" "/usr/local/bin/la-app-runner.sh \"${FILE}\" ${CHOSEN}"
    WINEDEBUG=-all wine "${FILE}" &
    APP_PID=$!
    sleep 3
    /usr/local/bin/la-window-mode.sh "${CHOSEN}" || true
    wait "${APP_PID}" || true
    wineserver -k 2>/dev/null || true
    ;;

  apk)
    if ! command -v waydroid >/dev/null 2>&1; then
      if command -v zenity >/dev/null 2>&1; then
        zenity --info --title="Android Bridge (Waydroid)" --text="Android (.apk) चलाने के लिए पहले LA Add-on Hub से 'Android Bridge (Waydroid)' एक्टिव करें।"
      fi
      exit 0
    fi
    CHOSEN=$(ask_mode "portrait")
    create_shortcut "AND" "/usr/local/bin/la-app-runner.sh \"${FILE}\" ${CHOSEN}"
    waydroid session start &
    sleep 3
    waydroid app install "${FILE}" || true
    if command -v cage >/dev/null 2>&1; then
      if [ "${CHOSEN}" = "portrait" ]; then
        cage -s -- waydroid show-full-ui &
      else
        cage -- waydroid show-full-ui &
      fi
      CAGE_PID=$!
      sleep 2
      /usr/local/bin/la-window-mode.sh "${CHOSEN}" || true
      wait "${CAGE_PID}" || true
    else
      waydroid show-full-ui
    fi
    waydroid session stop 2>/dev/null || true
    ;;

  *)
    if command -v zenity >/dev/null 2>&1; then
      zenity --error --title="LA OS Installer" --text="असमर्थित फ़ाइल प्रकार: .${EXT_LOWER}"
    fi
    exit 1
    ;;
esac
