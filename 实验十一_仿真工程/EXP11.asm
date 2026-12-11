; EXP11.ASM  8253 定时 1s 数码管加 1 + NMI 中断   陈贤豪(202405010121) 丁旋(202405010134)
; ===== 数据段、栈段、段寄存器与 8253 计数器 2 初始化 =====
data segment
    count db 0
    table db 3fh,06h,5bh,4fh,66h,6dh,7dh,07h,7fh,6fh   ; 0-9 共阴段码
    tend  equ $
data ends

stack segment
    dw 128 dup(0)
stack ends

code segment
start:
    mov ax,data
    mov ds,ax
    mov si,offset table          ; si 指向段码表, 中断里用
; ---- 装载 NMI(类型号 2) 的中断向量 -> 0000:0008h ----
    push es
    xor ax,ax
    mov es,ax
    mov word ptr es:[8],offset nmi_ser    ; 08h 放偏移
    mov word ptr es:[10],cs               ; 0ah 放段基址
    pop es
; ---- 8253 计数器 2: 100kHz / 5000 = 20Hz (50ms) ----
; CLK0/CLK1/CLK2 同接 100kHz 脉冲源, 仅 T2 工作, OUT0/OUT1 悬空
    mov dx,56h                   ; 控制字寄存器
    mov al,0b7h                  ; T2: 方式3, BCD, 先低后高
    out dx,al
    mov dx,54h
    mov al,00h                   ; 初值 5000(BCD) 低字节
    out dx,al
    mov al,50h                   ; 高字节
    out dx,al
here:
    jmp here                     ; 主程序空转, 计数与显示全由中断完成

; ---- NMI 中断服务程序: 20 次(1s) 数码管加 1 ----
nmi_ser:
    push ax
    push dx
    ; si 不能压栈保存: 它要跨中断保持, 否则 inc si 被 pop 还原, 数码管永远停在同一段码
    inc count
    cmp count,20                 ; 累计 20 次 = 1s
    jb  isr_exit
    mov count,0
    mov dx,48h                   ; 数码管锁存口(7427: /WR+A0+IO1)
    mov al,[si]
    out dx,al
    inc si
    cmp si,offset tend
    jb  isr_exit
    mov si,offset table          ; 9 之后回卷到 0
isr_exit:
    pop dx
    pop ax
    iret
code ends
end start