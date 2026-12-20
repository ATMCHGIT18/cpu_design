# CPU v4 — AI System-on-Chip with Signed Fixed-Point NPU (`cpu_v4`)

`v4` transforms the processor into a heterogeneous **AI System-on-Chip (SoC)** by integrating a dedicated **Neural Processing Unit (`npu_accelerator`)** alongside the 16-bit RISC CPU core. Inspired by systolic/vector dot-product engines in modern NPUs, it offloads signed fixed-point vector multiplications from software assembly loops into single-cycle-per-element hardware execution.

---

## What Changed From `v3` -> `v4`

* **Signed Multiply-Accumulate Core (`mac.v`):** Implements a synchronous `16-bit × 16-bit -> 32-bit` Two's Complement MAC unit (`acc <= acc + (a * b)`) with `clear_acc` control and wide accumulation to prevent intermediate overflow.
* **FSM-Controlled NPU Accelerator (`npu_accelerator.v`):**
  * **3-State Control FSM (`S_IDLE`, `S_RUN`):** Streams one activation and one weight per clock cycle over `vec_len` iterations (`N` MACs in `N` clock cycles).
  * **On-Chip Weight ROM:** `4,096 × 16-bit` (`8 KB`) signed weight memory (`weight_rom`) preloaded via `$readmemh` for quantized neural network layers.
  * **Fixed-Point Barrel Shifter:** Applies arithmetic right-shift (`acc >>> shift_amt`) to rescale `Q8.8` / `Q4.4` products back into 16-bit signed integers while preserving the sign bit.
* **Dual-Port Data RAM & MMIO Control Bus (`248..252`):** Added a second asynchronous read port (`npu_addr` / `npu_read_data`) to `ram.v` so the NPU streams input vectors directly from RAM while the CPU polls `NPU_BUSY` (`addr 251`) and retrieves `NPU_RESULT` (`addr 252`).

---

## Running the Neural Network Inference Test (`npu_test.asm`)

```bash
python3 asm.py npu_test.asm npu_test.hex
iverilog -o npu_sim npu_tb.v
vvp npu_sim
```
**Verification:** Computes the signed `Q4.4` fixed-point dot product of input vector `[2.0, -3.0, 4.0, 1.0]` (`[32, -48, 64, 16]`) and weights `[1.5, 2.0, -0.5, 3.0]` (`[24, 32, -8, 48]`), returning `-32` (`-2.0` in `Q4.4`) via MMIO register `252`.
