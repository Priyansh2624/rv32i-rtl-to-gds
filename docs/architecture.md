# Inside the single-cycle datapath

[Project overview](../README.md) · [Core wiring](../rtl/rv32i_core.v)

## Hardware boundary

The CPU drives a 32-bit instruction address and consumes a 32-bit instruction. The separate data bus exposes a 32-bit byte address, 32-bit write data, four byte strobes and 32-bit read data. No ready signal stalls the core. The simulation memories read combinationally and commit enabled stores on a rising edge.

| RTL files | Function |
| --- | --- |
| pc.v, next_pc.v | Store the PC and choose the sequential, branch or jump target |
| control_unit.v, alu_decoder.v | Decode the opcode and function fields into control signals |
| regfile.v | Two combinational reads and one synchronous write |
| imm_gen.v | Assemble I, S, B, U and J immediates |
| alu.v, mux2.v, mux4.v | Select operands, calculate results and select the write-back source |
| branch_unit.v | Compare register values for conditional branches |
| lsu.v | Align subword data, select byte lanes and extend loaded values |
| rv32i_top.v, imem.v, dmem.v | Connect the core to program and data memories in simulation |

## Instruction behaviour

The ALU supports addition, subtraction, logic, shifts and signed or unsigned comparisons. Other paths handle loads, stores, branches, JAL, JALR, LUI and AUIPC. The control unit treats FENCE and SYSTEM encodings as no-ops. The tests demonstrate a subset of RV32I behaviour. They do not establish full ISA compliance or exception support.

## Example from P1

The [array-sum program](../programs/p1_array_sum.s) first writes 1 through 10 into consecutive words. During the last iteration, x5 addresses byte 36. The load reads that word into x8. On the next cycle, the ALU adds x8 to x10 and the register file captures 55. The pointer advances by four bytes and the loop count drops to zero. The branch falls through to the terminal self-branch.

A real memory integration must budget the time from the core address output through memory and back to the consuming register. A synchronous memory with an extra read cycle would require changes to the controller.
