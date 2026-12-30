# Changelog

The text of a version becomes the description of its release on GitHub.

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
