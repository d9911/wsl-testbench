# ⌨️ Commands

Windows: double-click the `.cmd` file. Linux and macOS: use the `.command` file, for example `sh command/Check.command`.

| | File | What it does | Windows | Linux | macOS |
| --- | --- | --- | :---: | :---: | :---: |
| ▶️ | `Start` | runs a Linux application; you can drop a file or a folder on it | ✅ | | |
| 🔌 | `ReturnUsb` | gives all USB devices back to Windows | ✅ | | |
| 🧹 | `Clean` | shows the space that old results and copies of packages take, deletes them after a question | ✅ | | |
| 📦 | `Build` | packs a ZIP for users into `build` | ✅ | ✅ | ✅ |
| ✅ | `Check` | runs the tests | | ✅ | |

WSL exists only on Windows, so `Start`, `ReturnUsb` and `Clean` work only there. On Linux and macOS `Build` needs PowerShell 7, `Check` also needs Python 3 and `dpkg-deb`.

With GNU Make the same commands start from the main folder: `make help`.
