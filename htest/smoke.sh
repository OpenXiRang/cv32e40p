#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CV="$ROOT/third_party/cv32e40p"
OUT="${1:-/tmp/cv32e40p_smoke}"
rm -rf "$OUT" && mkdir -p "$OUT"
verilator --binary -DVERILATOR -Wno-UNOPTFLAT -Wno-BLKANDNBLK -Wno-BLKSEQ -Wno-fatal \
  -I"$CV/rtl/include" -I"$CV/bhv" -I"$CV/bhv/include" -I"$CV/sva" \
  -I"$CV/rtl/vendor/pulp_platform_common_cells/include" \
  -Mdir "$OUT/obj" --top-module tb_cv32e40p \
  "$ROOT/third_party/cv32e40p/rtl/include/cv32e40p_apu_core_pkg.sv" \
  "$ROOT/third_party/cv32e40p/rtl/include/cv32e40p_fpu_pkg.sv" \
  "$ROOT/third_party/cv32e40p/rtl/include/cv32e40p_pkg.sv" \
  "$ROOT/third_party/cv32e40p/rtl/cv32e40p_if_stage.sv" \
  "$ROOT/third_party/cv32e40p/rtl/cv32e40p_cs_registers.sv" \
  "$ROOT/third_party/cv32e40p/rtl/cv32e40p_register_file_ff.sv" \
  "$ROOT/third_party/cv32e40p/rtl/cv32e40p_load_store_unit.sv" \
  "$ROOT/third_party/cv32e40p/rtl/cv32e40p_id_stage.sv" \
  "$ROOT/third_party/cv32e40p/rtl/cv32e40p_aligner.sv" \
  "$ROOT/third_party/cv32e40p/rtl/cv32e40p_decoder.sv" \
  "$ROOT/third_party/cv32e40p/rtl/cv32e40p_compressed_decoder.sv" \
  "$ROOT/third_party/cv32e40p/rtl/cv32e40p_fifo.sv" \
  "$ROOT/third_party/cv32e40p/rtl/cv32e40p_prefetch_buffer.sv" \
  "$ROOT/third_party/cv32e40p/rtl/cv32e40p_hwloop_regs.sv" \
  "$ROOT/third_party/cv32e40p/rtl/cv32e40p_mult.sv" \
  "$ROOT/third_party/cv32e40p/rtl/cv32e40p_int_controller.sv" \
  "$ROOT/third_party/cv32e40p/rtl/cv32e40p_ex_stage.sv" \
  "$ROOT/third_party/cv32e40p/rtl/cv32e40p_alu_div.sv" \
  "$ROOT/third_party/cv32e40p/rtl/cv32e40p_alu.sv" \
  "$ROOT/third_party/cv32e40p/rtl/cv32e40p_ff_one.sv" \
  "$ROOT/third_party/cv32e40p/rtl/cv32e40p_popcnt.sv" \
  "$ROOT/third_party/cv32e40p/rtl/cv32e40p_apu_disp.sv" \
  "$ROOT/third_party/cv32e40p/rtl/cv32e40p_controller.sv" \
  "$ROOT/third_party/cv32e40p/rtl/cv32e40p_obi_interface.sv" \
  "$ROOT/third_party/cv32e40p/rtl/cv32e40p_prefetch_controller.sv" \
  "$ROOT/third_party/cv32e40p/rtl/cv32e40p_sleep_unit.sv" \
  "$ROOT/third_party/cv32e40p/rtl/cv32e40p_core.sv" \
  "$ROOT/third_party/cv32e40p/rtl/vendor/pulp_platform_common_cells/src/cf_math_pkg.sv" \
  "$ROOT/third_party/cv32e40p/rtl/vendor/pulp_platform_common_cells/src/rr_arb_tree.sv" \
  "$ROOT/third_party/cv32e40p/rtl/vendor/pulp_platform_common_cells/src/lzc.sv" \
  "$ROOT/third_party/cv32e40p/rtl/cv32e40p_top.sv" \
  "$ROOT/third_party/cv32e40p/bhv/cv32e40p_sim_clock_gate.sv" \
  "$ROOT/htest/tb_smoke.sv"
"$OUT/obj/Vtb_cv32e40p" | grep -q "CV32E40P_SMOKE_OK"
