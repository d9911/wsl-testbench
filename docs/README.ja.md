<div align="center">

<img src="img/icon.svg" width="120" alt="">

# WSL Testbench

**あらゆる Linux アプリを Windows で起動し、本物の USB 機器をつなぐ**

🌐 [English](../README.md) · [Español](README.es.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [简体中文](README.zh.md) · **日本語** · [한국어](README.ko.md) · [Русский](README.ru.md)

<img alt="PowerShell" src="https://img.shields.io/badge/PowerShell-2D5FA8?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNNCA1bDcgNy03IDdNMTMgMTloNyIvPjwvc3ZnPg%3D%3D&amp;logoColor=white"> <img alt="Bash" src="https://img.shields.io/badge/Bash-2E7D4F?style=for-the-badge&amp;logo=gnubash&amp;logoColor=white"> <img alt="WSL 2" src="https://img.shields.io/badge/WSL%202-0D3B45?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMyA1aDE4djEzSDN6TTMgOWgxOE03IDEzbDIgMS41MDAtMiAxLjUwMCIvPjwvc3ZnPg%3D%3D&amp;logoColor=white"> <img alt="usbipd-win" src="https://img.shields.io/badge/usbipd--win-B8560F?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMTIgMjFWNE05IDdsMy00IDMgNE0xMiAxN2wtNS0zdi0zTTEyIDE0bDUtM1Y4Ii8%2BPC9zdmc%2B&amp;logoColor=white"> <img alt="OverlayFS" src="https://img.shields.io/badge/OverlayFS-7A3B8F?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMTIgM2w5IDUtOSA1LTktNXpNMyAxM2w5IDUgOS01Ii8%2BPC9zdmc%2B&amp;logoColor=white"> <img alt="Wayland + X11" src="https://img.shields.io/badge/Wayland%20%2B%20X11-8A6100?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMyA0aDE4djEySDN6TTggMjFoOE0xMiAxNnY1Ii8%2BPC9zdmc%2B&amp;logoColor=white"> <img alt="JSON" src="https://img.shields.io/badge/JSON-4B5563?style=for-the-badge&amp;logo=json&amp;logoColor=white">

<img src="img/demo.gif" width="760" alt="PowerShell で 5 つのパッケージが入ったフォルダーを開き、PiStream を .rpm から起動し、続いて HallJoy が USB キーボードを受け取って返す様子">

</div>

Windows パソコンで Linux 版をビルドしていて、利用者より先に動作を確かめたい方のためのツールです。ファイルを `command\Start.cmd` にドロップすると、Testbench が WSL で開き、選んだ USB 機器を接続し、ログを保存して `PASS` か `FAIL` を表示します。

## ✨ できること

<table>
<tr>
<td width="33%" valign="top"><h3>📦 パッケージを実行</h3>AppImage、DEB、RPM、Arch パッケージ、アーカイブをインストールせずに起動します</td>
<td width="33%" valign="top"><h3>🔌 USB を接続</h3>キーボード、基板、シリアルアダプターを Linux に渡し、ウィンドウを閉じると元に戻します</td>
<td width="33%" valign="top"><h3>🔑 アクセスを許可</h3>選んだ機器だけを Linux ユーザーに開放し、ディスクは開放しません</td>
</tr>
<tr>
<td width="33%" valign="top"><h3>📁 プロジェクトに対応</h3>ファイル、フォルダー、独自の設定を持つプロジェクトを、絶対パスでも相対パスでも指定できます</td>
<td width="33%" valign="top"><h3>🧪 自動でテスト</h3><code>-Smoke 15</code> はアプリが 15 秒間動き続けるかを確かめ、終了コードを返します</td>
<td width="33%" valign="top"><h3>📝 記録を残す</h3>出力、ログ、結果を実行ごとに別のフォルダーへ保存します</td>
</tr>
</table>

## 🚀 使い方

[**ZIP をダウンロード**](https://github.com/d9911/wsl-testbench/releases/latest/download/wsl-testbench.zip)して展開します。Testbench 自体のインストールは不要です。

Windows 11 が必要です。2 行目のコマンドは USB 機器を使う場合だけ必要です。

```powershell
wsl --install
winget install --exact dorssel.usbipd-win
```

ファイルやフォルダーを `command\Start.cmd` にドロップするか、開いて選びます。ターミナルからも使えます。

```powershell
.\command\Start.cmd C:\Downloads\Tool-x86_64.AppImage   # 絶対パス
.\command\Start.cmd ..\my-project                        # フォルダー内の最新パッケージ
.\command\Start.cmd ..\my-project\build\tool.deb        # 相対パス
.\command\Start.cmd .\tool.rpm -Usb 3151:5030           # USB 機器を接続
.\command\Start.cmd -Command "glxgears" -NoUsb          # WSL 内のコマンド
.\command\Start.cmd ..\my-project\build -All -NoUsb     # フォルダー内の全パッケージ、結果は一つの表
.\command\Start.cmd .\htop.deb -Terminal               # コンソールアプリ
```

相対パスは現在のフォルダーが基準です。フォルダーに複数のパッケージがあるときは、新しい順に一覧を表示します。

起動しないときは `.\command\Start.cmd -Check` が WSL、ウィンドウ、ネットワーク、usbipd を調べ、直し方を示します。全オプション：`-Help` または [OPTIONS.md](OPTIONS.md)（英語）。

## 📦 対応形式

| ファイル | 動作 |
| --- | --- |
| 📀 `.AppImage` | そのまま実行します。FUSE か libfuse2 がない場合は先に展開します |
| 🟣 `.deb` | インストールせずに実行します。足りないパッケージを示し、インストールするか確認します |
| 🎩 `.rpm` | インストールせずに実行します。足りないパッケージを示し、インストールするか確認します |
| 🏔️ `.pkg.tar.zst` | インストールせずに実行します。足りないパッケージを示し、インストールするか確認します |
| 🗜️ `.tar.gz` `.tar.xz` `.zip` | 展開して、`.desktop` ファイルにあるプログラム、またはアーカイブと同じ名前のプログラムを起動します |
| ⚙️ プログラムまたはスクリプト | そのまま実行します |

Snap と Flatpak は専用のサービスが必要なため、対応していません。複数のプログラムを含むパッケージでは `-Entry usr/bin/tool` で選びます。

## 📸 実際のアプリ

<table>
<tr>
<td width="50%" valign="top"><img src="img/pistream.png" alt="PiStream · .rpm"><br><b>PiStream · .rpm</b></td>
<td width="50%" valign="top"><img src="img/keyscribe.png" alt="KeyScribe · .deb"><br><b>KeyScribe · .deb</b></td>
</tr>
</table>

[PiStream](https://github.com/d9911/PiStream) は円周率を計算し、[KeyScribe](https://github.com/d9911/KeyScribe) は実際のキー入力で文章を打ちます。Testbench は PiStream の Linux 用パッケージ 5 種類すべてと KeyScribe の DEB を、インストールせずに起動しました。画像は Ubuntu 24.04 上で、`wsl.exe` の代役を使って撮影したものです。HallJoy は Windows 11 と実際の USB キーボードで確認しました。

## 🧠 しくみ

```mermaid
flowchart LR
  A["Linux のファイル"] --> B["WSL へコピー"] --> C["アクセスを許可"] --> D["アプリを起動"] --> E["ログと結果"]
  U["USB 機器"] -- "usbipd" --> C
  D -. "閉じると戻る" .-> U
  classDef file fill:#ffc145,stroke:#0d3b45,color:#0d3b45
  classDef step fill:#0d3b45,stroke:#ffc145,color:#ffffff
  classDef usb fill:#ff8a3d,stroke:#0d3b45,color:#0d3b45
  classDef done fill:#17a673,stroke:#0d3b45,color:#ffffff
  class A file
  class B,C,D step
  class U usb
  class E done
```

パッケージはインストールしません。OverlayFS で `/usr`、`/opt`、`/etc` に重ね、テスト対象のプログラムだけに見せます。ウィンドウが閉じるのを裏で待つ補助プロセスがあるので、コンソールを X ボタンで閉じても USB 機器は戻ります。

## 📈 実際のキー入力

<picture>
<source media="(prefers-color-scheme: dark)" srcset="img/press-dark.svg">
<img src="img/press-light.svg" width="760" alt="200 ミリ秒間のキーの深さとスティックの位置">
</picture>

🔵 ● キーを押した深さ 🟠 ■ ゲームパッドのスティックの動き

磁気式キーボードのキーを 1 回押した記録です。キーをゲームパッドに変える [HallJoy](https://github.com/PashOK7/HallJoy) が WSL 内で読み取りました。点はそのログの値です。このとき仮想ゲームパッドには 1,769 件のレポートが届き、遅れは 0 件、読み取りから到達までは最大 335 マイクロ秒でした。これは Linux 内の時間で、USB と Windows を通る時間は含みません。

## 🧩 プロジェクト用の設定

プロジェクトのフォルダーに `testbench.json` を置き、`.\command\Start.cmd ..\my-project` を実行します。パスはそのフォルダーが基準で、`*` は最新のファイルを選びます。Testbench は設定を表示し、確認してから使います。全キー：[testbench.schema.json](../app/profiles/testbench.schema.json)。

```json
{
  "app": "build/*.AppImage",
  "report": ["--version"],
  "usb": ["3151:5030"],
  "access": ["/dev/uinput"],
  "logs": ["~/.config/tool/*.log"]
}
```

| キー | 意味 | 例 |
| --- | --- | --- |
| `app` | Linux のファイル | `"build/*.AppImage"` |
| `command` | ファイルの代わりに WSL で実行するコマンド | `"glxgears"` |
| `args` | アプリの引数 | `["--debug"]` |
| `entry` | 複数のプログラムがあるパッケージで起動するもの | `"usr/bin/tool"` |
| `report` | 起動前に短く実行するときの引数 | `["--version"]` |
| `usb` | 候補にする USB 機器（VID:PID） | `["3151:5030"]` |
| `access` | ほかにアクセスを許可する機器 | `["/dev/uinput"]` |
| `modules` | 読み込むカーネルモジュール | `["uinput"]` |
| `packages` | apt で入れるパッケージ | `["libgtk-3-0"]` |
| `logs` | 実行後に集めるファイル | `["~/.config/tool/*.log"]` |
| `terminal` | 入力を求めるコンソールアプリでは `true` | `true` |

自分のパソコンだけの設定は `app\profiles\local\name.json` に置き、`.\command\Start.cmd name` で起動します。このフォルダーは Git に入りません。完全な例: [app/profiles/halljoy.json](../app/profiles/halljoy.json)

## ✅ 自動チェック

```powershell
$env:WSL_TESTBENCH_NO_PAUSE = 1
.\command\Start.cmd ..\my-project\build\Tool.AppImage -NoUsb -Smoke 15 -Yes
```

終了コードは成功なら 0、失敗なら 1 です。`-Yes` は、WSL の設定変更やパッケージのインストールを含むすべての質問に同意します。複数のファイルを指定するか、フォルダーに `-All` を付けると、最後の表でどれが合格したか分かります。実行ごとのフォルダーにある `result.json` には、スクリプト用に同じ内容が入っています。`-Picture` はウィンドウを保存し、前回と比べます。メモリ、プロセッサ時間、通信先、書き込んだファイルは毎回記録されます。

`-Inspect` は起動せずにパッケージを調べます：メニュー項目、アイコン、ライセンス、権限、必要なライブラリとディストリビューション。`-InstallTest` は Linux の使い捨てコピーで導入と削除を行い、残ったものを示します。

## 🔒 パソコンに加える変更

- **WSL の設定（確認後）。** Linux のウィンドウが無効なら `guiApplications=true`、ファイアウォールが usbipd を遮るなら `networkingMode=mirrored` にします。元の `.wslconfig` は隣に残します。
- **Linux のパッケージ（確認後）。** パッケージに足りない場合に入れます。`rpm2cpio` などの展開ツールは確認なしで入れます。
- **USB の共有。** 機器ごとに一度だけ管理者権限を求められます。元に戻すには `usbipd unbind --busid <id>` を実行します。

## 💡 知っておきたいこと

- ⌨️ USB 機器は Linux で使用中、Windows では使えません。唯一のキーボードなら、マウスでアプリを閉じてください。`command\ReturnUsb.cmd` やケーブルの差し直しでも戻ります。
- 🛡️ サンドボックスではありません。アプリは `/mnt` から Windows のドライブを読めます。信頼できるファイルだけを実行してください。
- 🖥️ WSL には完全なデスクトップ、トレイ、通常の GPU ドライバーがなく、USB は仮想ネットワークを通ります。ここで遅延を測らないでください。
- 🔁 WSL の画面そのものが再起動した場合は、その旨を表示し、アプリをもう一度だけ起動します。
- 🌐 ファイアウォールや VPN などで Linux からインターネットに接続できない場合は、足りないパッケージを Windows 経由でダウンロードするか確認します。
- 🧹 結果とパッケージのコピーは削除するまで残ります。`command\Clean.cmd` がサイズを表示し、確認してから削除します。
- 🔏 ログには個人的な情報が含まれることがあります。共有する前に確認してください。
- 🌍 メッセージはこの文書と同じ八つの言語です。

## 🛠️ 使用技術

| 技術 | 役割 | 場所 |
| --- | --- | --- |
| <img alt="PowerShell" src="https://img.shields.io/badge/PowerShell-2D5FA8?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNNCA1bDcgNy03IDdNMTMgMTloNyIvPjwvc3ZnPg%3D%3D&amp;logoColor=white"> | メニュー、USB、WSL の設定。Windows 標準の版で動きます | [app/windows/testbench.ps1](../app/windows/testbench.ps1) |
| <img alt="Bash" src="https://img.shields.io/badge/Bash-2E7D4F?style=for-the-badge&amp;logo=gnubash&amp;logoColor=white"> | アプリを展開して起動し、ログを集めます | [app/linux/testbench.sh](../app/linux/testbench.sh) |
| <img alt="WSL 2" src="https://img.shields.io/badge/WSL%202-0D3B45?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMyA1aDE4djEzSDN6TTMgOWgxOE03IDEzbDIgMS41MDAtMiAxLjUwMCIvPjwvc3ZnPg%3D%3D&amp;logoColor=white"> | 本物のカーネルとウィンドウを備えた Linux を Windows で動かします | [app/windows/testbench.ps1](../app/windows/testbench.ps1) |
| <img alt="usbipd-win" src="https://img.shields.io/badge/usbipd--win-B8560F?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMTIgMjFWNE05IDdsMy00IDMgNE0xMiAxN2wtNS0zdi0zTTEyIDE0bDUtM1Y4Ii8%2BPC9zdmc%2B&amp;logoColor=white"> | USB 機器を Windows から Linux に渡します | [app/windows/testbench.ps1](../app/windows/testbench.ps1) |
| <img alt="OverlayFS" src="https://img.shields.io/badge/OverlayFS-7A3B8F?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMTIgM2w5IDUtOSA1LTktNXpNMyAxM2w5IDUgOS01Ii8%2BPC9zdmc%2B&amp;logoColor=white"> | インストールせずに、1 つのプログラムだけにパッケージのファイルを見せます | [app/linux/overlay.sh](../app/linux/overlay.sh) |
| <img alt="JSON" src="https://img.shields.io/badge/JSON-4B5563?style=for-the-badge&amp;logo=json&amp;logoColor=white"> | アプリとプロジェクトの設定 | [app/profiles/halljoy.json](../app/profiles/halljoy.json) |

## 🗂️ 構成

| 場所 | 役割 |
| --- | --- |
| [command](../command) | 起動、USB 機器の返却、掃除、パッケージ作成、チェック |
| [app/windows](../app/windows) | Windows 側: メニュー、USB、WSL の設定 |
| [app/linux](../app/linux) | Linux 側: 展開、アクセス許可、ログ |
| [app/profiles](../app/profiles) | アプリの設定 |
| [docs](../docs) | ほかの言語版と画像 |
| [tools](../tools) | パッケージ作成と 79 項目のチェック |
| `build` | 実行結果と ZIP。Git には入りません |
| [Makefile](../Makefile) | コマンドの短い名前: `make help` |

`sh command/Check.command` は Linux 上で、`wsl.exe` と `usbipd` の代役を使って動きます。PowerShell 7、Python 3、`dpkg-deb` が必要で、USB 機器は不要です。

## 👤 作者とライセンス

© 2026–2027 Denis Gutsuliak ([d9911.org](https://d9911.org/)). [MIT](../LICENSE).
