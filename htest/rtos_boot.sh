#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CV="$ROOT/third_party/cv32e40p"
OUT="${1:-/tmp/cv32e40p_rtos}"
rm -rf "$OUT" && mkdir -p "$OUT"

FK="${FREERTOS_KERNEL:-/tmp/os-cache/FreeRTOS-Kernel}"
if [ ! -d "$FK/portable/GCC/RISC-V" ]; then
  mkdir -p "$(dirname "$FK")"
  git clone --depth=1 https://github.com/FreeRTOS/FreeRTOS-Kernel.git "$FK"
fi

riscv64-unknown-elf-gcc -march=rv32im_zicsr -mabi=ilp32 -Os -ffreestanding -nostdlib \
  -DportasmHANDLE_INTERRUPT=0 -I"$ROOT/htest" -I"$ROOT/htest/include" -I"$FK/include" \
  -I"$FK/portable/GCC/RISC-V" \
  -I"$FK/portable/GCC/RISC-V/chip_specific_extensions/RV32I_CLINT_no_extensions" \
  -T "$ROOT/htest/rtos.ld" \
  "$ROOT/htest/rtos_start.S" "$ROOT/htest/rtos_app.c" \
  "$FK/tasks.c" "$FK/queue.c" "$FK/list.c" \
  "$FK/portable/MemMang/heap_4.c" \
  "$FK/portable/GCC/RISC-V/port.c" \
  "$FK/portable/GCC/RISC-V/portASM.S" \
  -lgcc -o "$OUT/rtos.elf"

riscv64-unknown-elf-size "$OUT/rtos.elf"
riscv64-unknown-elf-objcopy -O binary "$OUT/rtos.elf" "$OUT/rtos.bin"
python3 - "$OUT/rtos.bin" "$OUT/rtos.hex" <<'HEXPY'
import sys
b = open(sys.argv[1], "rb").read()
b += b"\x00" * ((-len(b)) % 4)
with open(sys.argv[2], "w") as out:
    for i in range(0, len(b), 4):
        out.write(f"{int.from_bytes(b[i:i+4], 'little'):08x}\n")
HEXPY

verilator --binary -DVERILATOR -Wno-UNOPTFLAT -Wno-BLKANDNBLK -Wno-BLKSEQ -Wno-fatal \
  -I"$CV/rtl/include" -I"$CV/bhv" -I"$CV/bhv/include" -I"$CV/sva" \
  -I"$CV/rtl/vendor/pulp_platform_common_cells/include" \
  -Mdir "$OUT/obj" --top-module tb_rtos \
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
  "$ROOT/htest/tb_rtos.sv"
(cd "$OUT" && "$OUT/obj/Vtb_rtos") | tee "$OUT/sim.log"
grep -q "FREERTOS_CV32E40P_RTL_PASS" "$OUT/sim.log"
