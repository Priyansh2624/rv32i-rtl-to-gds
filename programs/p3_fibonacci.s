# P3 - Fibonacci

addi x5, x0, 64        # x5 = 0x40, destination address
addi x6, x0, 0         # x6 = first Fibonacci value
addi x7, x0, 1         # x7 = second Fibonacci value
addi x8, x0, 15        # x8 = count

fib_loop:
    sw   x6, 0(x5)

    add  x9, x6, x7
    addi x6, x7, 0
    addi x7, x9, 0

    addi x5, x5, 4
    addi x8, x8, -1
    bne  x8, x0, fib_loop

addi x10, x0, 15       # x10 = number of values

# Infinite self-branch
done:
    beq  x0, x0, done
