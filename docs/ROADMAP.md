# Roadmap

The order matters more than the numbers: each version should be useful without the next one. No dates are promised.

## 0.0.1: the first public release

- [ ] The checks pass on GitHub and the ZIP is in Releases.
- [ ] The published ZIP runs an application on Windows.
- [ ] Packages are downloaded through Windows on a computer where Linux has no internet.

## 0.1.0: works on other computers

- [ ] Try a clean Windows 11, a WSL without Ubuntu, and a computer without `usbipd`. Every problem must end with a message that says what to do.
- [ ] Console applications that ask questions. Now they start in the background and cannot read the keyboard.
- [ ] A command that shows how much space old runs and copies of packages take and removes them. Now they stay until deleted by hand.
- [ ] Names of the missing packages for RPM and archives, not only for DEB.

## 0.2.0: checks without a person

- [ ] `result.json` next to `result.txt`, with a stable set of fields for scripts.
- [ ] Several files in one start, with one table of results: AppImage, DEB and RPM of the same version.
- [ ] An example for GitHub Actions, if WSL 2 works on its Windows computers. This has to be tried first.

## 0.3.0: easy to install

- [ ] Installation with `winget` or Scoop.
- [ ] A note about a new version, without automatic updates.

## 1.0.0

- [ ] Profile keys and the fields of the result no longer change without a new major version.
- [ ] Every file type in the README has been started on real Windows, and the applications are listed.

## Not planned

- A graphical window: the console and a file dropped on `Start.cmd` cover the same steps.
- Permanent installation of the tested packages: a check must leave the system clean.
