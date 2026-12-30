# Roadmap

Small versions, each with one or two results that can be checked. The order matters, dates are not promised. What is done moves to the [changelog](CHANGELOG.md).

## Now

- 0.0.2: several files in one start, console applications, packages for RPM and archives, `result.json`, cleaning.

## Works on other computers

- 0.0.3: downloading packages through Windows, confirmed on a computer where Linux has no internet.
- 0.0.4: packages with missing libraries for AppImage, which now only lists the libraries.
- 0.0.5: `-Check` looks at WSL, windows, network and usbipd and says what to fix, without starting anything.
- 0.0.6: a clean Windows 11: every step from `wsl --install` to the first `PASS` tried and corrected.
- 0.0.7: distributions without `apt`: Fedora and openSUSE. First the messages, then installing with `dnf` and `zypper`.
- 0.0.8: Windows 10 with WSL 2: try it and write down what works.

## Better evidence

- 0.0.9: a picture of the application window in the folder of the run.
- 0.0.10: `-Smoke` for console applications: they get a terminal, but no keyboard.
- 0.0.11: memory and processor time in `result.json`.
- 0.0.12: comparison with the previous run of the same application: result, version, time.
- 0.0.13: one HTML page with the results of `-All`.
- 0.0.14: one ZIP with everything for a bug report, after a list of files is shown.

## USB

- 0.0.15: several USB devices for one application.
- 0.0.16: a device that reconnects with another ID, for example a board in its boot mode.
- 0.0.17: serial adapters and boards from the table of tested devices.
- 0.0.18: a USB device stays in Linux between runs, if asked.

## Several Linux systems

- 0.0.19: a choice of the distribution in the menu, not only with `-Distro`.
- 0.0.20: one file in several distributions, with one table.
- 0.0.21: ARM64 computers: try them and write down what works.

## For projects and servers

- 0.0.22: `testbench.json` with several checks: files, arguments and the expected exit code.
- 0.0.23: a JSON schema, so an editor suggests the keys.
- 0.0.24: an example for GitHub Actions, if WSL 2 works on its Windows computers. This has to be tried first.
- 0.0.25: results in the JUnit format, which CI systems show as a list of tests.

## Convenience

- 0.0.26: the last applications in the menu.
- 0.0.27: messages in the other languages of the README.
- 0.0.28: "Test in Linux" in the menu of the right mouse button, installed and removed by a command.
- 0.0.29: installation with Scoop, then with `winget`.
- 0.0.30: a note about a new version, without automatic updates.

## Then 0.1.0

Everything above that turned out to be useful, checked on several computers of other people. Problems from their reports come before new functions, so the numbers will move.

## And 1.0.0

- Options, profile keys and the fields of `result.json` no longer change without a new major version.
- Every file type in the README has been started on real Windows, and the applications are listed.
- No open report about a lost USB device or a changed system.

## Not planned

- A graphical window: the console and a file dropped on `Start.cmd` cover the same steps.
- Permanent installation of the tested packages: a check must leave the system clean.
