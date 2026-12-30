# Roadmap

Testbench is improved all the time, in small steps. Each version has one or two results that can be checked. The order can change, dates are not promised. What is done moves to the [changelog](CHANGELOG.md).

## Version numbers

- The last number grows by one: 0.0.1, 0.0.2, 0.0.3 and so on up to 0.0.100.
- Then the next hundred starts: 0.1.1, 0.1.2 up to 0.1.100, then 0.2.1.
- 1.0 is not planned. It needs a function that people notice and write about.

## 0.0.3 in 100 steps

All of them are written and pass the checks on Linux, where stand-ins play the part of WSL and USB. Real Windows still has to confirm what stands under "Next".

### Check of the computer, `-Check`

1. WSL is installed and the Linux uses version 2
2. which Linux is there, its glibc and processor
3. package manager and its servers
4. windows of Linux and the setting that switches them off
5. graphics card and sound
6. FUSE for AppImage
7. the private view of files for packages
8. systemd and D-Bus
9. free disk space and memory
10. `usbipd`, the way to it and USB in the kernel
11. every problem has a line that says what to do

### Any Linux, any package

12. missing packages with `dnf`
13. with `zypper`
14. with `pacman`
15. with `apk`
16. libraries of an AppImage become package names
17. libraries of a single program too
18. a DEB on a Linux without `apt`
19. static programs for another processor through QEMU
20. unpackers have the right names in each distribution

### The application

21. `-Arguments`
22. `-Variables`
23. `-WorkFolder`, a Linux or a Windows path
24. `-CleanHome`
25. `-Language`, the language is created if Linux lacks it
26. `-Display x11` and `wayland`
27. `-Software`
28. `-NoNetwork`
29. `-NoDrives`
30. a link instead of a file, size shown before the download
31. an incomplete download is noticed
32. `-Sha256`
33. an application that ignores the request to close is ended

### What counts as a success

34. `-Timeout`
35. `-Expect`
36. `-ExitCode`
37. `-Repeat`
38. `-Smoke` for console applications

### What the application did

39. memory
40. processes
41. processor time
42. growth of memory in a long run
43. addresses in the network
44. files written in the home folder
45. a picture when the window opens
46. a picture at the end
47. seconds until the window
48. a window of one colour is noticed
49. comparison with the picture of the last run
50. comparison with the last run: result, time, memory, file
51. size and checksum of the file
52. newest glibc that the program needs

### Hints

53. program built on a newer Linux
54. missing library
55. no screen, Qt without a platform
56. D-Bus, fonts, themes
57. sandbox of browser engines
58. closed device, missing `uinput`
59. port in use, no memory, no disk space
60. exit codes 126, 127, 134 and 139 in words

### A package without a start

61. `-Inspect`: name, version, dependencies, size
62. menu entry, its program and icon
63. licence text
64. files with the rights of the owner or open to everybody
65. links that lead nowhere, unusual places
66. scripts that run as root
67. distributions that have the needed glibc
68. `-InstallTest` in a throw-away copy of Linux
69. files left after the removal
70. `-Previous`: update from an older version

### Results

71. `-Runs` with a filter
72. a page with all runs
73. a page after several runs
74. JUnit for CI systems
75. `-Report`: one ZIP without the names of the user and the computer
76. `-Clean -KeepDays`
77. hints and facts in `result.json`

### USB and several Linux systems

78. several USB devices at once
79. a device by its port
80. `-Reattach` for boards that reconnect
81. access to a device that comes back with another ID
82. `-KeepUsb`
83. `-ListUsb`
84. one test in several distributions
85. `-ListDistros` and a choice in the menu

### Projects

86. several `checks` in `testbench.json`
87. `-Only` runs one of them
88. a project is confirmed once for all its checks
89. a JSON schema, also used by the script itself
90. `-New` writes `testbench.json`

### Convenience

91. the last applications in the menu
92. `-Help` and `docs/OPTIONS.md` from one text
93. `-Version`
94. `-Update` names a new version
95. `-AddMenu` and `-RemoveMenu`
96. messages in German, Spanish, French
97. messages in Chinese, Japanese, Korean
98. a manifest for Scoop
99. checksums next to the release
100. commands without Linux are checked on Windows by GitHub

## Next: real computers

These steps need a computer that the checks do not have. Each becomes a version of its own when it is confirmed or corrected.

- Downloading packages through Windows where Linux has no internet.
- `-Reattach` and two USB devices with real hardware.
- `-Picture` and `-NoDrives` in WSL, where the screen and the drives differ from ordinary Linux.
- Fedora, openSUSE, Arch Linux and Alpine as real WSL distributions.
- A clean Windows 11: every step from `wsl --install` to the first `PASS`.
- Windows 10 and computers with ARM64.
- WSL 2 on the computers of GitHub: the workflow "Real WSL" is started by hand.
- Installation with Scoop, then a package for `winget`.

## Ideas without numbers

- Flatpak and Snap: find out whether they can run in WSL without changing the system.
- A short video of a run.
- Pictures of windows that use Wayland directly.
- A test installation with the missing packages, not only with the package itself.

## Not planned

- A graphical window: the console and a file dropped on `Start.cmd` cover the same steps.
- Permanent installation of the tested packages: a check must leave the system clean.
