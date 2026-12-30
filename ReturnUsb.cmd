@echo off
rem Works with the mouse alone: gives every USB device back to Windows.
usbipd detach --all
usbipd list
echo.
echo If a device still does not work, unplug it and plug it back in.
pause
