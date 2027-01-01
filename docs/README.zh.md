<div align="center">

<img src="img/icon.svg" width="120" alt="">

# WSL Testbench

**在 Windows 上运行任意 Linux 应用，并接入真实的 USB 设备**

🌐 [English](../README.md) · [Español](README.es.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · **简体中文** · [日本語](README.ja.md) · [한국어](README.ko.md) · [Русский](README.ru.md)

<img alt="PowerShell" src="https://img.shields.io/badge/PowerShell-2D5FA8?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNNCA1bDcgNy03IDdNMTMgMTloNyIvPjwvc3ZnPg%3D%3D&amp;logoColor=white"> <img alt="Bash" src="https://img.shields.io/badge/Bash-2E7D4F?style=for-the-badge&amp;logo=gnubash&amp;logoColor=white"> <img alt="WSL 2" src="https://img.shields.io/badge/WSL%202-0D3B45?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMyA1aDE4djEzSDN6TTMgOWgxOE03IDEzbDIgMS41MDAtMiAxLjUwMCIvPjwvc3ZnPg%3D%3D&amp;logoColor=white"> <img alt="usbipd-win" src="https://img.shields.io/badge/usbipd--win-B8560F?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMTIgMjFWNE05IDdsMy00IDMgNE0xMiAxN2wtNS0zdi0zTTEyIDE0bDUtM1Y4Ii8%2BPC9zdmc%2B&amp;logoColor=white"> <img alt="OverlayFS" src="https://img.shields.io/badge/OverlayFS-7A3B8F?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMTIgM2w5IDUtOSA1LTktNXpNMyAxM2w5IDUgOS01Ii8%2BPC9zdmc%2B&amp;logoColor=white"> <img alt="Wayland + X11" src="https://img.shields.io/badge/Wayland%20%2B%20X11-8A6100?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMyA0aDE4djEySDN6TTggMjFoOE0xMiAxNnY1Ii8%2BPC9zdmc%2B&amp;logoColor=white"> <img alt="JSON" src="https://img.shields.io/badge/JSON-4B5563?style=for-the-badge&amp;logo=json&amp;logoColor=white">

<img src="img/demo.gif" width="760" alt="在 PowerShell 中打开含有五个软件包的文件夹，PiStream 从 .rpm 启动，随后 HallJoy 获得 USB 键盘并归还">

</div>

你在 Windows 电脑上构建 Linux 版本，想在用户之前确认它能运行。把文件拖到 `command\Start.cmd` 上：Testbench 会在 WSL 中打开它，连接你选择的 USB 设备，保存日志，并给出 `PASS` 或 `FAIL`。

## ✨ 功能

<table>
<tr>
<td width="33%" valign="top"><h3>📦 运行软件包</h3>AppImage、DEB、RPM、Arch 软件包和压缩包无需安装即可启动</td>
<td width="33%" valign="top"><h3>🔌 连接 USB</h3>键盘、开发板或串口适配器会转到 Linux，关闭窗口后自动回来</td>
<td width="33%" valign="top"><h3>🔑 开放访问权限</h3>只有选中的设备对你的 Linux 用户开放，磁盘不会开放</td>
</tr>
<tr>
<td width="33%" valign="top"><h3>📁 识别项目</h3>可以指定文件、文件夹或自带设置的项目，支持完整路径和相对路径</td>
<td width="33%" valign="top"><h3>🧪 自动测试</h3><code>-Smoke 15</code> 检查应用能否持续运行 15 秒，并返回退出代码</td>
<td width="33%" valign="top"><h3>📝 保留记录</h3>每次运行的输出、日志和结果都放在单独的文件夹中</td>
</tr>
</table>

## 🚀 开始使用

[**下载 ZIP**](https://github.com/d9911/wsl-testbench/releases/latest/download/wsl-testbench.zip) 并解压。Testbench 本身无需安装。

需要 Windows 11。第二条命令只用于 USB 设备：

```powershell
wsl --install
winget install --exact dorssel.usbipd-win
```

把文件或文件夹拖到 `command\Start.cmd` 上，或者打开它再选择，也可以使用终端：

```powershell
.\command\Start.cmd C:\Downloads\Tool-x86_64.AppImage   # 完整路径
.\command\Start.cmd ..\my-project                        # 文件夹中最新的软件包
.\command\Start.cmd ..\my-project\build\tool.deb        # 相对路径
.\command\Start.cmd .\tool.rpm -Usb 3151:5030           # 连接 USB 设备
.\command\Start.cmd -Command "glxgears" -NoUsb          # WSL 中的命令
.\command\Start.cmd ..\my-project\build -All -NoUsb     # 测试文件夹中的所有软件包，汇总成一张表
.\command\Start.cmd .\htop.deb -Terminal               # 控制台程序
```

相对路径从当前文件夹开始。如果文件夹中有多个软件包，Testbench 会列出它们，最新的排在最前。

有东西无法启动？`.\command\Start.cmd -Check` 会检查 WSL、窗口、网络和 usbipd，并说明如何修复。全部选项：`-Help` 或 [OPTIONS.md](OPTIONS.md)（英文）。

## 📦 文件格式

| 文件 | 处理方式 |
| --- | --- |
| 📀 `.AppImage` | 直接运行。如果缺少 FUSE 或 libfuse2，会先解包 |
| 🟣 `.deb` | 无需安装即可运行。Testbench 会列出缺少的软件包，并询问是否安装 |
| 🎩 `.rpm` | 无需安装即可运行。Testbench 会列出缺少的软件包，并询问是否安装 |
| 🏔️ `.pkg.tar.zst` | 无需安装即可运行。Testbench 会列出缺少的软件包，并询问是否安装 |
| 🗜️ `.tar.gz` `.tar.xz` `.zip` | 解包后启动 `.desktop` 文件指定的程序，或与压缩包同名的程序 |
| ⚙️ 程序或脚本 | 直接运行 |

Snap 和 Flatpak 依赖各自的服务，暂不支持。如果软件包里有多个程序，请用 `-Entry usr/bin/tool` 选择。

## 📸 真实应用

<table>
<tr>
<td width="50%" valign="top"><img src="img/pistream.png" alt="PiStream · .rpm"><br><b>PiStream · .rpm</b></td>
<td width="50%" valign="top"><img src="img/keyscribe.png" alt="KeyScribe · .deb"><br><b>KeyScribe · .deb</b></td>
</tr>
</table>

[PiStream](https://github.com/d9911/PiStream) 计算圆周率，[KeyScribe](https://github.com/d9911/KeyScribe) 用真实按键输入文本。Testbench 在未安装的情况下启动了 PiStream 的全部五个 Linux 软件包和 KeyScribe 的 DEB。截图在 Ubuntu 24.04 上拍摄，当时用替代程序模拟 `wsl.exe`。HallJoy 已在 Windows 11 上用真实的 USB 键盘检查过。

## 🧠 工作原理

```mermaid
flowchart LR
  A["Linux 文件"] --> B["复制到 WSL"] --> C["开放访问权限"] --> D["运行应用"] --> E["日志和结果"]
  U["USB 设备"] -- "usbipd" --> C
  D -. "关闭后返回" .-> U
  classDef file fill:#ffc145,stroke:#0d3b45,color:#0d3b45
  classDef step fill:#0d3b45,stroke:#ffc145,color:#ffffff
  classDef usb fill:#ff8a3d,stroke:#0d3b45,color:#0d3b45
  classDef done fill:#17a673,stroke:#0d3b45,color:#ffffff
  class A file
  class B,C,D step
  class U usb
  class E done
```

软件包不会被安装。它的文件通过 OverlayFS 叠加在 `/usr`、`/opt` 和 `/etc` 上，只有被测试的程序能看到。一个隐藏的辅助进程会等待窗口关闭，所以即使点 X 关闭控制台，USB 设备也会回来。

## 📈 一次真实的按键

<picture>
<source media="(prefers-color-scheme: dark)" srcset="img/press-dark.svg">
<img src="img/press-light.svg" width="760" alt="200 毫秒内的按键行程和摇杆位置">
</picture>

🔵 ● 按键按下的深度 🟠 ■ 手柄摇杆移动的幅度

这是磁轴键盘的一次按键，由 [HallJoy](https://github.com/PashOK7/HallJoy) 在 WSL 中读取，它能把按键变成手柄。图中的点来自它的日志。那次运行中，虚拟手柄收到 1769 份报告，没有一份延迟，每次读数最多用 335 微秒送达。这是 Linux 内部的时间，不包括经过 USB 和 Windows 的部分。

## 🧩 为你的项目添加设置

把 `testbench.json` 放进项目文件夹，然后运行 `.\command\Start.cmd ..\my-project`。其中的路径从该文件夹开始，`*` 会选择最新的文件。Testbench 会先显示这些设置，经你同意后才使用。全部键：[testbench.schema.json](../app/profiles/testbench.schema.json)。

```json
{
  "app": "build/*.AppImage",
  "report": ["--version"],
  "usb": ["3151:5030"],
  "access": ["/dev/uinput"],
  "logs": ["~/.config/tool/*.log"]
}
```

| 键 | 含义 | 示例 |
| --- | --- | --- |
| `app` | Linux 文件 | `"build/*.AppImage"` |
| `command` | WSL 中的命令，用来代替文件 | `"glxgears"` |
| `args` | 应用的参数 | `["--debug"]` |
| `entry` | 软件包含有多个程序时要运行的程序 | `"usr/bin/tool"` |
| `report` | 正式启动前短暂运行一次所用的参数 | `["--version"]` |
| `usb` | 建议连接的 USB 设备，格式为 VID:PID | `["3151:5030"]` |
| `access` | 另外需要开放的设备 | `["/dev/uinput"]` |
| `modules` | 要加载的内核模块 | `["uinput"]` |
| `packages` | 用 apt 安装的软件包 | `["libgtk-3-0"]` |
| `logs` | 运行后要收集的文件 | `["~/.config/tool/*.log"]` |
| `terminal` | 控制台程序需要输入时设为 `true` | `true` |

只适用于你自己电脑的设置放在 `app\profiles\local\name.json`，用 `.\command\Start.cmd name` 启动。该文件夹不会进入 Git。完整示例：[app/profiles/halljoy.json](../app/profiles/halljoy.json)。

## ✅ 自动检查

```powershell
$env:WSL_TESTBENCH_NO_PAUSE = 1
.\command\Start.cmd ..\my-project\build\Tool.AppImage -NoUsb -Smoke 15 -Yes
```

成功时退出代码为 0，失败时为 1。`-Yes` 会同意所有问题，包括更改 WSL 设置和安装软件包。可以指定多个文件，或对文件夹加上 `-All`：最后的表格会显示哪些通过。运行文件夹中的 `result.json` 为脚本提供相同的信息。`-Picture` 保存窗口图片并与上次运行比较。每次运行都会记录内存、处理器时间、网络地址和写入的文件。

`-Inspect` 不启动程序就检查软件包：菜单项、图标、许可证、权限、所需的库和发行版。`-InstallTest` 在你的 Linux 的一次性副本中安装并卸载它，然后显示残留的文件。

## 🔒 会对电脑做哪些更改

- **WSL 设置，会先询问。** Linux 窗口被关闭时设置 `guiApplications=true`，防火墙阻止 usbipd 时设置 `networkingMode=mirrored`。旧的 `.wslconfig` 会保留在旁边。
- **Linux 中的软件包，会先询问，** 仅在软件包缺少它们时安装。`rpm2cpio` 这类解包工具会直接安装，不再询问。
- **USB 共享。** 每台设备 Windows 只要求一次管理员权限。撤销命令：`usbipd unbind --busid <id>`。

## 💡 须知

- ⌨️ USB 设备在 Linux 中时，无法在 Windows 中使用。如果它是你唯一的键盘，请用鼠标关闭应用。运行 `command\ReturnUsb.cmd` 或重新插拔线缆也能让它回来。
- 🛡️ 这不是沙盒。应用可以通过 `/mnt` 读取你的 Windows 磁盘，请只运行可信的文件。
- 🖥️ WSL 没有完整的桌面、托盘和常规显卡驱动，USB 也要经过虚拟网络。不要在这里测量延迟。
- 🔁 如果 WSL 的屏幕本身重启，Testbench 会说明情况，并再启动一次应用。
- 🌐 如果 Linux 无法访问互联网（例如被防火墙或 VPN 阻止），Testbench 会询问是否通过 Windows 下载缺少的软件包。
- 🧹 结果和软件包副本会一直保留，直到你删除：`command\Clean.cmd` 会显示占用空间并先询问。
- 🔏 日志可能包含隐私数据，分享前请先查看。
- 🌍 提示信息有本文的八种语言。

## 🛠️ 技术

| 技术 | 用途 | 位置 |
| --- | --- | --- |
| <img alt="PowerShell" src="https://img.shields.io/badge/PowerShell-2D5FA8?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNNCA1bDcgNy03IDdNMTMgMTloNyIvPjwvc3ZnPg%3D%3D&amp;logoColor=white"> | 菜单、USB 和 WSL 设置，使用 Windows 自带的版本即可 | [app/windows/testbench.ps1](../app/windows/testbench.ps1) |
| <img alt="Bash" src="https://img.shields.io/badge/Bash-2E7D4F?style=for-the-badge&amp;logo=gnubash&amp;logoColor=white"> | 解包并启动应用，收集日志 | [app/linux/testbench.sh](../app/linux/testbench.sh) |
| <img alt="WSL 2" src="https://img.shields.io/badge/WSL%202-0D3B45?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMyA1aDE4djEzSDN6TTMgOWgxOE03IDEzbDIgMS41MDAtMiAxLjUwMCIvPjwvc3ZnPg%3D%3D&amp;logoColor=white"> | 在 Windows 中运行带真实内核和窗口的 Linux | [app/windows/testbench.ps1](../app/windows/testbench.ps1) |
| <img alt="usbipd-win" src="https://img.shields.io/badge/usbipd--win-B8560F?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMTIgMjFWNE05IDdsMy00IDMgNE0xMiAxN2wtNS0zdi0zTTEyIDE0bDUtM1Y4Ii8%2BPC9zdmc%2B&amp;logoColor=white"> | 把 USB 设备从 Windows 交给 Linux | [app/windows/testbench.ps1](../app/windows/testbench.ps1) |
| <img alt="OverlayFS" src="https://img.shields.io/badge/OverlayFS-7A3B8F?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMTIgM2w5IDUtOSA1LTktNXpNMyAxM2w5IDUgOS01Ii8%2BPC9zdmc%2B&amp;logoColor=white"> | 让单个程序看到软件包文件，而无需安装 | [app/linux/overlay.sh](../app/linux/overlay.sh) |
| <img alt="JSON" src="https://img.shields.io/badge/JSON-4B5563?style=for-the-badge&amp;logo=json&amp;logoColor=white"> | 应用和项目的设置 | [app/profiles/halljoy.json](../app/profiles/halljoy.json) |

## 🗂️ 目录结构

| 位置 | 用途 |
| --- | --- |
| [command](../command) | 启动、归还 USB 设备、清理、打包、检查 |
| [app/windows](../app/windows) | Windows 部分：菜单、USB、WSL 设置 |
| [app/linux](../app/linux) | Linux 部分：解包、访问权限、日志 |
| [app/profiles](../app/profiles) | 应用设置 |
| [docs](../docs) | 本文的其他语言版本和图片 |
| [tools](../tools) | 打包和 79 项检查 |
| `build` | 运行结果和 ZIP，不进入 Git |
| [Makefile](../Makefile) | 命令的简短名称：`make help` |

`sh command/Check.command` 在 Linux 上运行，用替代程序模拟 `wsl.exe` 和 `usbipd`。需要 PowerShell 7、Python 3 和 `dpkg-deb`，不需要 USB 设备。

## 👤 作者与许可证

© 2026–2027 Denis Gutsuliak ([d9911.org](https://d9911.org/)). [MIT](../LICENSE).
