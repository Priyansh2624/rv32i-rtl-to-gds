# P1 - Array Sum

# Store ten values into data memory
addi x5, x0, 0          # x5 = array base address
addi x6, x0, 1          # x6 = current value
addi x7, x0, 10         # x7 = count

setup:
    sw   x6, 0(x5)
    addi x5, x5, 4
    addi x6, x6, 1
    addi x7, x7, -1
    bne  x7, x0, setup

# Sum the ten values
addi x5, x0, 0          # x5 = array base
addi x7, x0, 10         # x7 = count
addi x10, x0, 0         # x10 = sum

sum_loop:
    lw   x8, 0(x5)
    add  x10, x10, x8
    addi x5, x5, 4
    addi x7, x7, -1
    bne  x7, x0, sum_loop

# Infinite self-branch
done:
    beq  x0, x0, done
