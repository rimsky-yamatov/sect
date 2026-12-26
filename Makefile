EMU ?= emu2

sect.com: src/sect.asm
	nasm -f bin $< -o $@
