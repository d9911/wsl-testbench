<div align="center">

<img src="img/icon.svg" width="120" alt="">

# WSL Testbench

**모든 Linux 앱을 Windows에서 실행하고 실제 USB 장치를 연결하세요**

🌐 [English](../README.md) · [Español](README.es.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [简体中文](README.zh.md) · [日本語](README.ja.md) · **한국어** · [Русский](README.ru.md)

<img alt="PowerShell" src="https://img.shields.io/badge/PowerShell-2D5FA8?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNNCA1bDcgNy03IDdNMTMgMTloNyIvPjwvc3ZnPg%3D%3D&amp;logoColor=white"> <img alt="Bash" src="https://img.shields.io/badge/Bash-2E7D4F?style=for-the-badge&amp;logo=gnubash&amp;logoColor=white"> <img alt="WSL 2" src="https://img.shields.io/badge/WSL%202-0D3B45?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMyA1aDE4djEzSDN6TTMgOWgxOE03IDEzbDIgMS41MDAtMiAxLjUwMCIvPjwvc3ZnPg%3D%3D&amp;logoColor=white"> <img alt="usbipd-win" src="https://img.shields.io/badge/usbipd--win-B8560F?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMTIgMjFWNE05IDdsMy00IDMgNE0xMiAxN2wtNS0zdi0zTTEyIDE0bDUtM1Y4Ii8%2BPC9zdmc%2B&amp;logoColor=white"> <img alt="OverlayFS" src="https://img.shields.io/badge/OverlayFS-7A3B8F?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMTIgM2w5IDUtOSA1LTktNXpNMyAxM2w5IDUgOS01Ii8%2BPC9zdmc%2B&amp;logoColor=white"> <img alt="Wayland + X11" src="https://img.shields.io/badge/Wayland%20%2B%20X11-8A6100?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMyA0aDE4djEySDN6TTggMjFoOE0xMiAxNnY1Ii8%2BPC9zdmc%2B&amp;logoColor=white"> <img alt="JSON" src="https://img.shields.io/badge/JSON-4B5563?style=for-the-badge&amp;logo=json&amp;logoColor=white">

<img src="img/demo.gif" width="760" alt="PowerShell에서 패키지 다섯 개가 든 폴더를 열고 PiStream을 .rpm에서 시작한 뒤, HallJoy가 USB 키보드를 받았다가 돌려주는 모습">

</div>

Windows 컴퓨터에서 Linux용으로 빌드하고, 사용자보다 먼저 작동을 확인하고 싶을 때 쓰는 도구입니다. 파일을 `command\Start.cmd`에 끌어다 놓으면 Testbench가 WSL에서 열고, 선택한 USB 장치를 연결하고, 로그를 저장한 뒤 `PASS` 또는 `FAIL`을 알려 줍니다.

## ✨ 할 수 있는 일

<table>
<tr>
<td width="33%" valign="top"><h3>📦 패키지 실행</h3>AppImage, DEB, RPM, Arch 패키지와 압축 파일을 설치 없이 시작합니다</td>
<td width="33%" valign="top"><h3>🔌 USB 연결</h3>키보드, 보드, 시리얼 어댑터를 Linux로 넘기고 창을 닫으면 되돌립니다</td>
<td width="33%" valign="top"><h3>🔑 접근 권한 설정</h3>선택한 장치만 Linux 사용자에게 열리고 디스크는 열리지 않습니다</td>
</tr>
<tr>
<td width="33%" valign="top"><h3>📁 프로젝트 인식</h3>파일, 폴더, 자체 설정이 있는 프로젝트를 전체 경로나 상대 경로로 지정할 수 있습니다</td>
<td width="33%" valign="top"><h3>🧪 자동 테스트</h3><code>-Smoke 15</code>는 앱이 15초 동안 유지되는지 확인하고 종료 코드를 반환합니다</td>
<td width="33%" valign="top"><h3>📝 기록 보관</h3>실행할 때마다 출력, 로그, 결과를 별도 폴더에 저장합니다</td>
</tr>
</table>

## 🚀 시작하기

[**ZIP을 내려받아**](https://github.com/d9911/wsl-testbench/releases/latest/download/wsl-testbench.zip) 압축을 푸세요. Testbench 자체는 설치할 필요가 없습니다.

Windows 11이 필요합니다. 두 번째 명령은 USB 장치를 쓸 때만 필요합니다.

```powershell
wsl --install
winget install --exact dorssel.usbipd-win
```

파일이나 폴더를 `command\Start.cmd`에 끌어다 놓거나, 열어서 선택하거나, 터미널을 사용하세요.

```powershell
.\command\Start.cmd C:\Downloads\Tool-x86_64.AppImage   # 전체 경로
.\command\Start.cmd ..\my-project                        # 폴더의 최신 패키지
.\command\Start.cmd ..\my-project\build\tool.deb        # 상대 경로
.\command\Start.cmd .\tool.rpm -Usb 3151:5030           # USB 장치 연결
.\command\Start.cmd -Command "glxgears" -NoUsb          # WSL 안의 명령
.\command\Start.cmd ..\my-project\build -All -NoUsb     # 폴더의 모든 패키지, 표 하나로 정리
.\command\Start.cmd .\htop.deb -Terminal               # 콘솔 프로그램
```

상대 경로는 현재 폴더를 기준으로 합니다. 폴더에 패키지가 여러 개면 최신 파일부터 목록으로 보여 줍니다.

시작되지 않나요? `.\command\Start.cmd -Check`가 WSL, 창, 네트워크, usbipd를 살펴보고 고칠 점을 알려 줍니다. 모든 옵션: `-Help` 또는 [OPTIONS.md](OPTIONS.md)(영어).

## 📦 파일 형식

| 파일 | 처리 방법 |
| --- | --- |
| 📀 `.AppImage` | 그대로 실행합니다. FUSE나 libfuse2가 없으면 먼저 압축을 풉니다 |
| 🟣 `.deb` | 설치 없이 실행합니다. 부족한 패키지를 알려 주고 설치할지 묻습니다 |
| 🎩 `.rpm` | 설치 없이 실행합니다. 부족한 패키지를 알려 주고 설치할지 묻습니다 |
| 🏔️ `.pkg.tar.zst` | 설치 없이 실행합니다. 부족한 패키지를 알려 주고 설치할지 묻습니다 |
| 🗜️ `.tar.gz` `.tar.xz` `.zip` | 압축을 풀고 `.desktop` 파일에 있는 프로그램이나 압축 파일과 이름이 같은 프로그램을 시작합니다 |
| ⚙️ 프로그램 또는 스크립트 | 그대로 실행합니다 |

Snap과 Flatpak은 자체 서비스가 필요해 지원하지 않습니다. 패키지에 프로그램이 여러 개면 `-Entry usr/bin/tool`로 고르세요.

## 📸 실제 앱

<table>
<tr>
<td width="50%" valign="top"><img src="img/pistream.png" alt="PiStream · .rpm"><br><b>PiStream · .rpm</b></td>
<td width="50%" valign="top"><img src="img/keyscribe.png" alt="KeyScribe · .deb"><br><b>KeyScribe · .deb</b></td>
</tr>
</table>

[PiStream](https://github.com/d9911/PiStream)은 원주율을 계산하고 [KeyScribe](https://github.com/d9911/KeyScribe)는 실제 키 입력으로 글을 입력합니다. Testbench는 PiStream의 Linux 패키지 다섯 가지와 KeyScribe의 DEB를 설치 없이 실행했습니다. 화면은 Ubuntu 24.04에서 `wsl.exe` 대역 프로그램을 사용해 찍었습니다. HallJoy는 Windows 11에서 실제 USB 키보드로 확인했습니다.

## 🧠 작동 방식

```mermaid
flowchart LR
  A["Linux 파일"] --> B["WSL로 복사"] --> C["접근 권한 열기"] --> D["앱 실행"] --> E["로그와 결과"]
  U["USB 장치"] -- "usbipd" --> C
  D -. "닫으면 복귀" .-> U
  classDef file fill:#ffc145,stroke:#0d3b45,color:#0d3b45
  classDef step fill:#0d3b45,stroke:#ffc145,color:#ffffff
  classDef usb fill:#ff8a3d,stroke:#0d3b45,color:#0d3b45
  classDef done fill:#17a673,stroke:#0d3b45,color:#ffffff
  class A file
  class B,C,D step
  class U usb
  class E done
```

패키지는 설치되지 않습니다. OverlayFS로 `/usr`, `/opt`, `/etc` 위에 파일을 겹치며, 테스트하는 프로그램에만 보입니다. 숨은 도우미가 창이 닫히기를 기다리므로 콘솔을 X 버튼으로 닫아도 USB 장치가 돌아옵니다.

## 📈 실제 키 입력

<picture>
<source media="(prefers-color-scheme: dark)" srcset="img/press-dark.svg">
<img src="img/press-light.svg" width="760" alt="200밀리초 동안의 키 깊이와 스틱 위치">
</picture>

🔵 ● 키를 누른 깊이 🟠 ■ 게임패드 스틱이 움직인 정도

홀 효과 키보드의 키를 한 번 누른 기록입니다. 키를 게임패드로 바꾸는 [HallJoy](https://github.com/PashOK7/HallJoy)가 WSL 안에서 읽었으며, 점은 HallJoy 로그의 값입니다. 이때 가상 게임패드는 보고 1,769건을 받았고 지연은 0건이었으며, 측정값은 최대 335마이크로초 안에 도착했습니다. Linux 내부의 시간이며 USB와 Windows를 거치는 시간은 포함하지 않습니다.

## 🧩 프로젝트 설정

프로젝트 폴더에 `testbench.json`을 넣고 `.\command\Start.cmd ..\my-project`를 실행하세요. 경로는 그 폴더를 기준으로 하고 `*`는 최신 파일을 고릅니다. Testbench는 설정을 먼저 보여 주고 확인을 받은 뒤 사용합니다. 모든 키: [testbench.schema.json](../app/profiles/testbench.schema.json).

```json
{
  "app": "build/*.AppImage",
  "report": ["--version"],
  "usb": ["3151:5030"],
  "access": ["/dev/uinput"],
  "logs": ["~/.config/tool/*.log"]
}
```

| 키 | 의미 | 예 |
| --- | --- | --- |
| `app` | Linux 파일 | `"build/*.AppImage"` |
| `command` | 파일 대신 WSL에서 실행할 명령 | `"glxgears"` |
| `args` | 앱의 인수 | `["--debug"]` |
| `entry` | 패키지에 프로그램이 여러 개일 때 실행할 프로그램 | `"usr/bin/tool"` |
| `report` | 시작 전에 짧게 실행할 때 쓰는 인수 | `["--version"]` |
| `usb` | 제안할 USB 장치, VID:PID | `["3151:5030"]` |
| `access` | 추가로 접근을 열 장치 | `["/dev/uinput"]` |
| `modules` | 불러올 커널 모듈 | `["uinput"]` |
| `packages` | apt로 설치할 패키지 | `["libgtk-3-0"]` |
| `logs` | 실행 후 모을 파일 | `["~/.config/tool/*.log"]` |
| `terminal` | 입력을 받는 콘솔 프로그램이면 `true` | `true` |

내 컴퓨터에만 필요한 설정은 `app\profiles\local\name.json`에 두고 `.\command\Start.cmd name`으로 시작합니다. 이 폴더는 Git에 포함되지 않습니다. 전체 예: [app/profiles/halljoy.json](../app/profiles/halljoy.json)

## ✅ 자동 검사

```powershell
$env:WSL_TESTBENCH_NO_PAUSE = 1
.\command\Start.cmd ..\my-project\build\Tool.AppImage -NoUsb -Smoke 15 -Yes
```

성공하면 종료 코드가 0, 실패하면 1입니다. `-Yes`는 WSL 설정 변경과 패키지 설치를 포함한 모든 질문에 동의합니다. 파일을 여러 개 지정하거나 폴더에 `-All`을 붙이면 마지막 표에서 무엇이 통과했는지 볼 수 있습니다. 실행 폴더의 `result.json`에는 스크립트에서 쓸 같은 내용이 들어 있습니다. `-Picture`는 창을 저장해 지난 실행과 비교합니다. 메모리, 프로세서 시간, 네트워크 주소, 기록한 파일은 실행할 때마다 남습니다.

`-Inspect`는 시작하지 않고 패키지를 살펴봅니다: 메뉴 항목, 아이콘, 라이선스, 권한, 필요한 라이브러리와 배포판. `-InstallTest`는 Linux의 일회용 사본에 설치하고 지운 뒤 남은 것을 보여 줍니다.

## 🔒 컴퓨터에서 바뀌는 것

- **WSL 설정, 확인 후 변경.** Linux 창이 꺼져 있으면 `guiApplications=true`, 방화벽이 usbipd를 막으면 `networkingMode=mirrored`로 바꿉니다. 기존 `.wslconfig`는 옆에 보관합니다.
- **Linux 패키지, 확인 후 설치.** 패키지에 부족할 때만 설치합니다. `rpm2cpio` 같은 압축 해제 도구는 묻지 않고 설치합니다.
- **USB 공유.** Windows가 장치마다 한 번 관리자 권한을 요청합니다. 되돌리려면 `usbipd unbind --busid <id>`를 실행하세요.

## 💡 알아 두기

- ⌨️ USB 장치가 Linux에 있는 동안에는 Windows에서 작동하지 않습니다. 하나뿐인 키보드라면 마우스로 앱을 닫으세요. `command\ReturnUsb.cmd`를 실행하거나 케이블을 다시 꽂아도 돌아옵니다.
- 🛡️ 샌드박스가 아닙니다. 앱이 `/mnt`를 통해 Windows 드라이브를 읽을 수 있으니 믿을 수 있는 파일만 실행하세요.
- 🖥️ WSL에는 완전한 데스크톱, 트레이, 일반적인 GPU 드라이버가 없고 USB는 가상 네트워크를 거칩니다. 여기서 지연 시간을 재지 마세요.
- 🔁 WSL 화면 자체가 다시 시작되면 이를 알리고 앱을 한 번 더 실행합니다.
- 🌐 방화벽이나 VPN 때문에 Linux에서 인터넷에 연결할 수 없으면 부족한 패키지를 Windows를 통해 내려받을지 묻습니다.
- 🧹 결과와 패키지 사본은 지울 때까지 남습니다. `command\Clean.cmd`가 크기를 보여 주고 먼저 묻습니다.
- 🔏 로그에는 개인 정보가 있을 수 있습니다. 공유하기 전에 확인하세요.
- 🌍 메시지는 이 글과 같은 여덟 언어로 나옵니다.

## 🛠️ 기술

| 기술 | 하는 일 | 위치 |
| --- | --- | --- |
| <img alt="PowerShell" src="https://img.shields.io/badge/PowerShell-2D5FA8?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNNCA1bDcgNy03IDdNMTMgMTloNyIvPjwvc3ZnPg%3D%3D&amp;logoColor=white"> | 메뉴, USB, WSL 설정. Windows에 기본 포함된 버전으로 작동합니다 | [app/windows/testbench.ps1](../app/windows/testbench.ps1) |
| <img alt="Bash" src="https://img.shields.io/badge/Bash-2E7D4F?style=for-the-badge&amp;logo=gnubash&amp;logoColor=white"> | 앱의 압축을 풀어 시작하고 로그를 모읍니다 | [app/linux/testbench.sh](../app/linux/testbench.sh) |
| <img alt="WSL 2" src="https://img.shields.io/badge/WSL%202-0D3B45?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMyA1aDE4djEzSDN6TTMgOWgxOE03IDEzbDIgMS41MDAtMiAxLjUwMCIvPjwvc3ZnPg%3D%3D&amp;logoColor=white"> | 실제 커널과 창을 갖춘 Linux를 Windows에서 실행합니다 | [app/windows/testbench.ps1](../app/windows/testbench.ps1) |
| <img alt="usbipd-win" src="https://img.shields.io/badge/usbipd--win-B8560F?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMTIgMjFWNE05IDdsMy00IDMgNE0xMiAxN2wtNS0zdi0zTTEyIDE0bDUtM1Y4Ii8%2BPC9zdmc%2B&amp;logoColor=white"> | USB 장치를 Windows에서 Linux로 넘깁니다 | [app/windows/testbench.ps1](../app/windows/testbench.ps1) |
| <img alt="OverlayFS" src="https://img.shields.io/badge/OverlayFS-7A3B8F?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMTIgM2w5IDUtOSA1LTktNXpNMyAxM2w5IDUgOS01Ii8%2BPC9zdmc%2B&amp;logoColor=white"> | 설치하지 않고 한 프로그램에만 패키지 파일을 보여 줍니다 | [app/linux/overlay.sh](../app/linux/overlay.sh) |
| <img alt="JSON" src="https://img.shields.io/badge/JSON-4B5563?style=for-the-badge&amp;logo=json&amp;logoColor=white"> | 앱과 프로젝트 설정 | [app/profiles/halljoy.json](../app/profiles/halljoy.json) |

## 🗂️ 구조

| 위치 | 하는 일 |
| --- | --- |
| [command](../command) | 시작, USB 장치 되돌리기, 정리, 묶기, 검사 |
| [app/windows](../app/windows) | Windows 부분: 메뉴, USB, WSL 설정 |
| [app/linux](../app/linux) | Linux 부분: 압축 해제, 접근 권한, 로그 |
| [app/profiles](../app/profiles) | 앱 설정 |
| [docs](../docs) | 다른 언어로 된 이 문서와 그림 |
| [tools](../tools) | 묶기와 검사 79개 |
| `build` | 실행 결과와 ZIP, Git에는 포함되지 않음 |
| [Makefile](../Makefile) | 명령의 짧은 이름: `make help` |

`sh command/Check.command`는 Linux에서 `wsl.exe`와 `usbipd`의 대역 프로그램으로 실행됩니다. PowerShell 7, Python 3, `dpkg-deb`가 필요하고 USB 장치는 필요 없습니다.

## 👤 제작자와 라이선스

© 2026–2027 Denis Gutsuliak ([d9911.org](https://d9911.org/)). [MIT](../LICENSE).
