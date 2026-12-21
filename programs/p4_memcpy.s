# P4 - Byte-wise memcpy

# Initialize source memory

lui  x5, 0xA1B2C
addi x5, x5, 0x3D4
sw   x5, 0(x0)

lui  x5, 0x11223
addi x5, x5, 0x344
sw   x5, 4(x0)

lui  x5, 0x55667
addi x5, x5, 0x788
sw   x5, 8(x0)

lui  x5, 0x99AAC
addi x5, x5, -1076
sw   x5, 12(x0)

# Copy 13 bytes

addi x5, x0, 0         # source = 0x00
addi x6, x0, 256       # destination = 0x100
addi x7, x0, 13        # count = 13

copy_loop:
    lbu  x8, 0(x5)
    sb   x8, 0(x6)

    addi x5, x5, 1
    addi x6, x6, 1
    addi x7, x7, -1

    bne  x7, x0, copy_loop

# Re-read first copied byte
addi x9, x0, 256       # x9 = 0x100

lb   x11, 0(x9)        # signed byte
lbu  x12, 0(x9)        # unsigned byte

# Infinite self-branch
done:
    beq  x0, x0, done
