# P2 - GCD by subtraction
# Computes gcd(1071, 462) and leaves the result in x10.

addi x5, x0, 1071       # x5 = 1071
addi x6, x0, 462        # x6 = 462

gcd_loop:
    beq  x5, x6, gcd_done
    blt  x5, x6, subtract_x6  # If x5 < x6, reduce x6
    bge  x5, x6, subtract_x5  # Otherwise, reduce x5
    beq  x0, x0, gcd_loop     # Defensive fallback; not reached for valid operands

subtract_x6:
    sub  x6, x6, x5
    beq  x0, x0, gcd_loop

subtract_x5:
    sub  x5, x5, x6
    beq  x0, x0, gcd_loop

gcd_done:
    addi x10, x5, 0       # x10 = GCD

# Infinite self-branch, as required by the assignment
done:
    beq  x0, x0, done
