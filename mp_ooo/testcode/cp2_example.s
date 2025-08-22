.section .text
.globl _start
_start:
    # load immediate values into registers
    auipc x3, 0x2
    
    addi x1, x0, 1
    addi x2, x0, 2
    addi x4, x0, 3
    addi x5, x0, 5
    addi x6, x0, 6
    addi x7, x0, 7
    addi x8, x0, 8
    addi x9, x0,9
    addi x10, x0, 10
    addi x11, x0, 11
    addi x12, x0, 12
    addi x13, x0, 13
    addi x14, x0, 14
    addi x15, x0, 15
    addi x16, x0, 16
    addi x17, x0, 17
    addi x18, x0, 18
    addi x19, x0, 19
    addi x20, x0, 20
    addi x21, x0, 21
    addi x22, x0, 22
    addi x23, x0, 23
    addi x24, x0, 24
    addi x25, x0, 25
    addi x26, x0, 26
    addi x27, x0, 27
    addi x28, x0, 28
    addi x29, x0, 29
    addi x30, x0, 30
    addi x31, x0, 31

    addi x5, x0, 32

    nop
    nop
    nop
    nop
    nop

    sw x5,0(x3)
    sw x5,8(x3)
    addi x6, x0, 64
    addi x7, x0, 128
    addi x8, x0, 256
    addi x9, x0, 512
    addi x30, x0, 1024

    lw x3, 0(x3)

    nop
    nop
    nop
    nop
    nop
    
    li x3, 0xaaaac000
    nop
    nop
    nop
    nop
    nop

    lw x10, 0(x3)
    lw x11, 8(x3)
    sh x6, 16(x3)
    sb x7, 24(x3)
    sw x8, 32(x3)
    add x6, x6, x3
    add x7, x7, x3
    lhu x12, 0(x3)
    lbu x13, 8(x3)
    lh x14, 16(x3)
    sw x6, 0(x6)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    ori x16, x16, 25
    lbu x13, 8(x3)
    lh x14, 16(x3)
    sw x6, 0(x6)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    andi x17, x17, 25
    lh x14, 16(x3)
    sw x6, 0(x6)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    lh x14, 16(x3)
    andi x17, x17, 25
    sw x6, 0(x6)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    lh x14, 16(x3)
    sw x6, 0(x6)
    andi x17, x17, 25
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    lh x14, 16(x3)
    sw x6, 0(x6)
    sw x6, 0(x7)
    andi x17, x17, 25
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    lh x14, 16(x3)
    sw x6, 0(x6)
    sw x6, 0(x7)
    sh x6, 256(x6)
    andi x17, x17, 25

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    or x1, x1, x17
    lbu x13, 8(x3)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    or x2, x2, x17
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    sw x6, 0(x7)
    or x1, x1, x17
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    sw x6, 0(x7)
    sh x6, 256(x6)
    or x2, x2, x17

    lhu x12, 0(x3)
    sh x6, 256(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    lw x13, 0(x6)
    sw x2, 32(x6)
    lb x15, 0(x6)
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sub x1, x1, x2
    sh x6, 256(x6)
    lw x13, 0(x6)
    sw x2, 32(x6)
    lb x15, 0(x6)
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    sub x1, x1, x2
    lw x13, 0(x6)
    sw x2, 32(x6)
    lb x15, 0(x6)
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    lw x13, 0(x6)
    sub x1, x1, x2
    sw x2, 32(x6)
    lb x15, 0(x6)
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    lw x13, 0(x6)
    sw x2, 32(x6)
    sub x1, x1, x2
    lb x15, 0(x6)
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    lw x13, 0(x6)
    sw x2, 32(x6)
    lb x15, 0(x6)
    sub x1, x1, x2
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    lw x13, 0(x6)
    sw x2, 32(x6)
    lb x15, 0(x6)
    sb x17, 54(x6)
    sub x1, x1, x2

    sw x5,0(x3)
    sw x5,8(x3)
    addi x6, x0, 64
    addi x7, x0, 128
    addi x8, x0, 256
    addi x9, x0, 512
    lw x10, 0(x3)
    lw x11, 8(x3)
    sh x6, 16(x3)
    sb x7, 24(x3)
    sw x8, 32(x3)
    add x6, x6, x3
    add x7, x7, x3
    lhu x12, 0(x3)
    lbu x13, 8(x3)
    lh x14, 16(x3)
    sw x6, 0(x6)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    ori x16, x16, 25
    lbu x13, 8(x3)
    lh x14, 16(x3)
    sw x6, 0(x6)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    andi x17, x17, 25
    lh x14, 16(x3)
    sw x6, 0(x6)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    lh x14, 16(x3)
    andi x17, x17, 25
    sw x6, 0(x6)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    lh x14, 16(x3)
    sw x6, 0(x6)
    andi x17, x17, 25
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    lh x14, 16(x3)
    sw x6, 0(x6)
    sw x6, 0(x7)
    andi x17, x17, 25
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    lh x14, 16(x3)
    sw x6, 0(x6)
    sw x6, 0(x7)
    sh x6, 256(x6)
    andi x17, x17, 25

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    or x1, x1, x17
    lbu x13, 8(x3)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    or x2, x2, x17
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    sw x6, 0(x7)
    or x1, x1, x17
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    sw x6, 0(x7)
    sh x6, 256(x6)
    or x2, x2, x17

    lhu x12, 0(x3)
    sh x6, 256(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    lw x13, 0(x6)
    sw x2, 32(x6)
    lb x15, 0(x6)
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sub x1, x1, x2
    sh x6, 256(x6)
    lw x13, 0(x6)
    sw x2, 32(x6)
    lb x15, 0(x6)
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    sub x1, x1, x2
    lw x13, 0(x6)
    sw x2, 32(x6)
    lb x15, 0(x6)
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    lw x13, 0(x6)
    sub x1, x1, x2
    sw x2, 32(x6)
    lb x15, 0(x6)
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    lw x13, 0(x6)
    sw x2, 32(x6)
    sub x1, x1, x2
    lb x15, 0(x6)
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    lw x13, 0(x6)
    sw x2, 32(x6)
    lb x15, 0(x6)
    sub x1, x1, x2
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    lw x13, 0(x6)
    sw x2, 32(x6)
    lb x15, 0(x6)
    sb x17, 54(x6)
    sub x1, x1, x2

    sw x5,0(x3)
    sw x5,8(x3)
    addi x6, x0, 64
    addi x7, x0, 128
    addi x8, x0, 256
    addi x9, x0, 512
    lw x10, 0(x3)
    lw x11, 8(x3)
    sh x6, 16(x3)
    sb x7, 24(x3)
    sw x8, 32(x3)
    add x6, x6, x3
    add x7, x7, x3
    lhu x12, 0(x3)
    lbu x13, 8(x3)
    lh x14, 16(x3)
    sw x6, 0(x6)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    ori x16, x16, 25
    lbu x13, 8(x3)
    lh x14, 16(x3)
    sw x6, 0(x6)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    andi x17, x17, 25
    lh x14, 16(x3)
    sw x6, 0(x6)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    lh x14, 16(x3)
    andi x17, x17, 25
    sw x6, 0(x6)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    lh x14, 16(x3)
    sw x6, 0(x6)
    andi x17, x17, 25
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    lh x14, 16(x3)
    sw x6, 0(x6)
    sw x6, 0(x7)
    andi x17, x17, 25
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    lh x14, 16(x3)
    sw x6, 0(x6)
    sw x6, 0(x7)
    sh x6, 256(x6)
    andi x17, x17, 25

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    or x1, x1, x17
    lbu x13, 8(x3)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    or x2, x2, x17
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    sw x6, 0(x7)
    or x1, x1, x17
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    sw x6, 0(x7)
    sh x6, 256(x6)
    or x2, x2, x17

    lhu x12, 0(x3)
    sh x6, 256(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    lw x13, 0(x6)
    sw x2, 32(x6)
    lb x15, 0(x6)
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sub x1, x1, x2
    sh x6, 256(x6)
    lw x13, 0(x6)
    sw x2, 32(x6)
    lb x15, 0(x6)
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    sub x1, x1, x2
    lw x13, 0(x6)
    sw x2, 32(x6)
    lb x15, 0(x6)
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    lw x13, 0(x6)
    sub x1, x1, x2
    sw x2, 32(x6)
    lb x15, 0(x6)
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    lw x13, 0(x6)
    sw x2, 32(x6)
    sub x1, x1, x2
    lb x15, 0(x6)
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    lw x13, 0(x6)
    sw x2, 32(x6)
    lb x15, 0(x6)
    sub x1, x1, x2
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    lw x13, 0(x6)
    sw x2, 32(x6)
    lb x15, 0(x6)
    sb x17, 54(x6)
    sub x1, x1, x2

    sw x5,0(x3)
    sw x5,8(x3)
    addi x6, x0, 64
    addi x7, x0, 128
    addi x8, x0, 256
    addi x9, x0, 512
    lw x10, 0(x3)
    lw x11, 8(x3)
    sh x6, 16(x3)
    sb x7, 24(x3)
    sw x8, 32(x3)
    add x6, x6, x3
    add x7, x7, x3
    lhu x12, 0(x3)
    lbu x13, 8(x3)
    lh x14, 16(x3)
    sw x6, 0(x6)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    ori x16, x16, 25
    lbu x13, 8(x3)
    lh x14, 16(x3)
    sw x6, 0(x6)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    andi x17, x17, 25
    lh x14, 16(x3)
    sw x6, 0(x6)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    lh x14, 16(x3)
    andi x17, x17, 25
    sw x6, 0(x6)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    lh x14, 16(x3)
    sw x6, 0(x6)
    andi x17, x17, 25
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    lh x14, 16(x3)
    sw x6, 0(x6)
    sw x6, 0(x7)
    andi x17, x17, 25
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    lh x14, 16(x3)
    sw x6, 0(x6)
    sw x6, 0(x7)
    sh x6, 256(x6)
    andi x17, x17, 25

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    or x1, x1, x17
    lbu x13, 8(x3)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    or x2, x2, x17
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    sw x6, 0(x7)
    or x1, x1, x17
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    sw x6, 0(x7)
    sh x6, 256(x6)
    or x2, x2, x17

    lhu x12, 0(x3)
    sh x6, 256(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    lw x13, 0(x6)
    sw x2, 32(x6)
    lb x15, 0(x6)
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sub x1, x1, x2
    sh x6, 256(x6)
    lw x13, 0(x6)
    sw x2, 32(x6)
    lb x15, 0(x6)
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    sub x1, x1, x2
    lw x13, 0(x6)
    sw x2, 32(x6)
    lb x15, 0(x6)
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    lw x13, 0(x6)
    sub x1, x1, x2
    sw x2, 32(x6)
    lb x15, 0(x6)
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    lw x13, 0(x6)
    sw x2, 32(x6)
    sub x1, x1, x2
    lb x15, 0(x6)
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    lw x13, 0(x6)
    sw x2, 32(x6)
    lb x15, 0(x6)
    sub x1, x1, x2
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    lw x13, 0(x6)
    sw x2, 32(x6)
    lb x15, 0(x6)
    sb x17, 54(x6)
    sub x1, x1, x2

    sw x5,0(x3)
    sw x5,8(x3)
    addi x6, x0, 64
    addi x7, x0, 128
    addi x8, x0, 256
    addi x9, x0, 512
    lw x10, 0(x3)
    lw x11, 8(x3)
    sh x6, 16(x3)
    sb x7, 24(x3)
    sw x8, 32(x3)
    add x6, x6, x3
    add x7, x7, x3
    lhu x12, 0(x3)
    lbu x13, 8(x3)
    lh x14, 16(x3)
    sw x6, 0(x6)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    ori x16, x16, 25
    lbu x13, 8(x3)
    lh x14, 16(x3)
    sw x6, 0(x6)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    andi x17, x17, 25
    lh x14, 16(x3)
    sw x6, 0(x6)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    lh x14, 16(x3)
    andi x17, x17, 25
    sw x6, 0(x6)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    lh x14, 16(x3)
    sw x6, 0(x6)
    andi x17, x17, 25
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    lh x14, 16(x3)
    sw x6, 0(x6)
    sw x6, 0(x7)
    andi x17, x17, 25
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    lh x14, 16(x3)
    sw x6, 0(x6)
    sw x6, 0(x7)
    sh x6, 256(x6)
    andi x17, x17, 25

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    or x1, x1, x17
    lbu x13, 8(x3)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    or x2, x2, x17
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    sw x6, 0(x7)
    or x1, x1, x17
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    sw x6, 0(x7)
    sh x6, 256(x6)
    or x2, x2, x17

    lhu x12, 0(x3)
    sh x6, 256(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    lw x13, 0(x6)
    sw x2, 32(x6)
    lb x15, 0(x6)
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sub x1, x1, x2
    sh x6, 256(x6)
    lw x13, 0(x6)
    sw x2, 32(x6)
    lb x15, 0(x6)
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    sub x1, x1, x2
    lw x13, 0(x6)
    sw x2, 32(x6)
    lb x15, 0(x6)
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    lw x13, 0(x6)
    sub x1, x1, x2
    sw x2, 32(x6)
    lb x15, 0(x6)
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    lw x13, 0(x6)
    sw x2, 32(x6)
    sub x1, x1, x2
    lb x15, 0(x6)
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    lw x13, 0(x6)
    sw x2, 32(x6)
    lb x15, 0(x6)
    sub x1, x1, x2
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    lw x13, 0(x6)
    sw x2, 32(x6)
    lb x15, 0(x6)
    sb x17, 54(x6)
    sub x1, x1, x2

    sw x5,0(x3)
    sw x5,8(x3)
    addi x6, x0, 64
    addi x7, x0, 128
    addi x8, x0, 256
    addi x9, x0, 512
    lw x10, 0(x3)
    lw x11, 8(x3)
    sh x6, 16(x3)
    sb x7, 24(x3)
    sw x8, 32(x3)
    add x6, x6, x3
    add x7, x7, x3
    lhu x12, 0(x3)
    lbu x13, 8(x3)
    lh x14, 16(x3)
    sw x6, 0(x6)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    ori x16, x16, 25
    lbu x13, 8(x3)
    lh x14, 16(x3)
    sw x6, 0(x6)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    andi x17, x17, 25
    lh x14, 16(x3)
    sw x6, 0(x6)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    lh x14, 16(x3)
    andi x17, x17, 25
    sw x6, 0(x6)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    lh x14, 16(x3)
    sw x6, 0(x6)
    andi x17, x17, 25
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    lh x14, 16(x3)
    sw x6, 0(x6)
    sw x6, 0(x7)
    andi x17, x17, 25
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    lh x14, 16(x3)
    sw x6, 0(x6)
    sw x6, 0(x7)
    sh x6, 256(x6)
    andi x17, x17, 25

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    or x1, x1, x17
    lbu x13, 8(x3)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    or x2, x2, x17
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    sw x6, 0(x7)
    or x1, x1, x17
    sh x6, 256(x6)

    lhu x12, 0(x3)
    lbu x13, 8(x3)
    sw x6, 0(x7)
    sh x6, 256(x6)
    or x2, x2, x17

    lhu x12, 0(x3)
    sh x6, 256(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    lw x13, 0(x6)
    sw x2, 32(x6)
    lb x15, 0(x6)
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sub x1, x1, x2
    sh x6, 256(x6)
    lw x13, 0(x6)
    sw x2, 32(x6)
    lb x15, 0(x6)
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    sub x1, x1, x2
    lw x13, 0(x6)
    sw x2, 32(x6)
    lb x15, 0(x6)
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    lw x13, 0(x6)
    sub x1, x1, x2
    sw x2, 32(x6)
    lb x15, 0(x6)
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    lw x13, 0(x6)
    sw x2, 32(x6)
    sub x1, x1, x2
    lb x15, 0(x6)
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    lw x13, 0(x6)
    sw x2, 32(x6)
    lb x15, 0(x6)
    sub x1, x1, x2
    sb x17, 54(x6)

    lhu x14, 0(x3)
    sh x6, 256(x6)
    lw x13, 0(x6)
    sw x2, 32(x6)
    lb x15, 0(x6)
    sb x17, 54(x6)
    sub x1, x1, x2

    sw x5,0(x3)
    sw x5,8(x3)
    addi x6, x0, 64
    addi x7, x0, 128
    addi x8, x0, 256
    addi x9, x0, 512
    lw x10, 0(x3)
    lw x11, 8(x3)
    sh x6, 16(x3)
    sb x7, 24(x3)
    sw x8, 32(x3)
    add x6, x6, x3
    add x7, x7, x3
    lhu x12, 0(x3)
    lbu x13, 8(x3)
    lh x14, 16(x3)
    sw x6, 0(x6)
    sw x6, 0(x7)
    sh x6, 256(x6)

    lhu x12, 0(x3)
    ori x16, x16, 25
    lbu x13, 8(x3)
    lh x14, 16(x3)
    sw x6, 0(x6)
    sw x6, 0(x7)
    sh x6, 256(x6)

    nop
    nop
    nop
    nop
    nop

    lui  x5, 0x87654

    nop
    nop
    nop
    nop
    nop

    addi x5, x5, 0x321
    addi x3, x3, 0x8

    nop
    nop
    nop
    nop
    nop

    sw x5,0(x3)

    nop
    nop
    nop
    nop
    nop

    sw x5,8(x3)

    nop
    nop
    nop
    nop
    nop

    sh x5,16(x3)

    nop
    nop
    nop
    nop
    nop
	
    sh x5,22(x3)

    nop
    nop
    nop
    nop
    nop

    sb x5,24(x3)

    nop
    nop
    nop
    nop
    nop
	
    
    
    

    nop
    nop
    nop
    nop
    nop

    lw x8,0(x3)
    nop
    nop
    sb x5,29(x3)
    lw x6,8(x3)
    sb x5,34(x3)
    lh x7,16(x3)
    sb x5,37(x3)

    nop
    nop
    nop
    nop
    nop
	
    lw  x9,0(x3)
    lhu x10,16(x3)
    lh  x11,22(x3)
    lbu x12,29(x3)
    lb  x13,34(x3)
    lbu x14,37(x3)
    lw  x15,8(x3)

    nop
    nop
    nop
    nop
    nop
	
    lh x5,22(x3)

    nop
    nop
    nop
    nop
    nop

    lhu x5,22(x3)

    nop
    nop
    nop
    nop
    nop

    lb x5,24(x3)

    nop
    nop
    nop
    nop
    nop
	
    lb x5,29(x3)

    nop
    nop
    nop
    nop
    nop
	
    lb x5,34(x3)

    nop
    nop
    nop
    nop
    nop
    lb x5,37(x3)

    nop
    nop
    nop
    nop
    nop

    lbu x5,24(x3)

    nop
    nop
    nop
    nop
    nop
	
    lbu x5,29(x3)

    nop
    nop
    nop
    nop
    nop
	
    lbu x5,34(x3)

    nop
    nop
    nop
    nop
    nop
    lbu x5,37(x3)

    nop
    nop
    nop
    nop
    nop
    
    # nops in between to prevent hazard
    nop             
    nop
    nop
    nop
    nop

    # test lui instruction
    lui x1, 512
    lui x2, 1024

    # nops in between to prevent hazard
    nop             
    nop
    nop
    nop
    nop

    # test auipc instruction
    auipc x3, 512
    auipc x3, 1024

    # nops in between to prevent hazard
    nop             
    nop
    nop
    nop
    nop
    
    # test addi instruction
    addi x5, x0, 4
    nop             
    nop
    nop
    nop
    nop
    addi x6, x5, 8

    # nops in between to prevent hazard
    nop
    nop
    nop
    nop
    nop

    # test slti instruction
    slti x7, x7, -20
    nop
    nop
    nop
    nop
    nop
    slti x8, x8, 20

    # nops in between to prevent hazard
    nop
    nop
    nop
    nop
    nop

    # test sltiu instruction
    sltiu x9, x9, 2000
    nop
    nop
    nop
    nop
    nop
    sltiu x10, x10, 20

    # nops in between to prevent hazard
    nop
    nop
    nop
    nop
    nop

    # test xori instruction
    xori x11, x11, 10
    nop
    nop
    nop
    nop
    nop
    xori x11, x11, 10

    # nops in between to prevent hazard
    nop
    nop
    nop
    nop
    nop

    # test ori instruction
    ori x12, x12, 10
    nop
    nop
    nop
    nop
    nop
    ori x12, x12, 15

    # nops in between to prevent hazard
    nop
    nop
    nop
    nop
    nop

    # test andi instruction
    andi x13, x13, 11
    nop
    nop
    nop
    nop
    nop
    andi x13, x13, 10

    # nops in between to prevent hazard
    nop
    nop
    nop
    nop
    nop

    # test slli instruction
    slli x14, x14, 2
    nop
    nop
    nop
    nop
    nop
    slli x14, x14, 2

    # nops in between to prevent hazard
    nop
    nop
    nop
    nop
    nop

    # test srli instruction
    srli x15, x15, 1
    nop
    nop
    nop
    nop
    nop
    srli x15, x15, 1

    # nops in between to prevent hazard
    nop
    nop
    nop
    nop
    nop

    # test srai instruction
    addi x16, x0, -16
    nop
    nop
    nop
    nop
    nop
    srai x16, x16, 2

    # nops in between to prevent hazard
    nop
    nop
    nop
    nop
    nop

    # test add instruction
    add x17, x17, x18
    nop
    nop
    nop
    nop
    nop
    add x18, x18, x10

    # nops in between to prevent hazard
    nop
    nop
    nop
    nop
    nop

    # test sub instruction
    sub x17, x17, x18
    nop
    nop
    nop
    nop
    nop
    sub x18, x18, x10

    # nops in between to prevent hazard
    nop
    nop
    nop
    nop
    nop

    # test sll instruction
    sll x19, x19, x3
    nop
    nop
    nop
    nop
    nop
    sll x19, x19, x3

    # nops in between to prevent hazard
    nop
    nop
    nop
    nop
    nop

    # test slt instruction
    sll x20, x20, x19
    nop
    nop
    nop
    nop
    nop
    sll x20, x19, x0

    # nops in between to prevent hazard
    nop
    nop
    nop
    nop
    nop

    # test sltu instruction
    sltu x19, x19, x3
    nop
    nop
    nop
    nop
    nop
    sltu x19, x19, x3

    # nops in between to prevent hazard
    nop
    nop
    nop
    nop
    nop

    # test xor instruction
    xor x21, x21, x22
    nop
    nop
    nop
    nop
    nop
    xor x22, x22, x23

    # nops in between to prevent hazard
    nop
    nop
    nop
    nop
    nop

    # test srl instruction
    srl x23, x23, x3
    nop
    nop
    nop
    nop
    nop
    srl x23, x23, x5

    # nops in between to prevent hazard
    nop
    nop
    nop
    nop
    nop

    # test sra instruction
    sra x24, x24, x16
    nop
    nop
    nop
    nop
    nop
    sra x24, x23, x5

    # nops in between to prevent hazard
    nop
    nop
    nop
    nop
    nop

    # test and instruction
    and x29, x29, x30
    nop
    nop
    nop
    nop
    nop
    sra x30, x30, x31

    # nops in between to prevent hazard
    nop
    nop
    nop
    nop
    nop

    # test or instruction
    or x25, x25, x26
    nop
    nop
    nop
    nop
    nop
    or x26, x26, x28

    # nops in between to prevent hazard
    nop
    nop
    nop
    nop
    nop

    slti x0, x0, -256 # this is the magic instruction to end the simulation
    nop               # preventing fetching illegal instructions
    nop
    nop
    nop
    nop
