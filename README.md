<div align="center">

<img src="docs/img/icon.svg" width="120" alt="">

# WSL Testbench

**Run any Linux application on Windows and give it a real USB device**

🌐 **English** · [Español](docs/README.es.md) · [Deutsch](docs/README.de.md) · [Français](docs/README.fr.md) · [简体中文](docs/README.zh.md) · [日本語](docs/README.ja.md) · [한국어](docs/README.ko.md) · [Русский](docs/README.ru.md)

<img alt="PowerShell" src="https://img.shields.io/badge/PowerShell-2D5FA8?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNNCA1bDcgNy03IDdNMTMgMTloNyIvPjwvc3ZnPg%3D%3D&amp;logoColor=white"> <img alt="Bash" src="https://img.shields.io/badge/Bash-2E7D4F?style=for-the-badge&amp;logo=gnubash&amp;logoColor=white"> <img alt="WSL 2" src="https://img.shields.io/badge/WSL%202-0D3B45?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMyA1aDE4djEzSDN6TTMgOWgxOE03IDEzbDIgMS41MDAtMiAxLjUwMCIvPjwvc3ZnPg%3D%3D&amp;logoColor=white"> <img alt="usbipd-win" src="https://img.shields.io/badge/usbipd--win-B8560F?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMTIgMjFWNE05IDdsMy00IDMgNE0xMiAxN2wtNS0zdi0zTTEyIDE0bDUtM1Y4Ii8%2BPC9zdmc%2B&amp;logoColor=white"> <img alt="OverlayFS" src="https://img.shields.io/badge/OverlayFS-7A3B8F?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMTIgM2w5IDUtOSA1LTktNXpNMyAxM2w5IDUgOS01Ii8%2BPC9zdmc%2B&amp;logoColor=white"> <img alt="Wayland + X11" src="https://img.shields.io/badge/Wayland%20%2B%20X11-8A6100?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMyA0aDE4djEySDN6TTggMjFoOE0xMiAxNnY1Ii8%2BPC9zdmc%2B&amp;logoColor=white"> <img alt="JSON" src="https://img.shields.io/badge/JSON-4B5563?style=for-the-badge&amp;logo=json&amp;logoColor=white">

<img src="docs/img/demo.gif" width="760" alt="A folder with five packages opens from PowerShell, PiStream starts from its .rpm, then HallJoy gets a USB keyboard and gives it back">

</div>

You build for Linux on a Windows computer and want to see the result work before a user does. Drop the file on `command\Start.cmd`: Testbench opens it in WSL, connects the USB device you choose, saves the logs and says `PASS` or `FAIL`.

## ✨ What it can do

<table>
<tr>
<td width="33%" valign="top"><h3>📦 Runs packages</h3>AppImage, DEB, RPM, Arch packages and archives start without being installed</td>
<td width="33%" valign="top"><h3>🔌 Connects USB</h3>a keyboard, a board or a serial adapter goes to Linux and comes back when you close the window</td>
<td width="33%" valign="top"><h3>🔑 Opens access</h3>only the chosen device becomes available to your Linux user, disks stay closed</td>
</tr>
<tr>
<td width="33%" valign="top"><h3>📁 Understands projects</h3>give it a file, a folder or a project with its own settings, by full or relative path</td>
<td width="33%" valign="top"><h3>🧪 Tests by itself</h3><code>-Smoke 15</code> checks that the application survives 15 seconds and returns an exit code</td>
<td width="33%" valign="top"><h3>📝 Keeps evidence</h3>output, logs and the result of every run are in their own folder</td>
</tr>
</table>

## 🚀 Start

[**Download the ZIP**](https://github.com/d9911/wsl-testbench/releases/latest/download/wsl-testbench.zip) and unpack it. Testbench itself needs no installation.

You need Windows 11. The second command is only for USB devices:

```powershell
wsl --install
winget install --exact dorssel.usbipd-win
```

Drop a file or a folder on `command\Start.cmd`, open it and choose, or use a terminal:

```powershell
.\command\Start.cmd C:\Downloads\Tool-x86_64.AppImage   # full path
.\command\Start.cmd ..\my-project                        # newest package in a folder
.\command\Start.cmd ..\my-project\build\tool.deb        # relative path
.\command\Start.cmd .\tool.rpm -Usb 3151:5030           # with a USB device
.\command\Start.cmd -Command "glxgears" -NoUsb          # a command inside WSL
.\command\Start.cmd ..\my-project\build -All -NoUsb     # every package of a folder, one table
.\command\Start.cmd .\htop.deb -Terminal               # a console application
```

Relative paths start at your current folder. If a folder has several packages, Testbench shows them with the newest first.

Something does not start? `.\command\Start.cmd -Check` looks at WSL, windows, network and usbipd and says what to fix. All options: `-Help` or [OPTIONS.md](docs/OPTIONS.md).

## 📦 File formats

| File | What happens |
| --- | --- |
| 📀 `.AppImage` | Runs as it is. If FUSE or libfuse2 is missing, it is unpacked first |
| 🟣 `.deb` | Runs without installation. Testbench lists the packages it lacks and offers to install them |
| 🎩 `.rpm` | Runs without installation. Testbench lists the packages it lacks and offers to install them |
| 🏔️ `.pkg.tar.zst` | Runs without installation. Testbench lists the packages it lacks and offers to install them |
| 🗜️ `.tar.gz` `.tar.xz` `.zip` | Unpacks and starts the program from the `.desktop` file, or the one named like the archive |
| ⚙️ Program or script | Runs as it is |

Snap and Flatpak need their own services and are not supported. If a package has several programs, choose one with `-Entry usr/bin/tool`.

## 📸 Real applications

<table>
<tr>
<td width="50%" valign="top"><img src="docs/img/pistream.png" alt="PiStream · .rpm"><br><b>PiStream · .rpm</b></td>
<td width="50%" valign="top"><img src="docs/img/keyscribe.png" alt="KeyScribe · .deb"><br><b>KeyScribe · .deb</b></td>
</tr>
</table>

[PiStream](https://github.com/d9911/PiStream) computes digits of π, [KeyScribe](https://github.com/d9911/KeyScribe) types text with real key presses. Testbench started all five Linux packages of PiStream and the DEB of KeyScribe without installing them. The pictures were taken on Ubuntu 24.04 with a stand-in for `wsl.exe`. HallJoy was checked on Windows 11 with a real USB keyboard.

## 🧠 How it works

```mermaid
flowchart LR
  A["Linux file"] --> B["Copy to WSL"] --> C["Open access"] --> D["Run the app"] --> E["Logs and result"]
  U["USB device"] -- "usbipd" --> C
  D -. "returns after closing" .-> U
  classDef file fill:#ffc145,stroke:#0d3b45,color:#0d3b45
  classDef step fill:#0d3b45,stroke:#ffc145,color:#ffffff
  classDef usb fill:#ff8a3d,stroke:#0d3b45,color:#0d3b45
  classDef done fill:#17a673,stroke:#0d3b45,color:#ffffff
  class A file
  class B,C,D step
  class U usb
  class E done
```

A package is not installed. Its files are laid over `/usr`, `/opt` and `/etc` with OverlayFS, and only the tested program sees them there. A hidden helper waits for the window to close, so the USB device returns even if you close the console with the X button.

## 📈 A real key press

<picture>
<source media="(prefers-color-scheme: dark)" srcset="docs/img/press-dark.svg">
<img src="docs/img/press-light.svg" width="760" alt="Key travel and stick position during 200 ms">
</picture>

🔵 ● how far the key is pressed 🟠 ■ how far the gamepad stick moves

One press of a Hall effect keyboard, read inside WSL by [HallJoy](https://github.com/PashOK7/HallJoy), which turns keys into a gamepad. The points come from its log. In that session the virtual gamepad received 1,769 reports, none of them late, and a reading reached it in 335 µs at most. This is the time inside Linux: the way through USB and Windows is not included.

## 🧩 Settings for your project

Put `testbench.json` in the project folder and run `.\command\Start.cmd ..\my-project`. Paths in it start at that folder, and `*` picks the newest file. Testbench shows these settings and asks before it runs them. All keys: [testbench.schema.json](app/profiles/testbench.schema.json).

```json
{
  "app": "build/*.AppImage",
  "report": ["--version"],
  "usb": ["3151:5030"],
  "access": ["/dev/uinput"],
  "logs": ["~/.config/tool/*.log"]
}
```

| Key | Meaning | Example |
| --- | --- | --- |
| `app` | Linux file | `"build/*.AppImage"` |
| `command` | command inside WSL instead of a file | `"glxgears"` |
| `args` | arguments of the application | `["--debug"]` |
| `entry` | program inside a package that has several | `"usr/bin/tool"` |
| `report` | arguments of a short run before the start | `["--version"]` |
| `usb` | USB devices to suggest, VID:PID | `["3151:5030"]` |
| `access` | more device nodes to open | `["/dev/uinput"]` |
| `modules` | kernel modules to load | `["uinput"]` |
| `packages` | packages to install with apt | `["libgtk-3-0"]` |
| `logs` | files to collect after the run | `["~/.config/tool/*.log"]` |
| `terminal` | `true` for a console application that asks questions | `true` |

Settings that belong only to your computer go to `app\profiles\local\name.json` and start with `.\command\Start.cmd name`. That folder is not in Git. Full example: [app/profiles/halljoy.json](app/profiles/halljoy.json).

## ✅ Automatic check

```powershell
$env:WSL_TESTBENCH_NO_PAUSE = 1
.\command\Start.cmd ..\my-project\build\Tool.AppImage -NoUsb -Smoke 15 -Yes
```

The exit code is 0 for a pass and 1 for a failure. `-Yes` agrees to every question, including changes in the WSL settings and installing packages. Name several files or add `-All` for a folder: a table at the end shows which of them passed. `result.json` in the folder of the run has the same facts for scripts. `-Picture` saves the window and compares it with the last run. Memory, processor time, network addresses and written files are recorded in every run.

`-Inspect` looks into a package without starting it: menu entry, icon, licence, rights, needed libraries and distributions. `-InstallTest` installs and removes it in a throw-away copy of your Linux and shows what is left.

## 🔒 What it changes on your computer

- **WSL settings, after a question.** `guiApplications=true` if Linux windows are off, `networkingMode=mirrored` if a firewall blocks usbipd. The old `.wslconfig` is kept next to the new one.
- **Packages in your Linux, after a question,** when a package lacks them. An unpacker such as `rpm2cpio` is installed without a question.
- **USB sharing.** Windows asks for administrator rights once per device. To undo it: `usbipd unbind --busid <id>`.

## 💡 Good to know

- ⌨️ While a USB device is in Linux, it does not work in Windows. If it is your only keyboard, close the application with the mouse. `command\ReturnUsb.cmd` or reconnecting the cable also brings it back.
- 🛡️ This is not a sandbox. The application can read your Windows drives through `/mnt`, so run only files you trust.
- 🖥️ WSL has no full desktop, tray or usual GPU drivers, and USB travels over a virtual network. Do not measure latency here.
- 🔁 If the WSL screen itself restarts, Testbench says so and starts the application once more.
- 🌐 If Linux has no internet access, for example because of a firewall or a VPN, Testbench offers to download the missing packages through Windows.
- 🧹 Results and copies of packages stay until you delete them: `command\Clean.cmd` shows their size and asks first.
- 🔏 Logs can contain private data. Read them before you share them.
- 🌍 Messages are in the eight languages of this text.

## 🛠️ Technologies

| Technology | What it does here | Where |
| --- | --- | --- |
| <img alt="PowerShell" src="https://img.shields.io/badge/PowerShell-2D5FA8?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNNCA1bDcgNy03IDdNMTMgMTloNyIvPjwvc3ZnPg%3D%3D&amp;logoColor=white"> | menus, USB, WSL settings; works with the version built into Windows | [app/windows/testbench.ps1](app/windows/testbench.ps1) |
| <img alt="Bash" src="https://img.shields.io/badge/Bash-2E7D4F?style=for-the-badge&amp;logo=gnubash&amp;logoColor=white"> | unpacks and starts the application, collects logs | [app/linux/testbench.sh](app/linux/testbench.sh) |
| <img alt="WSL 2" src="https://img.shields.io/badge/WSL%202-0D3B45?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMyA1aDE4djEzSDN6TTMgOWgxOE03IDEzbDIgMS41MDAtMiAxLjUwMCIvPjwvc3ZnPg%3D%3D&amp;logoColor=white"> | Linux with a real kernel and windows inside Windows | [app/windows/testbench.ps1](app/windows/testbench.ps1) |
| <img alt="usbipd-win" src="https://img.shields.io/badge/usbipd--win-B8560F?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMTIgMjFWNE05IDdsMy00IDMgNE0xMiAxN2wtNS0zdi0zTTEyIDE0bDUtM1Y4Ii8%2BPC9zdmc%2B&amp;logoColor=white"> | gives a USB device from Windows to Linux | [app/windows/testbench.ps1](app/windows/testbench.ps1) |
| <img alt="OverlayFS" src="https://img.shields.io/badge/OverlayFS-7A3B8F?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMTIgM2w5IDUtOSA1LTktNXpNMyAxM2w5IDUgOS01Ii8%2BPC9zdmc%2B&amp;logoColor=white"> | shows package files to one program without installing them | [app/linux/overlay.sh](app/linux/overlay.sh) |
| <img alt="JSON" src="https://img.shields.io/badge/JSON-4B5563?style=for-the-badge&amp;logo=json&amp;logoColor=white"> | settings of applications and projects | [app/profiles/halljoy.json](app/profiles/halljoy.json) |

## 🗂️ Structure

| Where | What it does here |
| --- | --- |
| [command](command) | start, return USB devices, clean, build, check |
| [app/windows](app/windows) | the Windows part: menus, USB, WSL settings |
| [app/linux](app/linux) | the Linux part: unpacking, access, logs |
| [app/profiles](app/profiles) | settings of applications |
| [docs](docs) | this text in other languages, pictures |
| [tools](tools) | packing and 79 checks |
| `build` | results of runs and the ZIP, not in Git |
| [Makefile](Makefile) | short names for the commands: `make help` |

`sh command/Check.command` runs on Linux with stand-ins for `wsl.exe` and `usbipd`. It needs PowerShell 7, Python 3 and `dpkg-deb`, no USB devices.

## 👤 Author and licence

© 2026–2027 Denis Gutsuliak ([d9911.org](https://d9911.org/)). [MIT](LICENSE).
