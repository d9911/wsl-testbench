# Short names for the files in command. Example: make start APP=../my-project
.DEFAULT_GOAL := help
.PHONY: help start usb build check
ifeq ($(OS),Windows_NT)
SHELL := cmd.exe
export WSL_TESTBENCH_NO_PAUSE := 1
start:
	command\Start.cmd $(if $(APP),"$(APP)") $(ARGS)
usb:
	usbipd detach --all
build:
	command\Build.cmd
check:
	@echo The tests need Linux: sh command/Check.command
else
start usb:
	@echo "This command needs Windows with WSL: command\\Start.cmd"; exit 1
build:
	sh command/Build.command
check:
	sh command/Check.command
endif
help:
	@echo make start APP=path    run a Linux file, a folder or a profile
	@echo make usb               give all USB devices back to Windows
	@echo make build             pack a ZIP for users into build
	@echo make check             run the tests on Linux
