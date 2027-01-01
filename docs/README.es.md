<div align="center">

<img src="img/icon.svg" width="120" alt="">

# WSL Testbench

**Ejecuta cualquier aplicación de Linux en Windows y dale un dispositivo USB real**

🌐 [English](../README.md) · **Español** · [Deutsch](README.de.md) · [Français](README.fr.md) · [简体中文](README.zh.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Русский](README.ru.md)

<img alt="PowerShell" src="https://img.shields.io/badge/PowerShell-2D5FA8?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNNCA1bDcgNy03IDdNMTMgMTloNyIvPjwvc3ZnPg%3D%3D&amp;logoColor=white"> <img alt="Bash" src="https://img.shields.io/badge/Bash-2E7D4F?style=for-the-badge&amp;logo=gnubash&amp;logoColor=white"> <img alt="WSL 2" src="https://img.shields.io/badge/WSL%202-0D3B45?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMyA1aDE4djEzSDN6TTMgOWgxOE03IDEzbDIgMS41MDAtMiAxLjUwMCIvPjwvc3ZnPg%3D%3D&amp;logoColor=white"> <img alt="usbipd-win" src="https://img.shields.io/badge/usbipd--win-B8560F?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMTIgMjFWNE05IDdsMy00IDMgNE0xMiAxN2wtNS0zdi0zTTEyIDE0bDUtM1Y4Ii8%2BPC9zdmc%2B&amp;logoColor=white"> <img alt="OverlayFS" src="https://img.shields.io/badge/OverlayFS-7A3B8F?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMTIgM2w5IDUtOSA1LTktNXpNMyAxM2w5IDUgOS01Ii8%2BPC9zdmc%2B&amp;logoColor=white"> <img alt="Wayland + X11" src="https://img.shields.io/badge/Wayland%20%2B%20X11-8A6100?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMyA0aDE4djEySDN6TTggMjFoOE0xMiAxNnY1Ii8%2BPC9zdmc%2B&amp;logoColor=white"> <img alt="JSON" src="https://img.shields.io/badge/JSON-4B5563?style=for-the-badge&amp;logo=json&amp;logoColor=white">

<img src="img/demo.gif" width="760" alt="Desde PowerShell se abre una carpeta con cinco paquetes, PiStream se inicia desde su .rpm y luego HallJoy recibe un teclado USB y lo devuelve">

</div>

Compilas para Linux en un ordenador con Windows y quieres ver que funciona antes que tus usuarios. Suelta el archivo sobre `command\Start.cmd`: Testbench lo abre en WSL, conecta el dispositivo USB que elijas, guarda los registros y responde `PASS` o `FAIL`.

## ✨ Qué sabe hacer

<table>
<tr>
<td width="33%" valign="top"><h3>📦 Ejecuta paquetes</h3>AppImage, DEB, RPM, paquetes de Arch y archivos comprimidos se inician sin instalarse</td>
<td width="33%" valign="top"><h3>🔌 Conecta USB</h3>un teclado, una placa o un adaptador serie pasa a Linux y vuelve cuando cierras la ventana</td>
<td width="33%" valign="top"><h3>🔑 Abre el acceso</h3>solo el dispositivo elegido queda disponible para tu usuario de Linux; los discos siguen cerrados</td>
</tr>
<tr>
<td width="33%" valign="top"><h3>📁 Entiende proyectos</h3>indícale un archivo, una carpeta o un proyecto con su propia configuración, con ruta completa o relativa</td>
<td width="33%" valign="top"><h3>🧪 Prueba por sí solo</h3><code>-Smoke 15</code> comprueba que la aplicación aguanta 15 segundos y devuelve un código de salida</td>
<td width="33%" valign="top"><h3>📝 Guarda pruebas</h3>la salida, los registros y el resultado de cada ejecución quedan en su propia carpeta</td>
</tr>
</table>

## 🚀 Inicio

[**Descarga el ZIP**](https://github.com/d9911/wsl-testbench/releases/latest/download/wsl-testbench.zip) y descomprímelo. Testbench no necesita instalación.

Necesitas Windows 11. El segundo comando solo hace falta para dispositivos USB:

```powershell
wsl --install
winget install --exact dorssel.usbipd-win
```

Suelta un archivo o una carpeta sobre `command\Start.cmd`, ábrelo y elige, o usa un terminal:

```powershell
.\command\Start.cmd C:\Downloads\Tool-x86_64.AppImage   # ruta completa
.\command\Start.cmd ..\my-project                        # el paquete más nuevo de una carpeta
.\command\Start.cmd ..\my-project\build\tool.deb        # ruta relativa
.\command\Start.cmd .\tool.rpm -Usb 3151:5030           # con un dispositivo USB
.\command\Start.cmd -Command "glxgears" -NoUsb          # un comando dentro de WSL
.\command\Start.cmd ..\my-project\build -All -NoUsb     # todos los paquetes de una carpeta, una tabla
.\command\Start.cmd .\htop.deb -Terminal               # una aplicación de consola
```

Las rutas relativas parten de la carpeta actual. Si hay varios paquetes en una carpeta, Testbench los muestra empezando por el más nuevo.

¿Algo no arranca? `.\command\Start.cmd -Check` revisa WSL, las ventanas, la red y usbipd y dice qué corregir. Todas las opciones: `-Help` u [OPTIONS.md](OPTIONS.md) (en inglés).

## 📦 Formatos de archivo

| Archivo | Qué ocurre |
| --- | --- |
| 📀 `.AppImage` | Se ejecuta tal cual. Si falta FUSE o libfuse2, primero se desempaqueta |
| 🟣 `.deb` | Se ejecuta sin instalarse. Testbench enumera los paquetes que faltan y ofrece instalarlos |
| 🎩 `.rpm` | Se ejecuta sin instalarse. Testbench enumera los paquetes que faltan y ofrece instalarlos |
| 🏔️ `.pkg.tar.zst` | Se ejecuta sin instalarse. Testbench enumera los paquetes que faltan y ofrece instalarlos |
| 🗜️ `.tar.gz` `.tar.xz` `.zip` | Se desempaqueta y se inicia el programa del archivo `.desktop` o el que se llama como el archivo comprimido |
| ⚙️ Programa o script | Se ejecuta tal cual |

Snap y Flatpak necesitan sus propios servicios y no son compatibles. Si un paquete contiene varios programas, elige uno con `-Entry usr/bin/tool`.

## 📸 Aplicaciones reales

<table>
<tr>
<td width="50%" valign="top"><img src="img/pistream.png" alt="PiStream · .rpm"><br><b>PiStream · .rpm</b></td>
<td width="50%" valign="top"><img src="img/keyscribe.png" alt="KeyScribe · .deb"><br><b>KeyScribe · .deb</b></td>
</tr>
</table>

[PiStream](https://github.com/d9911/PiStream) calcula cifras de π y [KeyScribe](https://github.com/d9911/KeyScribe) escribe texto con pulsaciones reales. Testbench inició los cinco paquetes de Linux de PiStream y el DEB de KeyScribe sin instalarlos. Las imágenes se tomaron en Ubuntu 24.04 con un sustituto de `wsl.exe`. HallJoy se comprobó en Windows 11 con un teclado USB real.

## 🧠 Cómo funciona

```mermaid
flowchart LR
  A["Archivo de Linux"] --> B["Copiar a WSL"] --> C["Abrir el acceso"] --> D["Ejecutar"] --> E["Registros y resultado"]
  U["Dispositivo USB"] -- "usbipd" --> C
  D -. "vuelve al cerrar" .-> U
  classDef file fill:#ffc145,stroke:#0d3b45,color:#0d3b45
  classDef step fill:#0d3b45,stroke:#ffc145,color:#ffffff
  classDef usb fill:#ff8a3d,stroke:#0d3b45,color:#0d3b45
  classDef done fill:#17a673,stroke:#0d3b45,color:#ffffff
  class A file
  class B,C,D step
  class U usb
  class E done
```

El paquete no se instala. Sus archivos se superponen a `/usr`, `/opt` y `/etc` con OverlayFS, y solo los ve allí el programa probado. Un ayudante oculto espera a que se cierre la ventana, así que el dispositivo USB vuelve aunque cierres la consola con la X.

## 📈 Una pulsación real

<picture>
<source media="(prefers-color-scheme: dark)" srcset="img/press-dark.svg">
<img src="img/press-light.svg" width="760" alt="Recorrido de la tecla y posición del stick durante 200 ms">
</picture>

🔵 ● cuánto se ha pulsado la tecla 🟠 ■ cuánto se mueve el stick del mando

Una pulsación de un teclado de efecto Hall, leída dentro de WSL por [HallJoy](https://github.com/PashOK7/HallJoy), que convierte las teclas en un mando. Los puntos proceden de su registro. En esa sesión el mando virtual recibió 1769 informes, ninguno con retraso, y cada lectura tardó como máximo 335 µs en llegar. Es el tiempo dentro de Linux: no incluye el paso por USB y Windows.

## 🧩 Configuración para tu proyecto

Pon `testbench.json` en la carpeta del proyecto y ejecuta `.\command\Start.cmd ..\my-project`. Sus rutas parten de esa carpeta y `*` elige el archivo más nuevo. Testbench muestra esta configuración y pregunta antes de usarla. Todas las claves: [testbench.schema.json](../app/profiles/testbench.schema.json).

```json
{
  "app": "build/*.AppImage",
  "report": ["--version"],
  "usb": ["3151:5030"],
  "access": ["/dev/uinput"],
  "logs": ["~/.config/tool/*.log"]
}
```

| Clave | Significado | Ejemplo |
| --- | --- | --- |
| `app` | archivo de Linux | `"build/*.AppImage"` |
| `command` | comando dentro de WSL en lugar de un archivo | `"glxgears"` |
| `args` | argumentos de la aplicación | `["--debug"]` |
| `entry` | programa dentro de un paquete que tiene varios | `"usr/bin/tool"` |
| `report` | argumentos de una ejecución breve antes del inicio | `["--version"]` |
| `usb` | dispositivos USB que se proponen, VID:PID | `["3151:5030"]` |
| `access` | otros dispositivos a los que dar acceso | `["/dev/uinput"]` |
| `modules` | módulos del kernel que cargar | `["uinput"]` |
| `packages` | paquetes que instalar con apt | `["libgtk-3-0"]` |
| `logs` | archivos que recoger al terminar | `["~/.config/tool/*.log"]` |
| `terminal` | `true` para una aplicación de consola que hace preguntas | `true` |

La configuración que solo sirve en tu ordenador va en `app\profiles\local\nombre.json` y se inicia con `.\command\Start.cmd nombre`. Esa carpeta no entra en Git. Ejemplo completo: [app/profiles/halljoy.json](../app/profiles/halljoy.json).

## ✅ Comprobación automática

```powershell
$env:WSL_TESTBENCH_NO_PAUSE = 1
.\command\Start.cmd ..\my-project\build\Tool.AppImage -NoUsb -Smoke 15 -Yes
```

El código de salida es 0 si todo va bien y 1 si falla. `-Yes` acepta todas las preguntas, incluidos los cambios en la configuración de WSL y la instalación de paquetes. Indica varios archivos o añade `-All` para una carpeta: al final una tabla muestra cuáles han pasado. `result.json`, en la carpeta de la ejecución, contiene los mismos datos para scripts. `-Picture` guarda la ventana y la compara con la última ejecución. En cada ejecución se anotan la memoria, el tiempo de procesador, las direcciones de red y los archivos escritos.

`-Inspect` examina un paquete sin iniciarlo: entrada del menú, icono, licencia, permisos, bibliotecas y distribuciones necesarias. `-InstallTest` lo instala y lo elimina en una copia desechable de tu Linux y muestra lo que queda.

## 🔒 Qué cambia en tu ordenador

- **Configuración de WSL, tras preguntar.** `guiApplications=true` si las ventanas de Linux están desactivadas y `networkingMode=mirrored` si un cortafuegos bloquea usbipd. El `.wslconfig` anterior se guarda al lado.
- **Paquetes en tu Linux, tras preguntar,** cuando faltan para un paquete. Un desempaquetador como `rpm2cpio` se instala sin preguntar.
- **Uso compartido de USB.** Windows pide permisos de administrador una vez por dispositivo. Para deshacerlo: `usbipd unbind --busid <id>`.

## 💡 Conviene saber

- ⌨️ Mientras un dispositivo USB está en Linux, no funciona en Windows. Si es tu único teclado, cierra la aplicación con el ratón. También vuelve con `command\ReturnUsb.cmd` o reconectando el cable.
- 🛡️ No es un entorno aislado. La aplicación puede leer tus discos de Windows a través de `/mnt`; ejecuta solo archivos de confianza.
- 🖥️ WSL no tiene escritorio completo, bandeja ni los controladores gráficos habituales, y el USB viaja por una red virtual. No midas aquí la latencia.
- 🔁 Si se reinicia la propia pantalla de WSL, Testbench lo indica e inicia la aplicación una vez más.
- 🌐 Si Linux no tiene acceso a internet, por ejemplo por un cortafuegos o una VPN, Testbench ofrece descargar los paquetes que faltan a través de Windows.
- 🧹 Los resultados y las copias de los paquetes se conservan hasta que los borres: `command\Clean.cmd` muestra su tamaño y pregunta antes.
- 🔏 Los registros pueden contener datos privados. Léelos antes de compartirlos.
- 🌍 Los mensajes están en los ocho idiomas de este texto.

## 🛠️ Tecnologías

| Tecnología | Qué hace aquí | Dónde |
| --- | --- | --- |
| <img alt="PowerShell" src="https://img.shields.io/badge/PowerShell-2D5FA8?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNNCA1bDcgNy03IDdNMTMgMTloNyIvPjwvc3ZnPg%3D%3D&amp;logoColor=white"> | menús, USB y configuración de WSL; basta la versión incluida en Windows | [app/windows/testbench.ps1](../app/windows/testbench.ps1) |
| <img alt="Bash" src="https://img.shields.io/badge/Bash-2E7D4F?style=for-the-badge&amp;logo=gnubash&amp;logoColor=white"> | desempaqueta e inicia la aplicación y recoge los registros | [app/linux/testbench.sh](../app/linux/testbench.sh) |
| <img alt="WSL 2" src="https://img.shields.io/badge/WSL%202-0D3B45?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMyA1aDE4djEzSDN6TTMgOWgxOE03IDEzbDIgMS41MDAtMiAxLjUwMCIvPjwvc3ZnPg%3D%3D&amp;logoColor=white"> | Linux con un kernel real y ventanas dentro de Windows | [app/windows/testbench.ps1](../app/windows/testbench.ps1) |
| <img alt="usbipd-win" src="https://img.shields.io/badge/usbipd--win-B8560F?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMTIgMjFWNE05IDdsMy00IDMgNE0xMiAxN2wtNS0zdi0zTTEyIDE0bDUtM1Y4Ii8%2BPC9zdmc%2B&amp;logoColor=white"> | pasa un dispositivo USB de Windows a Linux | [app/windows/testbench.ps1](../app/windows/testbench.ps1) |
| <img alt="OverlayFS" src="https://img.shields.io/badge/OverlayFS-7A3B8F?style=for-the-badge&amp;logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZmZmIiBzdHJva2Utd2lkdGg9IjIuNCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNMTIgM2w5IDUtOSA1LTktNXpNMyAxM2w5IDUgOS01Ii8%2BPC9zdmc%2B&amp;logoColor=white"> | muestra los archivos del paquete a un solo programa sin instalarlos | [app/linux/overlay.sh](../app/linux/overlay.sh) |
| <img alt="JSON" src="https://img.shields.io/badge/JSON-4B5563?style=for-the-badge&amp;logo=json&amp;logoColor=white"> | configuración de aplicaciones y proyectos | [app/profiles/halljoy.json](../app/profiles/halljoy.json) |

## 🗂️ Estructura

| Dónde | Qué hace aquí |
| --- | --- |
| [command](../command) | iniciar, devolver los dispositivos USB, limpiar, empaquetar, comprobar |
| [app/windows](../app/windows) | la parte de Windows: menús, USB, configuración de WSL |
| [app/linux](../app/linux) | la parte de Linux: desempaquetado, acceso, registros |
| [app/profiles](../app/profiles) | configuración de aplicaciones |
| [docs](../docs) | este texto en otros idiomas, imágenes |
| [tools](../tools) | empaquetado y 79 comprobaciones |
| `build` | resultados de las ejecuciones y el ZIP, fuera de Git |
| [Makefile](../Makefile) | nombres cortos de los comandos: `make help` |

`sh command/Check.command` funciona en Linux con sustitutos de `wsl.exe` y `usbipd`. Necesita PowerShell 7, Python 3 y `dpkg-deb`, pero ningún dispositivo USB.

## 👤 Autor y licencia

© 2026–2027 Denis Gutsuliak ([d9911.org](https://d9911.org/)). [MIT](../LICENSE).
