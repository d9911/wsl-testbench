# Working on WSL Testbench

## Structure

The Windows half asks questions and controls USB. The Linux half prepares and starts the application. They share one file, `build/runs/<time>-<name>/job.sh`: Windows writes it, Linux reads it.

```mermaid
flowchart TD
    Start["command/Start.cmd"] --> Main

    subgraph Windows["app/windows: PowerShell"]
        Main["testbench.ps1<br/>options and order of the steps"]
        Main --> Job["job.ps1<br/>file, folder, profile, options"]
        Main --> Usb["usb.ps1<br/>devices"]
        Main --> Wsl["wsl.ps1<br/>WSL commands and .wslconfig"]
        Main --> Packages["packages.ps1<br/>questions about packages"]
        Main --> Runs["runs.ps1<br/>several runs, cleaning"]
        Runs --> Reports["reports.ps1<br/>page, JUnit, ZIP"]
        Main --> Check["check.ps1<br/>-Check"]
        Main --> Tools["tools.ps1<br/>help, menu, links, -New"]
        Usb -. hidden process .-> Cleanup["cleanup.ps1<br/>after the window closes"]
        Packages -. hidden process .-> Download["download.ps1<br/>packages through Windows"]
    end

    Main -- "job.sh" --> Bash
    Cleanup -- "stop" --> Bash

    subgraph Linux["app/linux: Bash"]
        Bash["testbench.sh<br/>list of commands"]
        Bash --> Run["run.sh<br/>start and end"]
        Run --> Unpack["unpack.sh<br/>AppImage, DEB, RPM, archives"]
        Run --> Watch["watch.sh<br/>memory, network, pictures"]
        Run --> Result["result.sh<br/>logs, hints, result"]
        Run --> Isolate["isolate.sh<br/>no network, no drives"]
        Unpack --> Overlay["overlay.sh<br/>package over system folders"]
        Bash --> Install["install.sh<br/>what is missing"]
        Install --> System["system.sh<br/>apt, dnf, zypper, pacman, apk"]
        Bash --> Devices["devices.sh<br/>access to USB"]
        Bash --> Inspect["inspect.sh, trial.sh<br/>package without a start"]
        Bash --> Facts["facts.sh<br/>answers for -Check"]
    end
```

Where to change what:

| Task | File |
| --- | --- |
| A new profile key | `app/profiles/testbench.schema.json`, `Write-Job` in `job.ps1`, `load_job` in `testbench.sh` |
| A new file type | `unpack` in `unpack.sh`, the filter in `Get-LinuxFiles` (`job.ps1`) and, if it needs a tool, `tools` in `install.sh` |
| A field of the result | `fact` in `watch.sh` or `result.sh`; old fields of `result.json` stay |
| A hint | the list in `find_hints` (`result.sh`) |
| A new option | `param` in `testbench.ps1`, `docs/OPTIONS.md` |
| A message of the Windows half | `Strings.psd1` in `app/windows/lang` and in each language folder there |

## Rules

- `testbench.ps1` and `testbench.sh` keep the order of the steps. The other files hold functions and do nothing when loaded, except `cleanup.ps1`, `download.ps1`, `overlay.sh` and `isolate.sh`, which run as separate processes.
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

If a check fails, nothing is published. The page of the run names the check, also without a sign-in. Fix it and push again with the same version.

## Year

`.github/workflows/update-year.yml` changes the years at the end of every README: on January 1, on every push to `main`, or by hand on the Actions tab. By hand on your computer: `python3 .github/scripts/update_year.py`.
