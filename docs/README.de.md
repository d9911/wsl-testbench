<div align="center">

<img src="img/icon.svg" width="120" alt="">

# WSL Testbench

**Jede Linux-Anwendung unter Windows starten, mit einem echten USB-Gerät**

🌐 [English](../README.md) · [Español](README.es.md) · **Deutsch** · [Français](README.fr.md) · [简体中文](README.zh.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Русский](README.ru.md)

<img alt="PowerShell" src="https://img.shields.io/badge/PowerShell-2D5FA8?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNNCA1bDcgNy03IDdNMTMgMTloNyIvPjwvc3ZnPg%3D%3D&amp;logoColor=white"> <img alt="Bash" src="https://img.shields.io/badge/Bash-2E7D4F?style=for-the-badge&amp;logo=gnubash&amp;logoColor=white"> <img alt="WSL 2" src="https://img.shields.io/badge/WSL%202-0D3B45?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMyA1aDE4djEzSDN6TTMgOWgxOE03IDEzbDIgMS41MDAtMiAxLjUwMCIvPjwvc3ZnPg%3D%3D&amp;logoColor=white"> <img alt="usbipd-win" src="https://img.shields.io/badge/usbipd--win-B8560F?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMTIgMjFWNE05IDdsMy00IDMgNE0xMiAxN2wtNS0zdi0zTTEyIDE0bDUtM1Y4Ii8%2BPC9zdmc%2B&amp;logoColor=white"> <img alt="OverlayFS" src="https://img.shields.io/badge/OverlayFS-7A3B8F?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMTIgM2w5IDUtOSA1LTktNXpNMyAxM2w5IDUgOS01Ii8%2BPC9zdmc%2B&amp;logoColor=white"> <img alt="Wayland + X11" src="https://img.shields.io/badge/Wayland%20%2B%20X11-8A6100?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMyA0aDE4djEySDN6TTggMjFoOE0xMiAxNnY1Ii8%2BPC9zdmc%2B&amp;logoColor=white"> <img alt="JSON" src="https://img.shields.io/badge/JSON-4B5563?style=for-the-badge&amp;logo=json&amp;logoColor=white">

<img src="img/demo.gif" width="760" alt="Aus PowerShell öffnet sich ein Ordner mit fünf Paketen, PiStream startet aus dem .rpm, danach bekommt HallJoy eine USB-Tastatur und gibt sie zurück">

</div>

Du baust auf einem Windows-Rechner für Linux und willst sehen, dass es läuft, bevor es jemand benutzt. Zieh die Datei auf `command\Start.cmd`: Testbench öffnet sie in WSL, verbindet das gewählte USB-Gerät, sichert die Protokolle und meldet `PASS` oder `FAIL`.

## ✨ Was es kann

<table>
<tr>
<td width="33%" valign="top"><h3>📦 Startet Pakete</h3>AppImage, DEB, RPM, Arch-Pakete und Archive laufen ohne Installation</td>
<td width="33%" valign="top"><h3>🔌 Verbindet USB</h3>Tastatur, Platine oder serieller Adapter wechseln zu Linux und kommen zurück, wenn du das Fenster schließt</td>
<td width="33%" valign="top"><h3>🔑 Öffnet den Zugriff</h3>nur das gewählte Gerät wird für deinen Linux-Benutzer freigegeben, Datenträger bleiben gesperrt</td>
</tr>
<tr>
<td width="33%" valign="top"><h3>📁 Versteht Projekte</h3>gib eine Datei, einen Ordner oder ein Projekt mit eigenen Einstellungen an, mit vollem oder relativem Pfad</td>
<td width="33%" valign="top"><h3>🧪 Testet allein</h3><code>-Smoke 15</code> prüft, ob die Anwendung 15 Sekunden durchhält, und liefert einen Exit-Code</td>
<td width="33%" valign="top"><h3>📝 Hält alles fest</h3>Ausgabe, Protokolle und Ergebnis jedes Laufs liegen in einem eigenen Ordner</td>
</tr>
</table>

## 🚀 Start

[**ZIP herunterladen**](https://github.com/d9911/wsl-testbench/releases/latest/download/wsl-testbench.zip) und entpacken. Testbench selbst muss nicht installiert werden.

Du brauchst Windows 11. Der zweite Befehl ist nur für USB-Geräte nötig:

```powershell
wsl --install
winget install --exact dorssel.usbipd-win
```

Zieh eine Datei oder einen Ordner auf `command\Start.cmd`, öffne es und wähle aus, oder nutze ein Terminal:

```powershell
.\command\Start.cmd C:\Downloads\Tool-x86_64.AppImage   # voller Pfad
.\command\Start.cmd ..\my-project                        # neuestes Paket in einem Ordner
.\command\Start.cmd ..\my-project\build\tool.deb        # relativer Pfad
.\command\Start.cmd .\tool.rpm -Usb 3151:5030           # mit einem USB-Gerät
.\command\Start.cmd -Command "glxgears" -NoUsb          # ein Befehl in WSL
.\command\Start.cmd ..\my-project\build -All -NoUsb     # alle Pakete eines Ordners, eine Tabelle
.\command\Start.cmd .\htop.deb -Terminal               # eine Konsolenanwendung
```

Relative Pfade beginnen im aktuellen Ordner. Enthält ein Ordner mehrere Pakete, zeigt Testbench sie an, das neueste zuerst.

Etwas startet nicht? `.\command\Start.cmd -Check` prüft WSL, Fenster, Netzwerk und usbipd und sagt, was zu tun ist. Alle Optionen: `-Help` oder [OPTIONS.md](OPTIONS.md) (Englisch).

## 📦 Dateiformate

| Datei | Was passiert |
| --- | --- |
| 📀 `.AppImage` | Läuft direkt. Fehlt FUSE oder libfuse2, wird sie vorher entpackt |
| 🟣 `.deb` | Läuft ohne Installation. Testbench nennt fehlende Pakete und bietet an, sie zu installieren |
| 🎩 `.rpm` | Läuft ohne Installation. Testbench nennt fehlende Pakete und bietet an, sie zu installieren |
| 🏔️ `.pkg.tar.zst` | Läuft ohne Installation. Testbench nennt fehlende Pakete und bietet an, sie zu installieren |
| 🗜️ `.tar.gz` `.tar.xz` `.zip` | Wird entpackt; gestartet wird das Programm aus der `.desktop`-Datei oder das mit dem Namen des Archivs |
| ⚙️ Programm oder Skript | Läuft direkt |

Snap und Flatpak brauchen eigene Dienste und werden nicht unterstützt. Enthält ein Paket mehrere Programme, wähle eines mit `-Entry usr/bin/tool`.

## 📸 Echte Anwendungen

<table>
<tr>
<td width="50%" valign="top"><img src="img/pistream.png" alt="PiStream · .rpm"><br><b>PiStream · .rpm</b></td>
<td width="50%" valign="top"><img src="img/keyscribe.png" alt="KeyScribe · .deb"><br><b>KeyScribe · .deb</b></td>
</tr>
</table>

[PiStream](https://github.com/d9911/PiStream) berechnet Stellen von π, [KeyScribe](https://github.com/d9911/KeyScribe) tippt Text mit echten Tastendrücken. Testbench hat alle fünf Linux-Pakete von PiStream und das DEB von KeyScribe ohne Installation gestartet. Die Bilder entstanden unter Ubuntu 24.04 mit einem Ersatz für `wsl.exe`. HallJoy wurde unter Windows 11 mit einer echten USB-Tastatur geprüft.

## 🧠 So funktioniert es

```mermaid
flowchart LR
  A["Linux-Datei"] --> B["Nach WSL kopieren"] --> C["Zugriff öffnen"] --> D["Anwendung starten"] --> E["Protokolle und Ergebnis"]
  U["USB-Gerät"] -- "usbipd" --> C
  D -. "kehrt beim Schließen zurück" .-> U
  classDef file fill:#ffc145,stroke:#0d3b45,color:#0d3b45
  classDef step fill:#0d3b45,stroke:#ffc145,color:#ffffff
  classDef usb fill:#ff8a3d,stroke:#0d3b45,color:#0d3b45
  classDef done fill:#17a673,stroke:#0d3b45,color:#ffffff
  class A file
  class B,C,D step
  class U usb
  class E done
```

Das Paket wird nicht installiert. Seine Dateien werden mit OverlayFS über `/usr`, `/opt` und `/etc` gelegt, und nur das getestete Programm sieht sie dort. Ein verborgener Helfer wartet auf das Schließen des Fensters. So kehrt das USB-Gerät auch dann zurück, wenn du die Konsole mit dem X schließt.

## 📈 Ein echter Tastendruck

<picture>
<source media="(prefers-color-scheme: dark)" srcset="img/press-dark.svg">
<img src="img/press-light.svg" width="760" alt="Tastenweg und Stick-Position über 200 ms">
</picture>

🔵 ● wie weit die Taste gedrückt ist 🟠 ■ wie weit sich der Gamepad-Stick bewegt

Ein Druck auf einer Hall-Effekt-Tastatur, in WSL gelesen von [HallJoy](https://github.com/PashOK7/HallJoy), das Tasten in ein Gamepad verwandelt. Die Punkte stammen aus dessen Protokoll. In dieser Sitzung erhielt das virtuelle Gamepad 1.769 Meldungen, keine davon verspätet, und ein Messwert kam nach höchstens 335 µs an. Das ist die Zeit innerhalb von Linux, ohne den Weg über USB und Windows.

## 🧩 Einstellungen für dein Projekt

Leg `testbench.json` in den Projektordner und starte `.\command\Start.cmd ..\my-project`. Die Pfade darin beginnen in diesem Ordner, `*` nimmt die neueste Datei. Testbench zeigt diese Einstellungen und fragt, bevor es sie verwendet. Alle Schlüssel: [testbench.schema.json](../app/profiles/testbench.schema.json).

```json
{
  "app": "build/*.AppImage",
  "report": ["--version"],
  "usb": ["3151:5030"],
  "access": ["/dev/uinput"],
  "logs": ["~/.config/tool/*.log"]
}
```

| Schlüssel | Bedeutung | Beispiel |
| --- | --- | --- |
| `app` | Linux-Datei | `"build/*.AppImage"` |
| `command` | Befehl in WSL statt einer Datei | `"glxgears"` |
| `args` | Argumente der Anwendung | `["--debug"]` |
| `entry` | Programm in einem Paket mit mehreren Programmen | `"usr/bin/tool"` |
| `report` | Argumente für einen kurzen Lauf vor dem Start | `["--version"]` |
| `usb` | vorgeschlagene USB-Geräte, VID:PID | `["3151:5030"]` |
| `access` | weitere Geräte, die freigegeben werden | `["/dev/uinput"]` |
| `modules` | Kernelmodule, die geladen werden | `["uinput"]` |
| `packages` | Pakete, die apt installiert | `["libgtk-3-0"]` |
| `logs` | Dateien, die danach eingesammelt werden | `["~/.config/tool/*.log"]` |
| `terminal` | `true` für eine Konsolenanwendung, die Fragen stellt | `true` |

Einstellungen nur für deinen Rechner gehören nach `app\profiles\local\name.json` und starten mit `.\command\Start.cmd name`. Dieser Ordner landet nicht in Git. Vollständiges Beispiel: [app/profiles/halljoy.json](../app/profiles/halljoy.json).

## ✅ Automatische Prüfung

```powershell
$env:WSL_TESTBENCH_NO_PAUSE = 1
.\command\Start.cmd ..\my-project\build\Tool.AppImage -NoUsb -Smoke 15 -Yes
```

Der Exit-Code ist 0 bei Erfolg und 1 bei einem Fehler. `-Yes` stimmt allen Fragen zu, auch Änderungen an den WSL-Einstellungen und der Installation von Paketen. Nenne mehrere Dateien oder ergänze `-All` für einen Ordner: Am Ende zeigt eine Tabelle, welche bestanden haben. `result.json` im Ordner des Laufs enthält dieselben Angaben für Skripte. `-Picture` speichert das Fenster und vergleicht es mit dem letzten Lauf. Speicher, Prozessorzeit, Netzwerkadressen und geschriebene Dateien werden bei jedem Lauf festgehalten.

`-Inspect` untersucht ein Paket, ohne es zu starten: Menüeintrag, Symbol, Lizenz, Rechte, nötige Bibliotheken und Distributionen. `-InstallTest` installiert und entfernt es in einer Wegwerfkopie deines Linux und zeigt, was übrig bleibt.

## 🔒 Was sich auf deinem Rechner ändert

- **WSL-Einstellungen, nach Rückfrage.** `guiApplications=true`, wenn Linux-Fenster ausgeschaltet sind, und `networkingMode=mirrored`, wenn eine Firewall usbipd blockiert. Die alte `.wslconfig` bleibt daneben erhalten.
- **Pakete in deinem Linux, nach Rückfrage,** wenn sie einem Paket fehlen. Ein Entpacker wie `rpm2cpio` wird ohne Rückfrage installiert.
- **USB-Freigabe.** Windows verlangt einmal pro Gerät Administratorrechte. Rückgängig machen: `usbipd unbind --busid <id>`.

## 💡 Gut zu wissen

- ⌨️ Solange ein USB-Gerät in Linux ist, funktioniert es in Windows nicht. Ist es deine einzige Tastatur, schließ die Anwendung mit der Maus. Auch `command\ReturnUsb.cmd` oder ein Neuanschließen des Kabels bringt es zurück.
- 🛡️ Das ist keine Sandbox. Die Anwendung kann über `/mnt` deine Windows-Laufwerke lesen. Starte nur Dateien, denen du vertraust.
- 🖥️ WSL hat keinen vollständigen Desktop, kein Tray und nicht die üblichen Grafiktreiber, und USB läuft über ein virtuelles Netz. Miss hier keine Latenz.
- 🔁 Startet der WSL-Bildschirm selbst neu, meldet Testbench das und startet die Anwendung noch einmal.
- 🌐 Hat Linux keinen Internetzugang, etwa wegen einer Firewall oder eines VPN, bietet Testbench an, fehlende Pakete über Windows herunterzuladen.
- 🧹 Ergebnisse und Kopien der Pakete bleiben, bis du sie löschst: `command\Clean.cmd` zeigt ihre Größe und fragt vorher.
- 🔏 Protokolle können private Daten enthalten. Lies sie, bevor du sie weitergibst.
- 🌍 Meldungen gibt es in den acht Sprachen dieses Textes.

## 🛠️ Technologien

| Technologie | Aufgabe | Wo |
| --- | --- | --- |
| <img alt="PowerShell" src="https://img.shields.io/badge/PowerShell-2D5FA8?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNNCA1bDcgNy03IDdNMTMgMTloNyIvPjwvc3ZnPg%3D%3D&amp;logoColor=white"> | Menüs, USB, WSL-Einstellungen; die in Windows enthaltene Version genügt | [app/windows/testbench.ps1](../app/windows/testbench.ps1) |
| <img alt="Bash" src="https://img.shields.io/badge/Bash-2E7D4F?style=for-the-badge&amp;logo=gnubash&amp;logoColor=white"> | entpackt und startet die Anwendung, sammelt Protokolle | [app/linux/testbench.sh](../app/linux/testbench.sh) |
| <img alt="WSL 2" src="https://img.shields.io/badge/WSL%202-0D3B45?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMyA1aDE4djEzSDN6TTMgOWgxOE03IDEzbDIgMS41MDAtMiAxLjUwMCIvPjwvc3ZnPg%3D%3D&amp;logoColor=white"> | Linux mit echtem Kernel und Fenstern in Windows | [app/windows/testbench.ps1](../app/windows/testbench.ps1) |
| <img alt="usbipd-win" src="https://img.shields.io/badge/usbipd--win-B8560F?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMTIgMjFWNE05IDdsMy00IDMgNE0xMiAxN2wtNS0zdi0zTTEyIDE0bDUtM1Y4Ii8%2BPC9zdmc%2B&amp;logoColor=white"> | gibt ein USB-Gerät von Windows an Linux weiter | [app/windows/testbench.ps1](../app/windows/testbench.ps1) |
| <img alt="OverlayFS" src="https://img.shields.io/badge/OverlayFS-7A3B8F?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMTIgM2w5IDUtOSA1LTktNXpNMyAxM2w5IDUgOS01Ii8%2BPC9zdmc%2B&amp;logoColor=white"> | zeigt Paketdateien nur einem Programm, ohne sie zu installieren | [app/linux/overlay.sh](../app/linux/overlay.sh) |
| <img alt="JSON" src="https://img.shields.io/badge/JSON-4B5563?style=for-the-badge&amp;logo=json&amp;logoColor=white"> | Einstellungen für Anwendungen und Projekte | [app/profiles/halljoy.json](../app/profiles/halljoy.json) |

## 🗂️ Aufbau

| Wo | Aufgabe |
| --- | --- |
| [command](../command) | starten, USB-Geräte zurückholen, aufräumen, packen, prüfen |
| [app/windows](../app/windows) | der Windows-Teil: Menüs, USB, WSL-Einstellungen |
| [app/linux](../app/linux) | der Linux-Teil: Entpacken, Zugriff, Protokolle |
| [app/profiles](../app/profiles) | Einstellungen für Anwendungen |
| [docs](../docs) | dieser Text in anderen Sprachen, Bilder |
| [tools](../tools) | Packen und 79 Prüfungen |
| `build` | Ergebnisse der Läufe und das ZIP, nicht in Git |
| [Makefile](../Makefile) | kurze Namen für die Befehle: `make help` |

`sh command/Check.command` läuft unter Linux mit Ersatzprogrammen für `wsl.exe` und `usbipd`. Nötig sind PowerShell 7, Python 3 und `dpkg-deb`, aber keine USB-Geräte.

## 👤 Autor und Lizenz

© 2026–2027 Denis Gutsuliak ([d9911.org](https://d9911.org/)). [MIT](../LICENSE).
