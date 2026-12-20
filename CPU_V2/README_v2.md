# CPU v2 — 16-Bit Datapath, Data RAM, Status Flags & Python Assembler (`cpu_v2`)

`v2` upgrades the core into a Turing-complete **16-bit Harvard processor** capable of executing conditional `for`/`while` loops, reading/writing Data Memory, and printing numeric output to the host terminal. It also introduces a **two-pass Python assembler (`asm.py`)** to compile human-readable `.asm` source code into Verilog hex files.

---

## What Changed From `v1` -> `v2`

* **16-Bit Data Path (`REGISTER_WIDTH = 16`):** Expanded general-purpose registers (`R0`–`R7`) and Data RAM words from 8 bits to 16 bits, preventing overflow during multiplication and multi-step arithmetic.
* **Status Flag Register (`flag_register.v`):** Added a synchronous sequential register that latches `zero_flag` and `neg_flag` exclusively during ALU instructions (`flag_write_en = 1`), enabling reliable multi-cycle conditional branches (`JZ` and `JNZ`).
* **Data Memory & MMIO Print Port (`ram.v`):** Added `256 × 16-bit` (`512 Bytes`) RAM supporting `LOAD rd, [rs1]` and `STORE [rs1], rs2`, with Memory-Mapped Console Output at address `255` (`0xFF`).
* **3-Way Write-Back MUX:** Replaced the 1-bit `use_imm` selector with a 2-bit `write_back_sel` bus (`00`: ALU result, `01`: zero-extended immediate, `10`: Data RAM).
* **Two-Pass Python Assembler (`asm.py`):** Resolves forward and backward symbolic labels (`LOOP:`, `HALT:`) in Pass 1 and emits `$readmemh`-compatible 16-bit hex words in Pass 2.

---

## Running the Fibonacci Benchmark (`fib.asm`)

```bash
python3 asm.py fib.asm program.hex
iverilog -o fib_sim cpu_v2_tb.v
vvp fib_sim
```
**Expected Output:** Computes and prints the first 20 Fibonacci numbers (`1, 1, 2, 3, 5, ... 6765`) via MMIO address `255`.
