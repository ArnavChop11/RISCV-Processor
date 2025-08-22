    .section .text
    .globl   _start
_start:
# load immediate values into registers
    #auipc    x4, 256
    #addi     x5, x0, 32

    nop
    nop
    nop
    nop
    nop

    addi     x1, x0, 1
    addi     x2, x0, 2
    addi     x3, x0, 3
    addi     x4, x0, 4
    addi     x5, x0, 5
    addi     x6, x0, 6
    addi     x7, x0, 7
    addi     x8, x0, 8
    addi     x9, x0,9
    addi     x10, x0, 10
    addi     x11, x0, 11
    addi     x12, x0, 12
    addi     x13, x0, 13
    addi     x14, x0, 14
    addi     x15, x0, 15
    addi     x16, x0, 16
    addi     x17, x0, 17
    addi     x18, x0, 18
    addi     x19, x0, 19
    addi     x20, x0, 20
    addi     x21, x0, 21
    addi     x22, x0, 22
    addi     x23, x0, 23
    addi     x24, x0, 24
    addi     x25, x0, 25
    addi     x26, x0, 26
    addi     x27, x0, 27
    addi     x28, x0, 28
    addi     x29, x0, 29
    addi     x30, x0, 30
    addi     x31, x0, 31

# nops in between to prevent hazard
    nop
    nop
    nop
    nop
    nop

# test lui instruction
    lui      x1, 512
    lui      x2, 1024

# test auipc instruction
    auipc    x3, 512
    auipc    x4, 1024

# test addi instruction
    addi     x5, x0, 4
    addi     x6, x5, 8

# test slti instruction
    slti     x7, x7, -20
    slti     x8, x8, 20

# test sltiu instruction
    sltiu    x9, x9, -20
    sltiu    x10, x10, 20

# test xori instruction
    xori     x11, x11, 10
    xori     x11, x11, 10


# test ori instruction
    ori      x12, x12, 10
    ori      x12, x12, 15

# test andi instruction
    andi     x13, x13, 11
    nop
    nop
    nop
    nop
    nop
    andi     x13, x13, 10

# test slli instruction
    slli     x14, x14, 2
    slli     x14, x14, 2

# test srli instruction
    srli     x15, x15, 1
    srli     x15, x15, 1

# test srai instruction
    addi     x16, x0, -16
    srai     x16, x16, 2

# test add instruction
    add      x17, x17, x18
    add      x18, x18, x10

# test sub instruction
    sub      x17, x17, x18
    sub      x18, x18, x10

# test sll instruction
    sll      x19, x19, x3
    sll      x19, x19, x4

# test slt instruction
    sll      x20, x20, x19
    sll      x20, x19, x0

# test sltu instruction
    sltu     x19, x19, x3
    sltu     x19, x19, x4

# test xor instruction
    xor      x21, x21, x22
    xor      x22, x22, x23

# test srl instruction
    srl      x23, x23, x4
    srl      x23, x23, x5

# test sra instruction
    sra      x24, x24, x16
    sra      x24, x23, x5

# test and instruction
    and      x29, x29, x30
    and      x30, x30, x31

# test or instruction
    or       x25, x25, x26
    or       x26, x26, x28

# test mul instruction (basic multiplication)
    addi     x6, x0, 7     # x6 = 7
    addi     x7, x0, 9     # x7 = 9
    mul      x8, x6, x7    # x8 = x6 * x7 = 63

# test mulh instruction (upper bits of signed*signed)
    addi     x9, x0, -100  # x9 = -100
    addi     x10, x0, 200  # x10 = 200
    # nop
    # nop
    # nop
    # nop
    # nop
    mulh     x11, x9, x10  # x11 = high bits of -100 * 200 = -20000 (high bits)

# test mulhsu instruction (upper bits of signed*unsigned with unsigned that could be interpreted as signed)
    addi     x12, x0, -50  # x12 = -50
    addi     x13, x0, -40   # x13 = -40
    # nop
    # nop
    # nop
    # nop
    # nop
    mulhsu   x14, x12, x13 # x14 = high bits of -50 * 40 (signed * unsigned)

# test mulhu instruction (upper bits of unsigned*unsigned)
    lui      x15, 256      # x15 = 256 * 4096
    lui      x16, 512      # x16 = 512 * 4096
    # nop
    # nop
    # nop
    # nop
    # nop
    mulhu    x17, x15, x16 # x17 = high bits of unsigned multiply

# test div instruction (signed division with overflow)
    li     x18, 0x80000000  
    li     x19, -1    
    # nop
    # nop
    # nop
    # nop
    # nop
    div      x20, x18, x19 # x20 = 100 / 7 = 14

# test division by zero
    addi     x21, x0, 50   # x21 = 50
    addi     x22, x0, 0    # x22 = 0
    # nop
    # nop
    # nop
    # nop
    # nop
    div      x23, x21, x22 # x23 = 50 / 0 = -1

# test divu instruction (unsigned division with dividend that could be interpreted as negative)
    addi     x21, x0, -1  # x21 = 100
    addi     x22, x0, 8    # x22 = 8
    # nop
    # nop
    # nop
    # nop
    # nop
    divu     x23, x21, x22 # x23 = 100 / 8 = 12 (unsigned)

# test remainder with division by zero
    addi     x27, x0, 50   # x27 = 50
    addi     x28, x0, 0    # x28 = 0
    # nop
    # nop
    # nop
    # nop
    # nop
    rem      x29, x27, x28 # x29 = 50 % 0 = 50 (dividend)

# test remu instruction (unsigned remainder)
    addi     x30, x0, 100  # x30 = 100
    addi     x31, x0, 8    # x31 = 8
    # nop
    # nop
    # nop
    # nop
    # nop
    remu     x1, x30, x31  # x1 = 100 % 8 = 4 (unsigned)

    slti     x0, x0, -256  # this is the magic instruction to end the simulation
    nop                    # preventing fetching illegal instructions
    nop
    nop
    nop
    nop
