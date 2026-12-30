# Working on WSL Testbench

## Structure

The Windows half asks questions and controls USB. The Linux half prepares and starts the application. They share one file, `build/runs/<time>-<name>/job.sh`: Windows writes it, Linux reads it.

```mermaid
flowchart TD
    Start["command/Start.cmd"] --> Main

    subgraph Windows["app/windows: PowerShell"]
        Main["testbench.ps1<br/>order of the steps"]
        Main --> Job["job.ps1<br/>file, folder or profile"]
        Main --> Usb["usb.ps1<br/>choice of the device"]
        Main --> Packages["packages.ps1<br/>questions about packages"]
        Main --> Runs["runs.ps1<br/>several files, cleaning"]
        Main --> Wsl["wsl.ps1<br/>WSL commands and .wslconfig"]
        Main -. hidden process .-> Cleanup["cleanup.ps1<br/>after the window closes"]
        Packages -. hidden process .-> Download["download.ps1<br/>packages through Windows"]
        Main --> Lang["lang/<br/>messages"]
    end

    Main -- "job.sh" --> Bash
    Cleanup -- "stop" --> Bash

    subgraph Linux["app/linux: Bash"]
        Bash["testbench.sh<br/>start, logs, result"]
        Bash --> Install["install.sh<br/>missing packages"]
        Bash --> Devices["devices.sh<br/>access to USB"]
        Bash --> Unpack["unpack.sh<br/>AppImage, DEB, RPM, archives"]
        Unpack --> Overlay["overlay.sh<br/>package over system folders"]
    end

    Usb --> Usbipd["usbipd-win"]
    Cleanup --> Usbipd
    Bash --> Result["build/runs: result.txt, result.json, app.log, logs"]
```

Where to change what:

| Task | File |
| --- | --- |
| A new profile key | `$known` in `Read-ProfileFile` and the lists in `Write-Job` (`job.ps1`), then `load_job` (`testbench.sh`) |
| A new file type | `stage` in `unpack.sh`, the filter in `Select-FileIn` (`job.ps1`) and, if it needs a tool, `unpackers` in `install.sh` |
| A field of the result | `write_result` in `testbench.sh`; `result.json` keeps the old fields |
| A message of the Windows half | both `app/windows/lang/Strings.psd1` and `app/windows/lang/ru/Strings.psd1` |

## Rules

- `testbench.ps1` and `testbench.sh` keep the order of the steps. The other files hold functions and do nothing when loaded, except `cleanup.ps1`, `download.ps1` and `overlay.sh`, which run as separate processes.
- The scripts must work in Windows PowerShell 5.1. It needs a BOM in `.ps1` and `.psd1` files; `.editorconfig` sets it.
- Installing packages, changing `.wslconfig` and taking a USB device always need a yes from the user or `-Yes`.
- A tested package must not leave files in the system folders of Linux.

## Checks

On Linux with PowerShell 7, `python3` and `dpkg-deb`:

```sh
sh command/Check.command
shellcheck -S warning app/linux/*.sh
```

The checks use stand-ins for WSL and USB. Before a release, also start a real application on Windows, with a USB device if that part changed.

## Release

1. Put the version into `app/VERSION` and describe it in `docs/CHANGELOG.md`.
2. Push to `main`. GitHub runs the checks, creates the tag and publishes the ZIP. A version is published once.

If a check fails, nothing is published. Fix it and push again with the same version.
