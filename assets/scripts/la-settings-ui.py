#!/usr/bin/env python3
import subprocess
import gi

gi.require_version("Gtk", "3.0")
from gi.repository import Gtk


def run_bg(cmd):
    subprocess.Popen(cmd, shell=True)


def get_ram_summary():
    try:
        mem = {}
        with open("/proc/meminfo", "r", encoding="utf-8") as f:
            for line in f:
                k, v = line.split(":", 1)
                mem[k.strip()] = int(v.strip().split()[0])
        total = mem.get("MemTotal", 0) // 1024
        avail = mem.get("MemAvailable", 0) // 1024
        used = max(total - avail, 0)
        return f"RAM: {used} MB / {total} MB"
    except Exception:
        return "RAM: N/A"


class LASettingsWindow(Gtk.Window):
    def __init__(self):
        super().__init__(title="LA OS Settings — SAROTECH")
        self.set_default_size(640, 480)
        self.set_border_width(14)

        vbox = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=10)
        self.add(vbox)

        header = Gtk.Label()
        header.set_markup(
            f"<b><big>LA OS Control Center (SAROTECH)</big></b>\n<small>{get_ram_summary()} • Universal DDR3/DDR5 Engine</small>"
        )
        header.set_xalign(0)
        vbox.pack_start(header, False, False, 4)

        nb = Gtk.Notebook()
        vbox.pack_start(nb, True, True, 0)

        tab1 = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=10)
        tab1.set_border_width(12)
        tab1.pack_start(Gtk.Label(label="1. थीम चुनें (सिर्फ़ 2 हल्की और राउंडेड थीम):", xalign=0), False, False, 0)

        t_box = Gtk.Box(spacing=10)
        b_norm = Gtk.Button(label="Normal Color Mode (Default)")
        b_norm.connect("clicked", lambda *_: run_bg("/usr/local/bin/la-theme-switch.sh normal"))
        b_green = Gtk.Button(label="Teal Mint Green Mode")
        b_green.connect("clicked", lambda *_: run_bg("/usr/local/bin/la-theme-switch.sh green"))
        t_box.pack_start(b_norm, True, True, 0)
        t_box.pack_start(b_green, True, True, 0)
        tab1.pack_start(t_box, False, False, 0)

        tab1.pack_start(Gtk.Label(label="2. डिस्प्ले और विंडो मोड (Maximize / Wide / Portrait):", xalign=0), False, False, 4)
        w_box = Gtk.Box(spacing=8)
        for lbl, mode in [("Maximize", "max"), ("Wide 16:9", "wide"), ("Portrait", "portrait"), ("HDMI/Monitor", "arandr")]:
            btn = Gtk.Button(label=lbl)
            if mode == "arandr":
                btn.connect("clicked", lambda *_: run_bg("arandr"))
            else:
                btn.connect("clicked", lambda _, m=mode: run_bg(f"/usr/local/bin/la-window-mode.sh {m}"))
            w_box.pack_start(btn, True, True, 0)
        tab1.pack_start(w_box, False, False, 0)

        b_night = Gtk.Button(label="Night Light Toggle (Redshift 4200K)")
        b_night.connect("clicked", lambda *_: run_bg("pgrep -x redshift && pkill -x redshift || redshift -O 4200"))
        tab1.pack_start(b_night, False, False, 0)
        nb.append_page(tab1, Gtk.Label(label="Theme & Display"))

        tab2 = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=10)
        tab2.set_border_width(12)
        for lbl, cmd in [
            ("Wi-Fi & Network Connections", "nm-connection-editor"),
            ("Audio & Microphone (PipeWire)", "pavucontrol"),
            ("Bluetooth Devices (Earbuds / Speaker)", "blueman-manager"),
            ("Battery Guard / Power Saver Toggle", "/usr/local/bin/la-power-saver.sh toggle"),
            ("Safe Shell Reload (Freeze Recovery)", "/usr/local/bin/la-restart-shell.sh"),
        ]:
            btn = Gtk.Button(label=lbl)
            btn.connect("clicked", lambda _, c=cmd: run_bg(c))
            tab2.pack_start(btn, False, False, 0)
        nb.append_page(tab2, Gtk.Label(label="System & Hardware"))

        tab3 = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=10)
        tab3.set_border_width(12)
        tab3.pack_start(
            Gtk.Label(label="हॉरिज़ॉन्टल ऐप्स (.apk, .exe, .deb, .AppImage) और ऑन-डिमांड टूल्स:", xalign=0),
            False,
            False,
            0,
        )
        for lbl, cmd in [
            ("Install / Run File (.apk / .exe / .deb / .AppImage)", "/usr/local/bin/la-app-runner.sh"),
            ("Open LA Add-on Hub (Wine / Waydroid / Dev Tools)", "/usr/local/bin/la-addon-hub.py"),
            ("Sync Shared Folders (Downloads / Pictures / Documents)", "/usr/local/bin/la-bridge-mounts.sh"),
            ("Run Live Hardware & Compatibility Check", "/usr/local/bin/la-live-check.py"),
        ]:
            btn = Gtk.Button(label=lbl)
            btn.connect("clicked", lambda _, c=cmd: run_bg(c))
            tab3.pack_start(btn, False, False, 0)
        nb.append_page(tab3, Gtk.Label(label="Apps & Bridges"))

        tab4 = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8)
        tab4.set_border_width(12)
        info = Gtk.Label()
        info.set_xalign(0)
        info.set_markup(
            "<b>LA OS (LA-OS-SAROTECH v1.0)</b>\n"
            "Base: Debian 13 (Trixie) Universal Lite\n"
            "Hardware Target: 2GB DDR3 + HDD से DDR5 + SSD तक\n\n"
            "<b>मुख्य शॉर्टकट कीज़ (Conflict-Free Super Key):</b>\n"
            "• <b>Super + Space</b> : Unified App Drawer (Rofi)\n"
            "• <b>Super + E</b> : File Manager (PCManFM)\n"
            "• <b>Super + Enter</b> : Terminal\n"
            "• <b>Super + Up / Down / P</b> : Maximize / Wide / Portrait\n"
            "• <b>Super + Left / Right</b> : Split Tile Left / Right\n"
            "• <b>Super + Shift + R</b> : Safe Reload Shell"
        )
        tab4.pack_start(info, False, False, 0)
        nb.append_page(tab4, Gtk.Label(label="Shortcuts & About"))


if __name__ == "__main__":
    win = LASettingsWindow()
    win.connect("destroy", Gtk.main_quit)
    win.show_all()
    Gtk.main()
