# RV32I core | Post-route results

[GitHub Actions run 50876318063](https://github.com/Priyansh2624/rv32i-rtl-to-gds/actions/runs/50876318063) · SKY130A · 100 ns target · commit `c94f8d7`

**GDS generated. Electrical checks remain open.** The layout covers the processor core only. The memory models used in RTL simulation are external to this block.

## Layout

KLayout read the final GDS and the converted OASIS model with the same top cell, 88 cell definitions and bounding box of 454.965 × 465.685 µm. These dimensions describe the layout extent. LibreLane reports a die area of 211,870 µm² and a core area of 196,808 µm².

| Metric | Result |
| --- | ---: |
| Standard cells excluding fill | 11,145 |
| Standard-cell area | 98,694.7 µm² |
| Core utilisation | 50.15% |
| Fill cells | 28,809 |
| Sequential cells | 1,056 |
| Hard macros | 0 |
| Routing, Magic and KLayout DRC errors | 0 each |
| LVS errors | 0 |
| Antenna violations | 0 |

## Timing and estimated power

The nine reported corners show zero setup and hold violations. All nine also report excessive capacitance and transition times. Counts below are per corner and may include the same pins across corners.

| Corner | Setup slack (ns) | Hold slack (ns) | Max cap violations | Max slew violations | Power (mW) |
| --- | ---: | ---: | ---: | ---: | ---: |
| `nom_tt_025C_1v80` | 44.7897 | 0.4517 | 1 | 839 | 1.121667 |
| `nom_ss_100C_1v60` | 30.7920 | 1.1133 | 47 | 2974 | 0.936810 |
| `nom_ff_n40C_1v95` | 50.1446 | 0.2025 | 1 | 371 | 1.306877 |
| `min_tt_025C_1v80` | 45.4048 | 0.4395 | 1 | 659 | 1.098254 |
| `min_ss_100C_1v60` | 31.7632 | 1.0897 | 36 | 2572 | 0.918352 |
| `min_ff_n40C_1v95` | 50.5496 | 0.1890 | 1 | 210 | 1.279152 |
| `max_tt_025C_1v80` | 44.1903 | 0.4619 | 1 | 937 | 1.145765 |
| `max_ss_100C_1v60` | 29.7473 | 1.1314 | 56 | 3474 | 0.955727 |
| `max_ff_n40C_1v95` | 49.7452 | 0.2139 | 1 | 477 | 1.335332 |

At nominal interconnect, typical process, 25 °C and 1.80 V, the post-route power estimate is 1.121667 mW. Treat this as a tool estimate. No measured workload power is established.

## What to investigate

1. The worst reported setup path runs from `imem_rdata[24]` to `dmem_wdata[4]`. The run used fallback SDC constraints with a 20 ns input delay. Define realistic external instruction and data memory budgets for placement and signoff. Review register-to-register setup coverage because the summary shows N/A for that column. This run does not establish maximum system frequency.
2. In `55-openroad-stapostpnr/max_ss_100C_1v60/checks.rpt`, inspect the loads on `clkbuf_0_clk/X` (0.289751 pF against 0.200000 pF) and `fanout962/X`. Trace the driver of `_05295_/A1` (2.304292 ns slew against 0.750000 ns). Check fanout and routing before changing buffer sizing or splitting loads.
3. Repeat post-route checks across all corners after repairs. Confirm DRC, LVS and antenna counts remain zero. The green workflow status alone does not certify electrical closure.

## Source files

The metrics are from `final/metrics.json`, the post-route `summary.rpt` and per-corner `power.rpt` files in run `RUN_2026-12-21_19-07-32`. The viewer uses a static conversion of `final/gds/rv32i_core.gds`. Replace the model and update its label when publishing a new build.
