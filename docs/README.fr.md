<div align="center">

<img src="img/icon.svg" width="120" alt="">

# WSL Testbench

**Lancez n’importe quelle application Linux sous Windows, avec un vrai périphérique USB**

🌐 [English](../README.md) · [Español](README.es.md) · [Deutsch](README.de.md) · **Français** · [简体中文](README.zh.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Русский](README.ru.md)

<img alt="PowerShell" src="https://img.shields.io/badge/PowerShell-2D5FA8?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNNCA1bDcgNy03IDdNMTMgMTloNyIvPjwvc3ZnPg%3D%3D&amp;logoColor=white"> <img alt="Bash" src="https://img.shields.io/badge/Bash-2E7D4F?style=for-the-badge&amp;logo=gnubash&amp;logoColor=white"> <img alt="WSL 2" src="https://img.shields.io/badge/WSL%202-0D3B45?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMyA1aDE4djEzSDN6TTMgOWgxOE03IDEzbDIgMS41MDAtMiAxLjUwMCIvPjwvc3ZnPg%3D%3D&amp;logoColor=white"> <img alt="usbipd-win" src="https://img.shields.io/badge/usbipd--win-B8560F?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMTIgMjFWNE05IDdsMy00IDMgNE0xMiAxN2wtNS0zdi0zTTEyIDE0bDUtM1Y4Ii8%2BPC9zdmc%2B&amp;logoColor=white"> <img alt="OverlayFS" src="https://img.shields.io/badge/OverlayFS-7A3B8F?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMTIgM2w5IDUtOSA1LTktNXpNMyAxM2w5IDUgOS01Ii8%2BPC9zdmc%2B&amp;logoColor=white"> <img alt="Wayland + X11" src="https://img.shields.io/badge/Wayland%20%2B%20X11-8A6100?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMyA0aDE4djEySDN6TTggMjFoOE0xMiAxNnY1Ii8%2BPC9zdmc%2B&amp;logoColor=white"> <img alt="JSON" src="https://img.shields.io/badge/JSON-4B5563?style=for-the-badge&amp;logo=json&amp;logoColor=white">

<img src="img/demo.gif" width="760" alt="Un .deb démarre depuis PowerShell, sa fenêtre s’ouvre, puis le périphérique USB revient dans Windows">

</div>

Vous compilez pour Linux sur un ordinateur Windows et voulez voir le résultat fonctionner avant vos utilisateurs. Déposez le fichier sur `Start.cmd` : Testbench l’ouvre dans WSL, connecte le périphérique USB choisi, enregistre les journaux et répond `PASS` ou `FAIL`.

## ✨ Ce qu’il sait faire

<table>
<tr>
<td width="33%" valign="top"><h3>📦 Lance les paquets</h3>AppImage, DEB, RPM, paquets Arch et archives démarrent sans être installés</td>
<td width="33%" valign="top"><h3>🔌 Connecte l’USB</h3>un clavier, une carte ou un adaptateur série passe à Linux et revient quand vous fermez la fenêtre</td>
<td width="33%" valign="top"><h3>🔑 Ouvre l’accès</h3>seul le périphérique choisi devient accessible à votre utilisateur Linux, les disques restent fermés</td>
</tr>
<tr>
<td width="33%" valign="top"><h3>📁 Comprend les projets</h3>indiquez un fichier, un dossier ou un projet avec ses propres réglages, par chemin complet ou relatif</td>
<td width="33%" valign="top"><h3>🧪 Teste tout seul</h3><code>-Smoke 15</code> vérifie que l’application tient 15 secondes et renvoie un code de sortie</td>
<td width="33%" valign="top"><h3>📝 Garde des preuves</h3>la sortie, les journaux et le résultat de chaque lancement ont leur propre dossier</td>
</tr>
</table>

## 🚀 Démarrage

Il vous faut Windows 11. La seconde commande ne sert qu’aux périphériques USB :

```powershell
wsl --install
winget install --exact dorssel.usbipd-win
```

Déposez un fichier ou un dossier sur `Start.cmd`, ouvrez-le et choisissez, ou utilisez un terminal :

```powershell
.\Start.cmd C:\Downloads\Tool-x86_64.AppImage   # chemin complet
.\Start.cmd ..\my-project                        # le paquet le plus récent d’un dossier
.\Start.cmd ..\my-project\build\tool.deb        # chemin relatif
.\Start.cmd .\tool.rpm -Usb 3151:5030           # avec un périphérique USB
.\Start.cmd -Command "glxgears" -NoUsb          # une commande dans WSL
```

Les chemins relatifs partent du dossier courant. Si un dossier contient plusieurs paquets, Testbench les affiche en commençant par le plus récent.

## 📦 Formats de fichiers

| Fichier | Ce qui se passe |
| --- | --- |
| 📀 `.AppImage` | S’exécute tel quel. Si FUSE ou libfuse2 manque, il est d’abord décompressé |
| 🟣 `.deb` | S’exécute sans installation. Testbench indique les paquets manquants et propose de les installer |
| 🎩 `.rpm` | S’exécute sans installation, les bibliothèques manquantes sont indiquées |
| 🏔️ `.pkg.tar.zst` | S’exécute sans installation, les bibliothèques manquantes sont indiquées |
| 🗜️ `.tar.gz` `.tar.xz` `.zip` | Est décompressé, puis le programme du fichier `.desktop` ou celui qui porte le nom de l’archive démarre |
| ⚙️ Programme ou script | S’exécute tel quel |

Snap et Flatpak ont besoin de leurs propres services et ne sont pas pris en charge. Si un paquet contient plusieurs programmes, choisissez-en un avec `-Entry usr/bin/tool`.

## 📸 De vraies applications

<table>
<tr>
<td width="33%" valign="top"><img src="img/deb-galculator.png" alt="Galculator · .deb"><br><b>Galculator · .deb</b></td>
<td width="33%" valign="top"><img src="img/deb-gnome-mines.png" alt="GNOME Mines · .deb"><br><b>GNOME Mines · .deb</b></td>
<td width="33%" valign="top"><img src="img/appimage-lite-xl.png" alt="Lite XL · .AppImage"><br><b>Lite XL · .AppImage</b></td>
</tr>
</table>

Ces paquets viennent d’Ubuntu et de GitHub, et Testbench les a lancés sans les installer. Les images ont été prises sous Ubuntu 24.04 avec un remplaçant de `wsl.exe`.

## 🧠 Fonctionnement

```mermaid
flowchart LR
  A["Fichier Linux"] --> B["Copie dans WSL"] --> C["Ouverture de l’accès"] --> D["Lancement"] --> E["Journaux et résultat"]
  U["Périphérique USB"] -- "usbipd" --> C
  D -. "revient à la fermeture" .-> U
  classDef file fill:#ffc145,stroke:#0d3b45,color:#0d3b45
  classDef step fill:#0d3b45,stroke:#ffc145,color:#ffffff
  classDef usb fill:#ff8a3d,stroke:#0d3b45,color:#0d3b45
  classDef done fill:#17a673,stroke:#0d3b45,color:#ffffff
  class A file
  class B,C,D step
  class U usb
  class E done
```

Le paquet n’est pas installé. Ses fichiers sont superposés à `/usr`, `/opt` et `/etc` avec OverlayFS, et seul le programme testé les y voit. Un assistant caché attend la fermeture de la fenêtre : le périphérique USB revient même si vous fermez la console avec la croix.

## 📈 Une vraie frappe

<picture>
<source media="(prefers-color-scheme: dark)" srcset="img/press-dark.svg">
<img src="img/press-light.svg" width="760" alt="Course de la touche et position du stick pendant 200 ms">
</picture>

🔵 ● enfoncement de la touche 🟠 ■ déplacement du stick de la manette

Une frappe sur un clavier à effet Hall, lue dans WSL par [HallJoy](https://github.com/PashOK7/HallJoy), qui transforme les touches en manette. Les points viennent de son journal. Pendant cette session, la manette virtuelle a reçu 1 769 rapports, aucun en retard, et chaque mesure lui est parvenue en 335 µs au plus. C’est le temps passé dans Linux : le trajet par l’USB et Windows n’est pas compté.

## 🧩 Réglages pour votre projet

Placez `testbench.json` dans le dossier du projet et lancez `.\Start.cmd ..\my-project`. Ses chemins partent de ce dossier et `*` choisit le fichier le plus récent. Testbench affiche ces réglages et demande votre accord avant de les utiliser.

```json
{
  "app": "build/*.AppImage",
  "report": ["--version"],
  "usb": ["3151:5030"],
  "access": ["/dev/uinput"],
  "logs": ["~/.config/tool/*.log"]
}
```

| Clé | Signification | Exemple |
| --- | --- | --- |
| `app` | fichier Linux | `"build/*.AppImage"` |
| `command` | commande dans WSL à la place d’un fichier | `"glxgears"` |
| `args` | arguments de l’application | `["--debug"]` |
| `entry` | programme dans un paquet qui en contient plusieurs | `"usr/bin/tool"` |
| `report` | arguments d’un court lancement préalable | `["--version"]` |
| `usb` | périphériques USB à proposer, VID:PID | `["3151:5030"]` |
| `access` | autres périphériques à rendre accessibles | `["/dev/uinput"]` |
| `modules` | modules du noyau à charger | `["uinput"]` |
| `packages` | paquets à installer avec apt | `["libgtk-3-0"]` |
| `logs` | fichiers à récupérer ensuite | `["~/.config/tool/*.log"]` |

Les réglages propres à votre ordinateur vont dans `apps\local\nom.json` et se lancent avec `.\Start.cmd nom`. Ce dossier n’est pas dans Git. Exemple complet : [apps/halljoy.json](../apps/halljoy.json).

## ✅ Vérification automatique

```powershell
$env:WSL_TESTBENCH_NO_PAUSE = 1
.\Start.cmd ..\my-project\build\Tool.AppImage -NoUsb -Smoke 15 -Yes
```

Le code de sortie est 0 en cas de succès et 1 en cas d’échec. `-Yes` accepte toutes les questions, y compris les changements des réglages WSL et l’installation de paquets.

## 🔒 Ce qui change sur votre ordinateur

- **Les réglages de WSL, après une question.** `guiApplications=true` si les fenêtres Linux sont désactivées, `networkingMode=mirrored` si un pare-feu bloque usbipd. L’ancien `.wslconfig` est conservé à côté.
- **Des paquets dans votre Linux, après une question,** quand un DEB en a besoin. Un outil de décompression comme `rpm2cpio` est installé sans question.
- **Le partage USB.** Windows demande les droits d’administrateur une fois par périphérique. Pour annuler : `usbipd unbind --busid <id>`.

## 💡 Bon à savoir

- ⌨️ Tant qu’un périphérique USB est dans Linux, il ne fonctionne pas dans Windows. Si c’est votre seul clavier, fermez l’application à la souris. `ReturnUsb.cmd` ou le rebranchement du câble le ramène aussi.
- 🛡️ Ce n’est pas un bac à sable. L’application peut lire vos disques Windows par `/mnt` : ne lancez que des fichiers de confiance.
- 🖥️ WSL n’a ni bureau complet, ni zone de notification, ni pilotes graphiques habituels, et l’USB passe par un réseau virtuel. N’y mesurez pas la latence.
- 🔁 Si l’écran de WSL redémarre, Testbench le signale et relance l’application une fois.
- 🔏 Les journaux peuvent contenir des données privées. Relisez-les avant de les partager.
- 🌍 Les messages sont en anglais et en russe.

## 🛠️ Technologies

| Technologie | Rôle | Où |
| --- | --- | --- |
| <img alt="PowerShell" src="https://img.shields.io/badge/PowerShell-2D5FA8?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNNCA1bDcgNy03IDdNMTMgMTloNyIvPjwvc3ZnPg%3D%3D&amp;logoColor=white"> | menus, USB, réglages WSL ; la version fournie avec Windows suffit | [src/testbench.ps1](../src/testbench.ps1) |
| <img alt="Bash" src="https://img.shields.io/badge/Bash-2E7D4F?style=for-the-badge&amp;logo=gnubash&amp;logoColor=white"> | décompresse et lance l’application, récupère les journaux | [src/linux/testbench.sh](../src/linux/testbench.sh) |
| <img alt="WSL 2" src="https://img.shields.io/badge/WSL%202-0D3B45?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMyA1aDE4djEzSDN6TTMgOWgxOE03IDEzbDIgMS41MDAtMiAxLjUwMCIvPjwvc3ZnPg%3D%3D&amp;logoColor=white"> | Linux avec un vrai noyau et des fenêtres dans Windows | [src/testbench.ps1](../src/testbench.ps1) |
| <img alt="usbipd-win" src="https://img.shields.io/badge/usbipd--win-B8560F?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMTIgMjFWNE05IDdsMy00IDMgNE0xMiAxN2wtNS0zdi0zTTEyIDE0bDUtM1Y4Ii8%2BPC9zdmc%2B&amp;logoColor=white"> | confie un périphérique USB de Windows à Linux | [src/testbench.ps1](../src/testbench.ps1) |
| <img alt="OverlayFS" src="https://img.shields.io/badge/OverlayFS-7A3B8F?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMTIgM2w5IDUtOSA1LTktNXpNMyAxM2w5IDUgOS01Ii8%2BPC9zdmc%2B&amp;logoColor=white"> | montre les fichiers du paquet à un seul programme sans les installer | [src/linux/testbench.sh](../src/linux/testbench.sh) |
| <img alt="JSON" src="https://img.shields.io/badge/JSON-4B5563?style=for-the-badge&amp;logo=json&amp;logoColor=white"> | réglages des applications et des projets | [apps/halljoy.json](../apps/halljoy.json) |

## 🗂️ Structure

| Où | Rôle |
| --- | --- |
| [Start.cmd](../Start.cmd) | commencez ici ou déposez-y un fichier |
| [ReturnUsb.cmd](../ReturnUsb.cmd) | ramène tous les périphériques USB |
| [src/testbench.ps1](../src/testbench.ps1) | la partie Windows |
| [src/cleanup.ps1](../src/cleanup.ps1) | rend le périphérique à la fermeture de la fenêtre |
| [src/linux/testbench.sh](../src/linux/testbench.sh) | la partie Linux |
| [src/lang](../src/lang) | messages en anglais et en russe |
| [apps](../apps) | exemples de réglages |
| [tests/run.sh](../tests/run.sh) | 30 vérifications |

`tests/run.sh` fonctionne sous Linux avec des remplaçants de `wsl.exe` et `usbipd`. Il lui faut PowerShell 7, Python 3 et `dpkg-deb`, mais aucun périphérique USB.

## 👤 Auteur et licence

Denis Gutsuliak ([d9911.org](https://d9911.org/)), 2026. [MIT](../LICENSE).
