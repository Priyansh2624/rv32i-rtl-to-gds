#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build

SOURCES=(testbench/*.v rtl/*.v)

for prog in p1 p2 p3 p4; do
  echo "========== Building and running ${prog^^} =========="
  iverilog -g2012 -Irtl -s "tb_${prog}" -o "build/tb_${prog}.vvp" "${SOURCES[@]}"
  vvp "build/tb_${prog}.vvp"
done
