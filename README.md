# WSL Testbench

**English** · [Русский](README.ru.md)

Run a Linux application on Windows and give it a real USB device. One double-click starts
the application in WSL, attaches the device, opens the permissions it needs and saves the
logs. Close the window and the device returns to Windows.

It is meant for developers who ship a Linux build from a Windows computer and want to see
it work before a user does. It grew out of testing a Hall effect keyboard with a Linux
gamepad mapper.

## What you need

- Windows 11 with WSL 2: `wsl --install`
- For USB devices: `winget install --exact dorssel.usbipd-win`

## Start

Drop a Linux file on `Start.cmd`, or open `Start.cmd` and choose. From a terminal:

```powershell
.\Start.cmd C:\Downloads\Tool-x86_64.AppImage
.\Start.cmd C:\Downloads\Tool.AppImage -Usb 3151:5030
.\Start.cmd -Command "glxgears" -NoUsb
```

| File | What happens |
| --- | --- |
| `.AppImage`, program, script | Runs as is. An AppImage unpacks itself when FUSE is missing. |
| `.tar.gz`, `.tar.xz`, `.zip` | Unpacks, then runs the program named in the `.desktop` file. |
| `.deb` | Same. The package is unpacked, not installed. |

RPM and Arch packages are not supported yet.

While a USB device is in Linux it does not work in Windows. If it is your only keyboard,
close the application with the mouse. `ReturnUsb.cmd` returns all devices, and
reconnecting the cable works too.

## Smoke test

`-Smoke 15` passes if the application is still running after 15 seconds, then closes it.
`-Yes` answers every question. The exit code is 0 for a pass and 1 for a failure, and
`WSL_TESTBENCH_NO_PAUSE=1` skips the final key press.

```powershell
$env:WSL_TESTBENCH_NO_PAUSE = 1
.\Start.cmd C:\build\Tool.AppImage -NoUsb -Smoke 15 -Yes
```

`-Yes` also agrees to changes in the WSL settings, described below.

## Profiles

Save the settings of an application in `apps\local\name.json`, then run `.\Start.cmd name`.
That folder stays out of Git. [apps/halljoy.json](apps/halljoy.json) is a full example.

| Key | Meaning |
| --- | --- |
| `app` or `command` | Linux file, or a command inside WSL |
| `args` | Arguments of the application |
| `entry` | Program inside an archive, when it has several |
| `report` | Arguments for a short run before the start, such as `["--version"]` |
| `usb` | USB IDs to suggest, such as `["3151:5030"]` |
| `access` | More device nodes to open, such as `["/dev/uinput"]` |
| `modules` | Kernel modules to load |
| `packages` | Debian or Ubuntu packages to install in WSL |
| `logs` | Files to copy after the run, such as `["~/.config/tool/*.log"]` |

## Results

Each run has a folder in `runs`: `result.txt`, `app.log`, `report.txt` and `logs`.
Logs left from earlier runs are skipped. They can contain private data, so read them
before you share them.

If the WSL screen itself restarts, the application loses its window. Testbench says so,
starts the application once more and keeps the WSL screen logs (`wsl-weston.log`).

## What it changes

- **Your WSL settings, only after a question.** `guiApplications=true` if Linux windows are
  off. `networkingMode=mirrored` if a firewall keeps Linux from TCP port 3240, which
  usbipd uses. The old `.wslconfig` is copied next to the new one.
- **Access to the attached device.** Your Linux user owns its nodes until it is detached.
  Disks are left alone.
- **USB sharing.** Windows asks for administrator rights once per device. Undo it with
  `usbipd unbind --busid <id>`.

This is not a sandbox. The application runs as your Linux user and can read your Windows
drives through `/mnt`. Run only files you trust.

## Limits

- WSL is not a full desktop. There is no login session, system tray or real GPU driver
  stack, and USB travels over a virtual network. Do not measure latency here.
- Applications that read the keyboard from the terminal are not supported.
- The kernel in WSL has fewer drivers than a normal distribution.

## Tests

`tests/run.sh` checks the scripts on Linux with stand-ins for `wsl.exe` and `usbipd`. It
needs PowerShell 7, Python 3 and `dpkg-deb`, and no USB hardware.

## License

[MIT](LICENSE)
