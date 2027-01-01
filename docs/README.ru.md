<div align="center">

<img src="img/icon.svg" width="120" alt="">

# WSL Testbench

**Запускает любую Linux-программу в Windows и даёт ей настоящее USB-устройство**

🌐 [English](../README.md) · [Español](README.es.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [简体中文](README.zh.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · **Русский**

<img alt="PowerShell" src="https://img.shields.io/badge/PowerShell-2D5FA8?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNNCA1bDcgNy03IDdNMTMgMTloNyIvPjwvc3ZnPg%3D%3D&amp;logoColor=white"> <img alt="Bash" src="https://img.shields.io/badge/Bash-2E7D4F?style=for-the-badge&amp;logo=gnubash&amp;logoColor=white"> <img alt="WSL 2" src="https://img.shields.io/badge/WSL%202-0D3B45?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMyA1aDE4djEzSDN6TTMgOWgxOE03IDEzbDIgMS41MDAtMiAxLjUwMCIvPjwvc3ZnPg%3D%3D&amp;logoColor=white"> <img alt="usbipd-win" src="https://img.shields.io/badge/usbipd--win-B8560F?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMTIgMjFWNE05IDdsMy00IDMgNE0xMiAxN2wtNS0zdi0zTTEyIDE0bDUtM1Y4Ii8%2BPC9zdmc%2B&amp;logoColor=white"> <img alt="OverlayFS" src="https://img.shields.io/badge/OverlayFS-7A3B8F?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMTIgM2w5IDUtOSA1LTktNXpNMyAxM2w5IDUgOS01Ii8%2BPC9zdmc%2B&amp;logoColor=white"> <img alt="Wayland + X11" src="https://img.shields.io/badge/Wayland%20%2B%20X11-8A6100?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMyA0aDE4djEySDN6TTggMjFoOE0xMiAxNnY1Ii8%2BPC9zdmc%2B&amp;logoColor=white"> <img alt="JSON" src="https://img.shields.io/badge/JSON-4B5563?style=for-the-badge&amp;logo=json&amp;logoColor=white">

<img src="img/demo.gif" width="760" alt="В PowerShell открывается папка с пятью пакетами, PiStream запускается из .rpm, затем HallJoy получает USB-клавиатуру и возвращает её">

</div>

Вы собираете версию для Linux на компьютере с Windows и хотите проверить её раньше пользователей. Перетащите файл на `command\Start.cmd`: Testbench откроет его в WSL, подключит выбранное USB-устройство, сохранит журналы и ответит `PASS` или `FAIL`.

## ✨ Что умеет

<table>
<tr>
<td width="33%" valign="top"><h3>📦 Запускает пакеты</h3>AppImage, DEB, RPM, пакеты Arch и архивы работают без установки</td>
<td width="33%" valign="top"><h3>🔌 Подключает USB</h3>клавиатура, плата или переходник переходят в Linux и возвращаются, когда вы закрываете окно</td>
<td width="33%" valign="top"><h3>🔑 Открывает доступ</h3>вашему пользователю Linux доступно только выбранное устройство, диски остаются закрытыми</td>
</tr>
<tr>
<td width="33%" valign="top"><h3>📁 Понимает проекты</h3>укажите файл, папку или проект со своими настройками, путь может быть полным или относительным</td>
<td width="33%" valign="top"><h3>🧪 Проверяет сам</h3><code>-Smoke 15</code> проверяет, что программа продержалась 15 секунд, и возвращает код выхода</td>
<td width="33%" valign="top"><h3>📝 Хранит результаты</h3>вывод, журналы и итог каждого запуска лежат в отдельной папке</td>
</tr>
</table>

## 🚀 Запуск

[**Скачайте ZIP**](https://github.com/d9911/wsl-testbench/releases/latest/download/wsl-testbench.zip) и распакуйте. Сам Testbench устанавливать не нужно.

Нужна Windows 11. Вторая команда нужна только для USB-устройств:

```powershell
wsl --install
winget install --exact dorssel.usbipd-win
```

Перетащите файл или папку на `command\Start.cmd`, откройте его и выберите или используйте терминал:

```powershell
.\command\Start.cmd C:\Downloads\Tool-x86_64.AppImage   # полный путь
.\command\Start.cmd ..\my-project                        # самый новый пакет в папке
.\command\Start.cmd ..\my-project\build\tool.deb        # относительный путь
.\command\Start.cmd .\tool.rpm -Usb 3151:5030           # с USB-устройством
.\command\Start.cmd -Command "glxgears" -NoUsb          # команда внутри WSL
.\command\Start.cmd ..\my-project\build -All -NoUsb     # все пакеты папки, итог одной таблицей
.\command\Start.cmd .\htop.deb -Terminal               # консольная программа
```

Относительные пути считаются от текущей папки. Если пакетов в папке несколько, Testbench покажет их список, самый новый первым.

Что-то не запускается? `.\command\Start.cmd -Check` осмотрит WSL, окна, сеть и usbipd и подскажет, что исправить. Все параметры: `-Help` или [OPTIONS.md](OPTIONS.md) (на английском).

## 📦 Форматы файлов

| Файл | Что происходит |
| --- | --- |
| 📀 `.AppImage` | Запускается как есть. Если нет FUSE или libfuse2, сначала распаковывается |
| 🟣 `.deb` | Запускается без установки. Testbench покажет, каких пакетов не хватает, и предложит их поставить |
| 🎩 `.rpm` | Запускается без установки. Testbench покажет, каких пакетов не хватает, и предложит их поставить |
| 🏔️ `.pkg.tar.zst` | Запускается без установки. Testbench покажет, каких пакетов не хватает, и предложит их поставить |
| 🗜️ `.tar.gz` `.tar.xz` `.zip` | Распаковывается, запускается программа из файла `.desktop` или та, что названа как архив |
| ⚙️ Программа или скрипт | Запускается как есть |

Snap и Flatpak требуют своих служб и не поддерживаются. Если в пакете несколько программ, выберите нужную: `-Entry usr/bin/tool`.

## 📸 Настоящие программы

<table>
<tr>
<td width="50%" valign="top"><img src="img/pistream.png" alt="PiStream · .rpm"><br><b>PiStream · .rpm</b></td>
<td width="50%" valign="top"><img src="img/keyscribe.png" alt="KeyScribe · .deb"><br><b>KeyScribe · .deb</b></td>
</tr>
</table>

[PiStream](https://github.com/d9911/PiStream) вычисляет знаки числа π, [KeyScribe](https://github.com/d9911/KeyScribe) набирает текст настоящими нажатиями клавиш. Testbench запустил все пять Linux-пакетов PiStream и DEB KeyScribe без установки. Снимки сделаны в Ubuntu 24.04 с заменителем `wsl.exe`. HallJoy проверен в Windows 11 с настоящей USB-клавиатурой.

## 🧠 Как это работает

```mermaid
flowchart LR
  A["Linux-файл"] --> B["Копия в WSL"] --> C["Открыть доступ"] --> D["Запустить программу"] --> E["Журналы и итог"]
  U["USB-устройство"] -- "usbipd" --> C
  D -. "возвращается после закрытия" .-> U
  classDef file fill:#ffc145,stroke:#0d3b45,color:#0d3b45
  classDef step fill:#0d3b45,stroke:#ffc145,color:#ffffff
  classDef usb fill:#ff8a3d,stroke:#0d3b45,color:#0d3b45
  classDef done fill:#17a673,stroke:#0d3b45,color:#ffffff
  class A file
  class B,C,D step
  class U usb
  class E done
```

Пакет не устанавливается. Его файлы накладываются поверх `/usr`, `/opt` и `/etc` через OverlayFS, и видит их там только проверяемая программа. Скрытый помощник ждёт, когда закроется окно, поэтому USB-устройство вернётся, даже если закрыть консоль крестиком.

## 📈 Настоящее нажатие клавиши

<picture>
<source media="(prefers-color-scheme: dark)" srcset="img/press-dark.svg">
<img src="img/press-light.svg" width="760" alt="Ход клавиши и положение стика за 200 мс">
</picture>

🔵 ● насколько нажата клавиша 🟠 ■ насколько отклонён стик геймпада

Одно нажатие на магнитной клавиатуре. Его прочитал внутри WSL [HallJoy](https://github.com/PashOK7/HallJoy), который превращает клавиши в геймпад. Точки взяты из его журнала. За тот запуск виртуальный геймпад получил 1769 отчётов, опоздавших не было, а данные доходили до него не дольше чем за 335 мкс. Это время внутри Linux, путь через USB и Windows в него не входит.

## 🧩 Настройки для вашего проекта

Положите `testbench.json` в папку проекта и запустите `.\command\Start.cmd ..\my-project`. Пути в нём считаются от этой папки, а `*` выбирает самый новый файл. Testbench покажет эти настройки и спросит, прежде чем их применить. Все ключи: [testbench.schema.json](../app/profiles/testbench.schema.json).

```json
{
  "app": "build/*.AppImage",
  "report": ["--version"],
  "usb": ["3151:5030"],
  "access": ["/dev/uinput"],
  "logs": ["~/.config/tool/*.log"]
}
```

| Ключ | Значение | Пример |
| --- | --- | --- |
| `app` | Linux-файл | `"build/*.AppImage"` |
| `command` | команда внутри WSL вместо файла | `"glxgears"` |
| `args` | аргументы программы | `["--debug"]` |
| `entry` | программа внутри пакета, если их несколько | `"usr/bin/tool"` |
| `report` | аргументы короткого запуска перед стартом | `["--version"]` |
| `usb` | USB-устройства, которые предлагать, VID:PID | `["3151:5030"]` |
| `access` | другие устройства, к которым нужен доступ | `["/dev/uinput"]` |
| `modules` | модули ядра, которые загрузить | `["uinput"]` |
| `packages` | пакеты, которые поставить через apt | `["libgtk-3-0"]` |
| `logs` | файлы, которые собрать после запуска | `["~/.config/tool/*.log"]` |
| `terminal` | `true` для консольной программы, которая задаёт вопросы | `true` |

Настройки только для вашего компьютера кладите в `app\profiles\local\name.json`, запуск: `.\command\Start.cmd name`. Эта папка не попадает в Git. Полный пример: [app/profiles/halljoy.json](../app/profiles/halljoy.json).

## ✅ Автоматическая проверка

```powershell
$env:WSL_TESTBENCH_NO_PAUSE = 1
.\command\Start.cmd ..\my-project\build\Tool.AppImage -NoUsb -Smoke 15 -Yes
```

Код выхода 0 означает успех, 1 означает ошибку. `-Yes` соглашается на все вопросы, в том числе на изменение настроек WSL и установку пакетов. Укажите несколько файлов или добавьте `-All` для папки: в конце таблица покажет, какие прошли. В папке запуска лежит `result.json` с теми же данными для скриптов. `-Picture` сохраняет окно и сравнивает его с прошлым запуском. Память, время процессора, сетевые адреса и записанные файлы сохраняются при каждом запуске.

`-Inspect` осматривает пакет без запуска: пункт меню, значок, лицензию, права, нужные библиотеки и дистрибутивы. `-InstallTest` ставит и удаляет его в одноразовой копии вашего Linux и показывает, что осталось.

## 🔒 Что меняется на компьютере

- **Настройки WSL, после вопроса.** `guiApplications=true`, если окна Linux отключены, и `networkingMode=mirrored`, если брандмауэр мешает usbipd. Прежний `.wslconfig` сохраняется рядом.
- **Пакеты в вашем Linux, после вопроса,** если их не хватает проверяемому пакету. Распаковщик, например `rpm2cpio`, ставится без вопроса.
- **Передача USB.** Windows один раз спросит права администратора для каждого устройства. Отменить: `usbipd unbind --busid <номер>`.

## 💡 Полезно знать

- ⌨️ Пока USB-устройство в Linux, в Windows оно не работает. Если это ваша единственная клавиатура, закройте программу мышью. Вернуть её можно и через `command\ReturnUsb.cmd` или переподключив кабель.
- 🛡️ Это не песочница. Программа может читать диски Windows через `/mnt`, поэтому запускайте только файлы, которым доверяете.
- 🖥️ В WSL нет полноценного рабочего стола, трея и обычных драйверов видеокарты, а USB идёт через виртуальную сеть. Задержку здесь не измеряйте.
- 🔁 Если перезапустится сам экран WSL, Testbench сообщит об этом и запустит программу ещё раз.
- 🌐 Если у Linux нет доступа в интернет, например из-за брандмауэра или VPN, Testbench предложит скачать недостающие пакеты через Windows.
- 🧹 Результаты и копии пакетов хранятся, пока вы их не удалите: `command\Clean.cmd` покажет их размер и сначала спросит.
- 🔏 В журналах могут быть личные данные. Просмотрите их перед отправкой.
- 🌍 Сообщения есть на всех восьми языках этого текста.

## 🛠️ Технологии

| Технология | Что делает | Где |
| --- | --- | --- |
| <img alt="PowerShell" src="https://img.shields.io/badge/PowerShell-2D5FA8?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNNCA1bDcgNy03IDdNMTMgMTloNyIvPjwvc3ZnPg%3D%3D&amp;logoColor=white"> | меню, USB и настройки WSL; хватает версии, встроенной в Windows | [app/windows/testbench.ps1](../app/windows/testbench.ps1) |
| <img alt="Bash" src="https://img.shields.io/badge/Bash-2E7D4F?style=for-the-badge&amp;logo=gnubash&amp;logoColor=white"> | распаковывает и запускает программу, собирает журналы | [app/linux/testbench.sh](../app/linux/testbench.sh) |
| <img alt="WSL 2" src="https://img.shields.io/badge/WSL%202-0D3B45?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMyA1aDE4djEzSDN6TTMgOWgxOE03IDEzbDIgMS41MDAtMiAxLjUwMCIvPjwvc3ZnPg%3D%3D&amp;logoColor=white"> | Linux с настоящим ядром и окнами внутри Windows | [app/windows/testbench.ps1](../app/windows/testbench.ps1) |
| <img alt="usbipd-win" src="https://img.shields.io/badge/usbipd--win-B8560F?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMTIgMjFWNE05IDdsMy00IDMgNE0xMiAxN2wtNS0zdi0zTTEyIDE0bDUtM1Y4Ii8%2BPC9zdmc%2B&amp;logoColor=white"> | передаёт USB-устройство из Windows в Linux | [app/windows/testbench.ps1](../app/windows/testbench.ps1) |
| <img alt="OverlayFS" src="https://img.shields.io/badge/OverlayFS-7A3B8F?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMTIgM2w5IDUtOSA1LTktNXpNMyAxM2w5IDUgOS01Ii8%2BPC9zdmc%2B&amp;logoColor=white"> | показывает файлы пакета одной программе, не устанавливая их | [app/linux/overlay.sh](../app/linux/overlay.sh) |
| <img alt="JSON" src="https://img.shields.io/badge/JSON-4B5563?style=for-the-badge&amp;logo=json&amp;logoColor=white"> | настройки программ и проектов | [app/profiles/halljoy.json](../app/profiles/halljoy.json) |

## 🗂️ Структура

| Где | Что делает |
| --- | --- |
| [command](../command) | запуск, возврат USB, очистка, упаковка, проверка |
| [app/windows](../app/windows) | часть для Windows: меню, USB, настройки WSL |
| [app/linux](../app/linux) | часть для Linux: распаковка, доступ, журналы |
| [app/profiles](../app/profiles) | настройки программ |
| [docs](../docs) | этот текст на других языках, картинки |
| [tools](../tools) | упаковка и 79 проверок |
| `build` | результаты запусков и ZIP, в Git не попадает |
| [Makefile](../Makefile) | короткие имена команд: `make help` |

`sh command/Check.command` работает в Linux с заменителями `wsl.exe` и `usbipd`. Нужны PowerShell 7, Python 3 и `dpkg-deb`, USB-устройства не нужны.

## 👤 Автор и лицензия

© 2026–2027 Denis Gutsuliak ([d9911.org](https://d9911.org/)). [MIT](../LICENSE).
