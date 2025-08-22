    .section .text
    .globl   _start
_start:
# ===========================================================
# BRANCH AND JUMP INSTRUCTIONS
# ===========================================================

# Initialize test values
    addi     x1, x0, 5              # x1 = 5
    addi     x2, x0, 5              # x2 = 5
    addi     x3, x0, 10             # x3 = 10
    addi     x4, x0, -5             # x4 = -5

    nop
    nop
    nop
    nop
    nop

# ===========================================================
# Test BEQ
# ===========================================================
    beq      x1, x2, beq_target1    # should branch (x1 == x2)
    addi     x5, x0, 100            # should be skipped
    j        beq_test2              # should be skipped

beq_target1:
    addi     x5, x0, 200            # should be executed (x5 = 200)

beq_test2:
    beq      x1, x3, beq_target2    # should not branch (x1 != x3)
    addi     x6, x0, 300            # should be executed
    j        beq_end

beq_target2:
    addi     x6, x0, 400            # should be skipped

beq_end:
    nop
    nop
    nop
    nop
    nop

# ===========================================================
# Test BNE
# ===========================================================
    bne      x1, x3, bne_target1    # should branch (x1 != x3)
    addi     x7, x0, 500            # should be skipped
    j        bne_test2              # should be skipped

bne_target1:
    addi     x7, x0, 600            # should be executed (x7 = 600)

bne_test2:
    bne      x1, x2, bne_target2    # should not branch (x1 == x2)
    addi     x8, x0, 700            # should be executed
    j        bne_end

bne_target2:
    addi     x8, x0, 800            # should be skipped

bne_end:
    nop
    nop
    nop
    nop
    nop

# ===========================================================
# Test BLT
# ===========================================================
    blt      x4, x1, blt_target1    # should branch (-5 < 5)
    addi     x9, x0, 900            # should be skipped
    j        blt_test2              # should be skipped

blt_target1:
    addi     x9, x0, 1000           # should be executed (x9 = 1000)

blt_test2:
    blt      x1, x4, blt_target2    # should not branch (5 !< -5)
    addi     x10, x0, 1100          # should be executed
    j        blt_end

blt_target2:
    addi     x10, x0, 1200          # should be skipped

blt_end:
    nop
    nop
    nop
    nop
    nop

# ===========================================================
# Test BGE
# ===========================================================
    bge      x1, x4, bge_target1    # should branch (5 >= -5)
    addi     x11, x0, 1300          # should be skipped
    j        bge_test2              # should be skipped

bge_target1:
    addi     x11, x0, 1400          # should be executed (x11 = 1400)

bge_test2:
    bge      x4, x1, bge_target2    # should not branch (-5 !>= 5)
    addi     x12, x0, 1500          # should be executed
    j        bge_end

bge_target2:
    addi     x12, x0, 1600          # should be skipped

bge_end:
    nop
    nop
    nop
    nop
    nop

# ===========================================================
# Test BLTU
# ===========================================================
    addi     x13, x0, -1            # x13 = -1 (0xFFFFFFFF in unsigned)
    addi     x14, x0, 10            # x14 = 10

    bltu     x14, x13, bltu_target1 # should branch (10 < 0xFFFFFFFF)
    addi     x15, x0, 1700          # should be skipped
    j        bltu_test2             # should be skipped

bltu_target1:
    addi     x15, x0, 1800          # should be executed (x15 = 1800)

bltu_test2:
    bltu     x13, x14, bltu_target2 # should not branch (0xFFFFFFFF !< 10)
    addi     x16, x0, 1900          # should be executed
    j        bltu_end

bltu_target2:
    addi     x16, x0, 2000          # should be skipped

bltu_end:
    nop
    nop
    nop
    nop
    nop

# ===========================================================
# Test BGEU
# ===========================================================
    bgeu     x13, x14, bgeu_target1 # should branch (0xFFFFFFFF >= 10)
    addi     x17, x0, 2040          # should be skipped
    j        bgeu_test2             # should be skipped

bgeu_target1:
    lui      x17, 1                 # x17 = 0x1000
    addi     x17, x17, 200          # x17 = 4296 (0x1000 + 200)

bgeu_test2:
    bgeu     x14, x13, bgeu_target2 # should not branch (10 !>= 0xFFFFFFFF)
    lui      x18, 1                 # x18 = 0x1000
    addi     x18, x18, 300          # x18 = 4396 (0x1000 + 300)
    j        bgeu_end

bgeu_target2:
    lui      x18, 1                 # should be skipped
    addi     x18, x18, 400          # should be skipped

bgeu_end:
    nop
    nop
    nop
    nop
    nop

# ===========================================================
# Test JAL
# ===========================================================
    addi     x19, x0, 0             # clear x19
    jal      x31, jal_target        # jump to jal_target, save return address in x31
    lui      x20, 1                 # x20 = 0x1000 (executed after return)
    addi     x20, x20, 600          # x20 = 4696 (executed after return)
    j        jal_end

jal_target:
    lui      x19, 1                 # x19 = 0x1000
    addi     x19, x19, 500          # x19 = 4596
    jalr     x0, x31, 0             # return using jalr with ra (x31)

jal_end:
    nop
    nop
    nop
    nop
    nop

# ===========================================================
# Test JALR
# ===========================================================
    addi     x21, x0, 0             # clear x21
    auipc    x22, 0                 # get pc
    addi     x22, x22, 20           # x22 = pc + 20
    jalr     x30, x22, 0            # jump to jalr_target, save return in x30
    lui      x23, 1                 # x23 = 0x1000 (executed after return)
    addi     x23, x23, 800          # x23 = 4896 (executed after return)
    j        jalr_end

jalr_target:
    lui      x21, 1                 # x21 = 0x1000
    addi     x21, x21, 700          # x21 = 4796
    jalr     x0, x30, 0             # return using x30

jalr_end:
    nop
    nop
    nop
    nop
    nop

# ===========================================================
# Test loop
# ===========================================================
    addi     x24, x0, 0             # initialize counter
    addi     x25, x0, 5             # loop count

basic_loop:
    addi     x24, x24, 1            # increment counter
    bne      x24, x25, basic_loop   # loop if counter != loop count

    nop
    nop
    nop
    nop
    nop

    slti     x0, x0, -256           # this is the magic instruction to end the simulation
    nop                             # preventing fetching illegal instructions
    nop
    nop
    nop
    nop