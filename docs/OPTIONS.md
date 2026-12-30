# Options of Start.cmd

The first word is what to test: a Linux file, a folder, a link, a project with `testbench.json` or the name of a profile. Several files can be named at once. Without it a menu opens.

## What to start

| Option | What it does |
| --- | --- |
| `-All` | every package of a folder, one after another |
| `-Command "glxgears"` | a command inside WSL instead of a file |
| `-Entry usr/bin/tool` | the program inside a package that has several |
| `-Arguments "--debug 'a b'"` | arguments of the application |
| `-Only name` | one of the `checks` of a project |
| `-Repeat 5` | the same run several times |
| `-Distro Ubuntu,Debian` | the Linux to use; with several names the test runs in each |
| `-Packages a,b` | Linux packages to install after a question |
| `-Sha256 1f2e...` | start only if the file has this checksum |

## Around the application

| Option | What it does |
| --- | --- |
| `-Terminal` | a terminal and the keyboard for a console application |
| `-Variables "A=1;B=2"` | environment variables |
| `-WorkFolder ~/work` | the folder in which it starts, a Linux or a Windows path |
| `-CleanHome` | an empty home folder, as on the first start |
| `-Language de_DE.UTF-8` | the language of the application |
| `-Display x11` | only X11 or only `wayland` |
| `-Software` | draws without the graphics card |
| `-NoNetwork` | no network for the application |
| `-NoDrives` | hides the Windows drives from the application |

## What counts as a success

| Option | What it does |
| --- | --- |
| `-Smoke 15` | closes the application after 15 seconds; until then it must not fail |
| `-Timeout 60` | a run that does not end in 60 seconds is a failure |
| `-Expect "text"` | this text must be in the output |
| `-ExitCode 3` | another exit code than 0 means success |
| `-Picture` | saves pictures of the window and compares them with the last run; uses X11 |

## USB

| Option | What it does |
| --- | --- |
| `-Usb 3151:5030,7-2` | the devices, by ID or by port |
| `-NoUsb` | does not ask about USB |
| `-Reattach` | takes a device again after it reconnects, for example a board in its boot mode |
| `-KeepUsb` | leaves the devices in Linux after the run |
| `-ListUsb` | shows the devices and starts nothing |

## Packages without a start

| Option | What it does |
| --- | --- |
| `-Inspect` | looks into a package: menu entry, icon, licence, rights, libraries, needed glibc |
| `-InstallTest` | installs and removes a package in a throw-away copy of Linux and shows what is left |
| `-Previous old.deb` | with `-InstallTest`: installs this older version first and then the update |

## Results

| Option | What it does |
| --- | --- |
| `-Runs text` | all runs, or those with the text in the name, as a table and a page |
| `-Report text` | the last run as one ZIP for a bug report, without the names of the user and the computer |
| `-Clean` | deletes results and copies of packages after a question |
| `-Clean -KeepDays 30` | deletes only results older than 30 days |

## Everything else

| Option | What it does |
| --- | --- |
| `-Check` | looks at WSL, windows, network and usbipd and says what to fix |
| `-New folder` | writes a `testbench.json` for a project |
| `-ListDistros` | the installed Linux distributions |
| `-AddMenu` | adds "Test in Linux" to the menu of the right mouse button |
| `-RemoveMenu` | removes it |
| `-Update` | asks GitHub whether there is a new version; downloads nothing |
| `-Yes` | agrees to every question |
| `-Version` | the version of Testbench |
| `-Help` | this text |

## Files of a run

| File | What is in it |
| --- | --- |
| `result.txt` | the result for people |
| `result.json` | the same for scripts, with time, memory, checksum and hints |
| `app.log` | the output of the application |
| `usage.csv` | memory, processes and processor time, twice a second |
| `network.txt` | the addresses that the application used |
| `files.txt` | the files that it wrote in the home folder |
| `window-first.png` | the window with `-Picture`; `window-last.png` is from the end of the run |
| `logs` | the logs named in the profile |
