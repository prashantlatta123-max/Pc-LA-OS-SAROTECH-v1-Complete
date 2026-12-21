#!/usr/bin/env python3
import subprocess
import gi

gi.require_version("Gtk", "3.0")
from gi.repository import Gtk


def run_in_term(title, cmd):
    inner = f'{cmd}; echo; read -p "Done. Press Enter to close..."'
    subprocess.Popen(["lxterminal", "-t", title, "-e", "bash", "-c", inner])


class AddonHubWin(Gtk.Window):
    def __init__(self):
        super().__init__(title="LA OS Add-on Hub — On-Demand Bridges & Packs")
        self.set_default_size(560, 400)
        self.set_border_width(14)

        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=10)
        self.add(box)

        lbl = Gtk.Label()
        lbl.set_markup(
            "<b><big>LA OS Add-on Hub (Zero Bloatware)</big></b>\n"
            "<small>जो ज़रूरत हो सिर्फ़ वही एक क्लिक में जोड़ें</small>"
        )
        lbl.set_xalign(0)
        box.pack_start(lbl, False, False, 4)

        items = [
            (
                "Windows Bridge (Wine) — .exe / .msi ऐप्स चलाने के लिए",
                "Install Windows Bridge",
                "sudo dpkg --add-architecture i386 && sudo apt-get update && sudo apt-get install -y wine",
            ),
            (
                "Android Bridge (Waydroid) — .apk ऐप्स चलाने के लिए (4GB+ RAM अनुशंसित)",
                "Install Android Bridge",
                "sudo apt-get update && sudo apt-get install -y curl ca-certificates && curl -s https://repo.waydro.id | sudo bash && sudo apt-get install -y waydroid && sudo waydroid init",
            ),
            (
                "Open-Source Flatpak Store (Flathub) — अतिरिक्त FOSS ऐप्स के लिए",
                "Enable Flathub",
                "sudo apt-get update && sudo apt-get install -y flatpak && flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo",
            ),
            (
                "Developer Extended Pack (Build-Essential, GCC, CMake, pkg-config)",
                "Install Dev Pack",
                "sudo apt-get update && sudo apt-get install -y build-essential cmake pkg-config",
            ),
            (
                "System Cache Cleanup — पुरानी APT/Thumbnail कैश साफ़ कर डिस्क खाली करें",
                "Clean Cache",
                "sudo apt-get autoremove -y && sudo apt-get clean && rm -rf ~/.cache/thumbnails/*",
            ),
        ]

        for desc, title, cmd in items:
            row = Gtk.Box(spacing=10)
            l = Gtk.Label(label=desc, xalign=0)
            l.set_line_wrap(True)
            b = Gtk.Button(label=title)
            b.connect("clicked", lambda _, t=title, c=cmd: run_in_term(t, c))
            row.pack_start(l, True, True, 0)
            row.pack_start(b, False, False, 0)
            box.pack_start(row, False, False, 2)


if __name__ == "__main__":
    w = AddonHubWin()
    w.connect("destroy", Gtk.main_quit)
    w.show_all()
    Gtk.main()
