EMU ?= emu2

sect.com: src/sect.asm
	nasm -f bin $< -o $@

test: sect.com
	tests/run.sh $(EMU)

size: sect.com
	@test $$(wc -c < sect.com) -le 512 && wc -c sect.com
