#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

LOG_DIR="$ROOT_DIR/output_logs"
mkdir -p "$LOG_DIR"

stamp="$(date +%m%d%H%M%S)"
run_num=1
while [[ -e "$LOG_DIR/log-${stamp}-${run_num}.log" ]]; do
  ((run_num++))
done
log_file="$LOG_DIR/log-${stamp}-${run_num}.log"

{
  echo "[step 1/3] Preparing output folder..."
  echo "[step 2/3] Compiling project_phase1.v with iverilog..."
  iverilog -o sim.out project_phase1.v
  echo "[step 3/3] Running simulation with vvp..."
  vvp sim.out
  echo "[done] Output has been logged to: $log_file"
} 2>&1 | tee "$log_file"
