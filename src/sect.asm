; sect.com - Sect compiler (<= 512 bytes)
; usage: emu2 sect.com < in.sect > out.com
        cpu 8086
        org 0x100
OUTB    equ 0x1000      ; output buffer

start:  cld
        mov si, rt
        mov di, OUTB
        mov cx, rt_end-rt
        rep movsb
next:   call rt_getc
dispatch:
        cmp al, 0
        je finish
        cmp al, ' '
        jbe next
        cmp al, '#'
        jne .nc
.skip:  call rt_getc
        cmp al, 10
        ja .skip
        jmp dispatch
.nc:

finish: mov al, 0xC3        ; ret
        stosb
        mov dx, OUTB
        mov cx, di
        sub cx, dx
        mov bx, 1
        mov ah, 0x40
        int 0x21
        ret
; runtime: copied into every output program
rt:     jmp short rt_end
rt_getc:            ; AX = byte, 0 at EOF
        xor ax, ax
        push ax             ; buffer on stack
        mov dx, sp
        mov ah, 0x3F
        xor bx, bx
        mov cx, 1
        int 0x21
        pop ax
        ret
rt_end:
