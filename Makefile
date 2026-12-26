EMU ?= emu2

sect.com: src/sect.asm
	nasm -f bin $< -o $@

test: sect.com
	tests/run.sh $(EMU)
