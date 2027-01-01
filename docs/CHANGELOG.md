# Changelog

The text of a version becomes the description of its release on GitHub.

## 0.0.3

One hundred steps, listed in the [roadmap](https://github.com/d9911/wsl-testbench/blob/main/docs/ROADMAP.md).

- `-Check` looks at WSL, windows, network and usbipd and says what to fix.
- `-Inspect` looks into a package without starting it. `-InstallTest` installs, updates and removes it in a throw-away copy of Linux and shows what is left.
- `-Picture` saves the window and compares it with the last run. Every run records memory, processor time, network addresses and written files.
- Hints explain frequent errors, such as a program built on a newer Linux.
- New ways to start: links, several distributions, several `checks` of one project, an empty home folder, another language, no network.
- A page and a JUnit file after several runs, `-Runs` for all results, `-Report` for one ZIP without your user name.
- Several USB devices at once. `-Reattach` takes a board again after it restarts.
- Programs for another processor start through QEMU, also from a package. They must bring all their libraries.
- Missing packages also with `dnf`, `zypper`, `pacman` and `apk`.
- Messages in eight languages. All options: `-Help`.

Checked on Linux with stand-ins for WSL and USB. The list of what real Windows still has to confirm is in the roadmap.

## 0.0.2

- Several files in one start, or every package of a folder with `-All`. A table at the end shows which of them passed.
- `-Terminal` starts console applications that ask questions or draw in the console. A package that asks for a terminal in its `.desktop` file gets it by itself.
- Names the packages with missing libraries for RPM, Arch packages and archives too, and offers to install them.
- `result.json` for scripts, next to `result.txt`.
- `command\Clean.cmd` shows how much space old results and copies of packages take and deletes them after a question.
- A mistyped option is reported.

## 0.0.1

The first release. Runs Linux applications on Windows through WSL 2.

- Starts AppImage, DEB, RPM, Arch packages, archives, programs and scripts. Packages are not installed: only the tested program sees their files.
- Accepts a file, a folder or a project with its own `testbench.json`, by full or relative path.
- Gives a USB device to Linux, opens access to it and returns it to Windows, also when the console is closed with the X button.
- `-Smoke` checks that an application keeps running and returns an exit code.
- Saves the output, logs and result of every run in `build\runs`.
- Names the packages that a DEB needs and offers to install them. If Linux has no internet access, they can be downloaded through Windows.
- Says when the WSL screen restarted and starts the application once more.
- Messages in English and Russian, README in eight languages.

Needs Windows 11 with WSL 2, and usbipd-win for USB devices.
