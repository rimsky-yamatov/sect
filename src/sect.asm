; sect.com - Sect compiler (<= 512 bytes)
; usage: emu2 sect.com < in.sect > out.com
        cpu 8086
        org 0x100
OUTB    equ 0x1000      ; output buffer
VARS    equ 0xF000      ; variables a-z
PUTC    equ OUTB+rt_putc-rt
GETC    equ OUTB+rt_getc-rt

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
        cmp al, 0x27
        je .value
        cmp al, '0'
        jb .notdig
        cmp al, '9'
        jbe .value
.notdig:
        cmp al, 'a'
        jb .notvar
        cmp al, 'z'
        ja .notvar
.value: call operand
        jmp dispatch
.notvar:
        cmp al, '='
        jne .n1
        mov al, 0xA3        ; mov [var], ax
        stosb
        call rt_getc
        call varaddr
        jmp next
.n1:
        mov bx, PUTC
        cmp al, '.'
        je .io
        mov bx, GETC
        cmp al, ','
        jne .n3
.io:    xchg ax, bx
        call emitcall
        jmp next
.n3:
        cmp al, '['
        jne .n5
        push di             ; loop start
        jmp next
.n5:
        cmp al, ':'
        je .cond
        cmp al, '{'
        jne .n6
.cond:  mov ax, 0xC085      ; test ax, ax
        stosw
        mov ax, 0x0375      ; jnz +3
        stosw
.fwd:   mov al, 0xE9
        stosb
        push di
        stosw
        jmp next
.n6:
        cmp al, ']'
        jne .n7
        pop si              ; exit placeholder
        pop cx              ; loop start
        mov al, 0xE9
        stosb
        xchg ax, cx
        call emitrel
        jmp .patch
.n7:
        cmp al, '}'
        jne .n8
.close: pop si
.patch: mov ax, di          ; [si] -> here
        sub ax, si
        sub ax, 2
        mov [si], ax
        jmp next
.n8:
        cmp al, '\'
        jne .n9
        pop si
        mov al, 0xE9
        stosb
        push di
        stosw
        jmp .patch
.n9:
        cmp al, '@'
        jne .n10
        mov si, peek_code
        mov cx, 6
        rep movsb
        jmp next
.n10:
        cmp al, '!'
        jne .n11
        mov ax, 0x1E8B      ; mov bx, [var]
        stosw
        call rt_getc
        call varaddr
        mov ax, 0x0788      ; mov [bx], al
        stosw
        jmp next
.n11:
        cmp al, '('
        jne .n12
        call rt_getc
        call slot
        xchg ax, bx
        lea ax, [di+3]
        mov [bx], ax
        jmp .fwd
.n12:
        cmp al, ')'
        jne .n13
        mov al, 0xC3        ; ret
        stosb
        jmp .close
.n13:
        cmp al, 'A'
        jb .binop
        cmp al, 'Z'
        ja .binop
        call slot
        xchg ax, bx
        mov ax, [bx]
        call emitcall
        jmp next
.binop:
        mov si, optab
        mov bh, al          ; operator
.find:  lodsw               ; AL = char, AH = len
        test al, al
        je next             ; unknown: ignore
        mov cl, ah
        mov ch, 0
        cmp al, bh
        je .found
        add si, cx
        jmp .find
.found: push cx
.sp:    call rt_getc
        cmp al, ' '
        je .sp
        push ax
        mov al, 0x93        ; xchg ax, bx
        stosb
        pop ax
        call operand
        xchg ax, dx         ; keep next char
        mov al, 0x93        ; xchg ax, bx
        stosb
        pop cx
        rep movsb
        xchg ax, dx
        jmp dispatch

finish: mov al, 0xC3        ; ret
        stosb
        mov dx, OUTB
        mov cx, di
        sub cx, dx
        mov bx, 1
        mov ah, 0x40
        int 0x21
        ret

; AL = first char, BL = target (0:AX 1:BX)
; returns AL = next unread char
operand:
        cmp al, 0x27
        jne .nq
        call rt_getc
        xchg ax, bp
        call emitimm
        jmp rt_getc
.nq:
        cmp al, 'a'
        jb .num
        push ax
        mov al, 0xA1        ; mov ax, [var]
        stosb
        pop ax
        call varaddr
        jmp rt_getc
.num:
        xor bp, bp
.d:     sub al, '0'
        xchg ax, bp
        mov cx, 10
        mul cx
        add bp, ax
        call rt_getc
        cmp al, '0'
        jb .end
        cmp al, '9'
        jbe .d
.end:   push ax
        call emitimm
        pop ax
        ret

emitimm:            ; mov ax/bx, bp
        mov al, 0xB8
        stosb
        xchg ax, bp
        stosw
        ret

varaddr:            ; emit address of var AL
        call slot
        stosw
        ret
slot:               ; AX = VARS + 2*(AL-'a')
        add ax, ax
        add ax, VARS-2*'a'
        ret

emitcall:           ; AX = target in buffer
        push ax
        mov al, 0xE8
        stosb
        pop ax
emitrel:
        sub ax, di
        sub ax, 2
        stosw
        ret

; runtime: copied into every output program
rt:     jmp short rt_end
rt_putc:
        mov dl, al
        mov ah, 2
        int 0x21
        ret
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

peek_code:          ; @
        mov bx, ax
        mov al, [bx]
        xor ah, ah

; operator table: char, length, code
optab:
        db '+',2, 0x01,0xD8
        db '-',2, 0x29,0xD8
        db '*',2, 0xF7,0xE3
        db '/',4, 0x31,0xD2,0xF7,0xF3
        db '%',5, 0x31,0xD2,0xF7,0xF3,0x92
        db '&',2, 0x21,0xD8
        db '|',2, 0x09,0xD8
        db '^',2, 0x31,0xD8
        db '<',6, 0x39,0xD8,0x19,0xC0,0xF7,0xD8
        db '>',6, 0x39,0xC3,0x19,0xC0,0xF7,0xD8
        db '?',9, 0x29,0xD8,0x3D,0x01,0x00,0x19,0xC0,0xF7,0xD8
        db 0
