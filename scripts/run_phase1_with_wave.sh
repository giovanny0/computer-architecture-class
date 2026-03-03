#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

tmp_wave_tb="$(mktemp /tmp/wave_dump_XXXX.v)"
trap 'rm -f "$tmp_wave_tb"' EXIT

cat > "$tmp_wave_tb" <<'WAVE_TB'
module wave_dump;
  initial begin
    $dumpfile("wave.vcd");
    $dumpvars(0, tb_top);
  end
endmodule
WAVE_TB

echo "[wave] Compiling with external waveform helper..."
iverilog -o sim.out project_phase1.v "$tmp_wave_tb"
echo "[wave] Running simulation and generating wave.vcd..."
vvp sim.out
echo "[wave] Waveform generated at: $ROOT_DIR/wave.vcd"
