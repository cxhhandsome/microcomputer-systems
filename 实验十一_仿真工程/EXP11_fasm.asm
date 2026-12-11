; EXP11 (FASM build)  8253 timer 1s digit + NMI   -> MZ exe for Proteus 8086
; Group: 陈贤豪(202405010121) 丁旋(202405010134)
format MZ
entry main:start
stack 100h

segment main
start:
    mov     ax, dat
    mov     ds, ax
    mov     si, table
    ; ---- load NMI (type 2) vector -> 0000:0008h ----
    push    es
    xor     ax, ax
    mov     es, ax
    mov     word [es:8], nmi_ser        ; 08h offset
    mov     word [es:10], cs            ; 0ah segment
    pop     es
    ; ---- 8253 counter 2: 100kHz / 5000 = 20Hz (50ms) ----
    ; CLK0/CLK1/CLK2 all tied to 100kHz; only T2 used, OUT0/OUT1 floating
    mov     dx, 56h                     ; control register
    mov     al, 0B7h                    ; T2: mode 3 (square wave), BCD, lo/hi
    out     dx, al
    mov     dx, 54h
    mov     al, 00h                     ; 5000 (BCD) low
    out     dx, al
    mov     al, 50h                     ; high
    out     dx, al
here:
    jmp     here                        ; main idle; count/display via NMI

    ; ---- NMI service: 20 interrupts (1s) -> digit +1 ----
nmi_ser:
    push    ax
    push    dx
    ; si 不再压栈保存: 它必须跨中断保持, 否则 inc si 会被 pop 还原 -> 数码管永远停在同一段码
    inc     byte [count]
    cmp     byte [count], 20            ; 20 x 50ms = 1s
    jb      isr_exit
    mov     byte [count], 0
    mov     dx, 48h                     ; digit latch (7427: /WR+A0+IO1)
    mov     al, [si]
    out     dx, al
    inc     si
    cmp     si, tend
    jb      isr_exit
    mov     si, table                   ; wrap 9 -> 0
isr_exit:
    pop     dx
    pop     ax
    iret

segment dat
count   db      0
table   db      3fh,06h,5bh,4fh,66h,6dh,7dh,07h,7fh,6fh
tend    =       $