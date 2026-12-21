# Verification evidence

[Project overview](../README.md) · [Full simulation log](simulation-results.txt) · [Self-checking testbench](../testbench/tb_rv32i.v)

## Static checks

The lint job selects rv32i_core. The flag `-Wno-fatal` allows warnings, so a successful job does not imply a warning-free design.

![Verilator command and completed lint job](../images/rv32i/lint.webp)

## Functional tests

Each wrapper selects a program and expected state. The testbench watches for a repeating PC or timeout, checks all 32 registers and compares selected memory words. A mismatch causes a fatal simulation error. The 243 comparisons count final values, not unique instructions or coverage points.

![P1 completes with 48 successful comparisons before P2 starts](../images/rv32i/program.webp)

The short program images leave unused entries in the 1,024-word instruction array uninitialised. The readmemh warning identifies this difference in length. To inspect the waveform, run `bash run_tests.sh` followed by `gtkwave build/p1_rv32i.vcd`. Compare the PC, destination and write-back data with the trace in the README. A dash means the write enable was low.

## Physical build

![Completed SKY130 job showing layout and artifact steps](../images/rv32i/physical.webp)

The workflow checks for a nonempty GDS file. Electrical limits require separate report review. The uploaded VCDs cover RTL simulation only. A gate-level test should check externally visible bus transactions because synthesis can change internal register names.
