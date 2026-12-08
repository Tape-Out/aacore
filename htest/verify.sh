#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
O=$(realpath -m "${1:-build/verify}")
rm -rf "$O"; mkdir -p "$O"
verilator --binary --assert -Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL -Mdir "$O/obj" --top-module aacore_tb rtl/aacore_top.sv htest/aacore_tb.sv
"$O/obj/Vaacore_tb" | tee "$O/verify.log"
grep -q '^PASS aacore:' "$O/verify.log"
