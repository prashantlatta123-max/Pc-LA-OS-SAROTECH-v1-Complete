#!/usr/bin/env bash
# LA OS (LA-OS-SAROTECH v1.0) Master Debian 13 Universal Live ISO Builder
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORK_DIR="${HOME}/la-os-master-build"
BROWSER_CHOICE="${BROWSER_CHOICE:-firefox-esr}"

FREE_GB=$(df -BG "${HOME}" | awk 'NR==2 {gsub("G",""); print $4}')
if [ "${FREE_GB}" -lt 18 ]; then
  echo "[ERROR] कम से कम 18-20 GB खाली जगह चाहिए। अभी उपलब्ध: ${FREE_GB} GB"
  exit 1
fi

FS_TYPE=$(df -T "${HOME}" | awk 'NR==2 {print $2}')
if [ "${FS_TYPE}" = "fuseblk" ] || [ "${FS_TYPE}" = "ntfs" ] || [ "${FS_TYPE}" = "vfat" ]; then
  echo "[ERROR] Windows (NTFS/FAT) पार्टीशन पर Linux ISO बिल्ड नहीं होता। इसे ext4 होम फ़ोल्डर में चलाएँ।"
  exit 1
fi

rm -rf "${WORK_DIR}"
mkdir -p "${WORK_DIR}"
cd "${WORK_DIR}"

echo "[LA OS] Configuring Debian 13 (Trixie) Live Build..."
lb config \
  --mode debian \
  --distribution trixie \
  --architecture amd64 \
  --archive-areas "main contrib non-free non-free-firmware" \
  --mirror-bootstrap "http://deb.debian.org/debian/" \
  --mirror-chroot "http://deb.debian.org/debian/" \
  --mirror-binary "http://deb.debian.org/debian/" \
  --parent-mirror-bootstrap "http://deb.debian.org/debian/" \
  --parent-mirror-chroot "http://deb.debian.org/debian/" \
  --parent-mirror-binary "http://deb.debian.org/debian/" \
  --security false \
  --apt-source-archives false \
  --binary-images iso-hybrid \
  --debian-installer false \
  --bootappend-live "boot=live components quiet splash locales=en_US.UTF-8 zswap.enabled=1"

# Debian 13 (Trixie) की सही Security Repository जोड़ें
mkdir -p config/archives
echo "deb http://security.debian.org/debian-security trixie-security main contrib non-free non-free-firmware" > config/archives/trixie-security.list.chroot
echo "deb http://security.debian.org/debian-security trixie-security main contrib non-free non-free-firmware" > config/archives/trixie-security.list.binary

mkdir -p config/package-lists
cat << 'EOF' > config/package-lists/la-os-core.list.chroot
xorg
xserver-xorg-video-intel
xserver-xorg-video-amdgpu
xserver-xorg-video-nouveau
xserver-xorg-video-vesa
xserver-xorg-input-libinput
lightdm
lightdm-gtk-greeter
openbox
obconf
picom
tint2
rofi
pcmanfm
lxterminal
lxpolkit
dunst
libnotify-bin
feh
wmctrl
xdotool
zenity
cage
python3-gi
gir1.2-gtk-3.0
calamares
calamares-settings-debian
firmware-linux
firmware-misc-nonfree
firmware-atheros
firmware-realtek
firmware-iwlwifi
intel-microcode
amd64-microcode
network-manager
network-manager-gnome
wpasupplicant
iw
pipewire
pipewire-pulse
wireplumber
alsa-utils
pavucontrol
bluez
blueman
v4l-utils
udisks2
gvfs
gvfs-backends
ntfs-3g
exfatprogs
dosfstools
mtp-tools
jmtpfs
arandr
brightnessctl
redshift
upower
acpi
tlp
cups
systemd-timesyncd
ca-certificates
ufw
numlockx
usbutils
libreoffice-writer
libreoffice-calc
libreoffice-impress
libreoffice-gtk3
atril
vlc
viewnior
galculator
flameshot
clipit
xarchiver
p7zip-full
unzip
fonts-noto-core
fonts-lohit-deva
fonts-dejavu-core
git
curl
wget
jq
python3
geany
zram-tools
preload
mesa-va-drivers
EOF

mkdir -p config/packages.chroot
if ls "${SCRIPT_DIR}/packages-offline"/*.deb >/dev/null 2>&1; then
  cp "${SCRIPT_DIR}/packages-offline"/*.deb config/packages.chroot/
  echo "[LA OS] Added offline browser/packages from packages-offline/."
elif [ "${BROWSER_CHOICE}" = "brave" ]; then
  if curl -fsSL https://brave-browser-apt-release.s3.brave.com/brave-browser-archive-keyring.gpg -o config/archives/brave.key.chroot; then
    echo "deb [arch=amd64] https://brave-browser-apt-release.s3.brave.com/ stable main" > config/archives/brave.list.chroot
    echo "brave-browser" >> config/package-lists/la-os-core.list.chroot
    echo "[LA OS] Brave Browser enabled via official repository."
  else
    echo "firefox-esr" >> config/package-lists/la-os-core.list.chroot
    echo "[LA OS] Brave key fetch failed; safely falling back to Firefox ESR."
  fi
else
  echo "firefox-esr" >> config/package-lists/la-os-core.list.chroot
  echo "[LA OS] Firefox ESR selected."
fi

INC="config/includes.chroot"
mkdir -p \
  "${INC}/usr/local/bin" \
  "${INC}/usr/share/la-os/themes" \
  "${INC}/usr/share/la-os/wallpapers" \
  "${INC}/usr/share/la-os/docs" \
  "${INC}/usr/share/applications" \
  "${INC}/etc/skel/.config/openbox" \
  "${INC}/etc/skel/.config/la-os" \
  "${INC}/etc/xdg" \
  "${INC}/etc/systemd/system"

cp -r "${SCRIPT_DIR}/assets/scripts/"* "${INC}/usr/local/bin/"
chmod +x "${INC}/usr/local/bin/"*
cp -r "${SCRIPT_DIR}/assets/themes/"* "${INC}/usr/share/la-os/themes/"
cp -r "${SCRIPT_DIR}/assets/wallpapers/"* "${INC}/usr/share/la-os/wallpapers/"
cp -r "${SCRIPT_DIR}/docs/"* "${INC}/usr/share/la-os/docs/"
cp -r "${SCRIPT_DIR}/assets/desktop/"*.desktop "${INC}/usr/share/applications/"
cp "${SCRIPT_DIR}/assets/configs/openbox/rc.xml" "${INC}/etc/skel/.config/openbox/rc.xml"
cp "${SCRIPT_DIR}/assets/configs/openbox/autostart" "${INC}/etc/skel/.config/openbox/autostart"
chmod +x "${INC}/etc/skel/.config/openbox/autostart"
cp "${SCRIPT_DIR}/assets/configs/picom.conf" "${INC}/etc/xdg/picom.conf"
echo "normal" > "${INC}/etc/skel/.config/la-os/active_theme"

cat << 'EOF' > "${INC}/etc/systemd/system/la-universal-boot.service"
[Unit]
Description=LA OS Universal Hardware Auto-Tuning (DDR3/DDR5 & HDD/SSD)
After=local-fs.target

[Service]
Type=oneshot
ExecStart=/usr/local/bin/la-universal-boot.sh
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
EOF

mkdir -p config/hooks/live
cat << 'EOF' > config/hooks/live/010-la-os-setup.hook.chroot
#!/bin/sh
set -e

cat << 'ZEOF' > /etc/default/zramswap
ALGO=zstd
PERCENT=60
PRIORITY=100
ZEOF

cat << 'SEOF' > /etc/sysctl.d/99-la-os-lite.conf
vm.swappiness=15
vm.vfs_cache_pressure=50
vm.dirty_background_ratio=5
vm.dirty_ratio=10
SEOF

cat << 'UEOF' > /etc/udev/rules.d/60-la-os-hdd.rules
ACTION=="add|change", KERNEL=="sd[a-z]", ATTR{queue/rotational}=="1", ATTR{queue/scheduler}="bfq"
UEOF

mkdir -p /etc/systemd/resolved.conf.d
cat << 'DEOF' > /etc/systemd/resolved.conf.d/adguard.conf
[Resolve]
DNS=94.140.14.15 94.140.15.16
DNSOverTLS=opportunistic
DEOF

systemctl enable zramswap.service 2>/dev/null || true
systemctl enable la-universal-boot.service 2>/dev/null || true
systemctl enable tlp.service 2>/dev/null || true
systemctl enable NetworkManager.service 2>/dev/null || true

ufw default deny incoming || true
ufw default allow outgoing || true
ufw --force enable || true

update-desktop-database /usr/share/applications 2>/dev/null || true
EOF
chmod +x config/hooks/live/010-la-os-setup.hook.chroot

cat << 'EOF' > config/hooks/live/020-safe-graphics.hook.binary
#!/bin/sh
set -e
if [ -f binary/boot/grub/grub.cfg ]; then
  cat << 'GEOF' >> binary/boot/grub/grub.cfg

menuentry "LA OS Live (Safe Graphics / Old GPU Fallback)" {
    linux /live/vmlinuz boot=live components nomodeset quiet
    initrd /live/initrd.img
}
GEOF
fi
EOF
chmod +x config/hooks/live/020-safe-graphics.hook.binary

echo "[LA OS] Starting lb build..."
sudo lb build

ISO_BUILT=$(ls live-image-*.iso *.iso 2>/dev/null | head -n1 || true)
if [ -z "${ISO_BUILT}" ]; then
  echo "[ERROR] ISO file was not generated."
  exit 1
fi

ISO_OUT="LA-OS-SAROTECH-v1.iso"
mv "${ISO_BUILT}" "${ISO_OUT}"
sha256sum "${ISO_OUT}" > "LA-OS-SAROTECH-v1.sha256"

echo "[LA OS] Build Complete: ${WORK_DIR}/${ISO_OUT}"
