#!/usr/bin/env python3
import os
import shutil
import subprocess
import gi

gi.require_version("Gtk", "3.0")
from gi.repository import Gtk


def check_cmd(cmd):
    try:
        return subprocess.check_output(cmd, shell=True, stderr=subprocess.DEVNULL, text=True).strip()
    except Exception:
        return ""


def get_ram_status():
    try:
        mem = {}
        with open("/proc/meminfo", "r", encoding="utf-8") as f:
            for line in f:
                k, v = line.split(":", 1)
                mem[k.strip()] = int(v.strip().split()[0])
        total = mem.get("MemTotal", 0) // 1024
        avail = mem.get("MemAvailable", 0) // 1024
        used = max(total - avail, 0)
        return f"{used} MB used / {total} MB total"
    except Exception:
        return "N/A"


def build_report():
    ram = get_ram_status()
    zram = check_cmd("swapon --show=NAME,SIZE --noheadings | grep zram") or "Not active yet"
    wifi = check_cmd("nmcli -t -f DEVICE,STATE device | grep wifi") or "No Wi-Fi detected"
    audio = "PipeWire Active" if check_cmd("pgrep -x pipewire") else "PipeWire Stopped"
    batt = check_cmd("acpi -b") or "AC Power / No Battery"
    binder = (
        "Supported (Ready for Waydroid)"
        if (os.path.exists("/dev/binderfs") or os.path.exists("/dev/binder"))
        else "Kernel module needed on demand"
    )
    wine_ok = "Installed" if shutil.which("wine") else "Not installed (0 MB - On Demand)"
    waydroid_ok = "Installed" if shutil.which("waydroid") else "Not installed (0 MB - On Demand)"

    return "\n".join([
        f"RAM Status        : {ram}",
        f"ZRAM Swap         : {zram}",
        f"Wi-Fi Hardware    : {wifi}",
        f"Audio Engine      : {audio}",
        f"Battery / Power   : {batt}",
        f"Windows (Wine)    : {wine_ok}",
        f"Android (Waydroid): {waydroid_ok}",
        f"Android BinderFS  : {binder}",
    ])


class LiveCheckWin(Gtk.Window):
    def __init__(self):
        super().__init__(title="LA OS — Live Hardware Test Checklist")
        self.set_default_size(520, 360)
        self.set_border_width(14)

        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=10)
        self.add(box)

        title = Gtk.Label()
        title.set_markup(
            "<b><big>Live Hardware &amp; Compatibility Check</big></b>\n"
            "<small>इंस्टॉल करने से पहले Wi-Fi, ऑडियो, RAM और बैटरी जांचें</small>"
        )
        title.set_xalign(0)
        box.pack_start(title, False, False, 0)

        self.tv = Gtk.TextView()
        self.tv.set_editable(False)
        self.tv.set_monospace(True)
        self.tv.get_buffer().set_text(build_report())
        box.pack_start(self.tv, True, True, 0)

        btn_box = Gtk.Box(spacing=10)
        b_ref = Gtk.Button(label="Refresh Check")
        b_ref.connect("clicked", lambda *_: self.tv.get_buffer().set_text(build_report()))
        b_snd = Gtk.Button(label="Test Speaker Sound")
        b_snd.connect("clicked", lambda *_: subprocess.Popen(["speaker-test", "-t", "wav", "-c", "2", "-l", "1"]))
        btn_box.pack_start(b_ref, True, True, 0)
        btn_box.pack_start(b_snd, True, True, 0)
        box.pack_start(btn_box, False, False, 0)


if __name__ == "__main__":
    w = LiveCheckWin()
    w.connect("destroy", Gtk.main_quit)
    w.show_all()
    Gtk.main()
