# Custom 16-Bit Harvard RISC Processor & Neural Processing Unit (AI SoC)

A ground-up, synthesizable **16-bit Harvard RISC Processor and AI System-on-Chip (SoC)** designed in Verilog HDL, complete with a **two-pass Python assembler**, a **Memory-Mapped I/O (MMIO) ASCII game engine**, and a **hardware Multiply-Accumulate (MAC) Neural Processing Unit (NPU)** for fixed-point neural network inference.

---

## Project Architecture & Evolution

Rather than jumping straight to a monolithic processor, this repository documents an iterative, bottom-up hardware design progression across four architectural milestones:

| Version | Module | Data Path | Key Hardware Additions | Software / Workload Milestone |
| :--- | :--- | :---: | :--- | :--- |
| **[`v1/`](./v1)** | `simple_cpu` | 8-bit | Program Counter, 8-register file, combinational ALU, 16-bit instruction decoder, 2-way write-back MUX | Basic arithmetic & unconditional jump verification |
| **[`v2/`](./v2)** | `cpu_v2` | 16-bit | Status Flag Register (`Z`, `N`), 512 B Data RAM (`LOAD`/`STORE`), MMIO console print port (`255`), 3-way write-back MUX | Two-pass Python Assembler (`asm.py`) + 20-term Fibonacci generator |
| **[`v3/`](./v3)** | `cpu_v3` | 16-bit | 16-level Hardware Call Stack (`CALL`/`RET`), 8×8 MMIO ASCII framebuffer (`128..191`), keyboard input (`253`) | Interactive *Space Dodger* ASCII game running on bare metal |
| **[`v4/`](./v4)** | `cpu_v4` | 16-bit + 32-bit Acc | Dual-port Data RAM, signed `16×16 -> 32-bit` MAC unit, FSM-controlled NPU (`4K × 16-bit` Weight ROM, MMIO `248..252`) | Hardware-accelerated signed fixed-point neural network dot-product inference |
| **[`docs/`](./docs)** | `docs` | Documentations and my research paths for this project. |
---

## System Specifications (`cpu_v4` SoC)

* **Architecture:** 16-Bit Single-Cycle Harvard RISC Core + Memory-Mapped NPU Co-Processor
* **Target Simulation Clock:** 100 MHz (`10 ns` clock period)
* **Register File:** `8 × 16-bit` general-purpose registers (`R0`–`R7`), `2-bit` status flag register (`Zero`, `Negative`), and a `16-level` LIFO hardware call stack
* **Memory Hierarchy:**
  * **Instruction ROM:** `256 × 16-bit` (`512 Bytes`)
  * **Data Memory (Dual-Port RAM):** `256 × 16-bit` (`512 Bytes`) with dedicated MMIO peripheral mapping
  * **NPU Weight ROM:** `4,096 × 16-bit` (`8 KB`) signed fixed-point weight storage
* **Toolchain:** Custom two-pass Python assembler (`assembler.py`) supporting symbolic labels, comments, hex generation (`$readmemh`), and full 16-bit ISA encoding

---

## 16-Bit Instruction Set Architecture (ISA)

All instructions are fixed-width **16-bit words (`[15:0]`)** decoded in a single cycle:

| Opcode (`[15:12]`) | Mnemonic | Format | Operation | Flags Updated |
| :---: | :--- | :--- | :--- | :---: |
| `0000` | `ADD rd, rs1, rs2` | R-Type | `rd = rs1 + rs2` | `Z`, `N` |
| `0001` | `SUB rd, rs1, rs2` | R-Type | `rd = rs1 - rs2` | `Z`, `N` |
| `0010` | `AND rd, rs1, rs2` | R-Type | `rd = rs1 & rs2` | `Z`, `N` |
| `0011` | `OR rd, rs1, rs2` | R-Type | `rd = rs1 | rs2` | `Z`, `N` |
| `0100` | `MUL rd, rs1, rs2` | R-Type | `rd = (rs1 * rs2)[15:0]` | `Z`, `N` |
| `0101` | `XOR rd, rs1, rs2` | R-Type | `rd = rs1 ^ rs2` | `Z`, `N` |
| `0110` | `NOT rd, rs1` | R-Type | `rd = ~rs1` | `Z`, `N` |
| `0111` | `SHR rd, rs1, rs2` | R-Type | `rd = rs1 >> rs2` | `Z`, `N` |
| `1000` | `SHL rd, rs1, rs2` | R-Type | `rd = rs1 << rs2` | `Z`, `N` |
| `1001` | `LDI rd, imm` | I-Type | `rd = zero_extend(imm[7:0])` | — |
| `1010` | `JMP imm` | J-Type | `PC = imm[7:0]` | — |
| `1011` | `JZ imm` | J-Type | `if (Z == 1) PC = imm[7:0]` | — |
| `1100` | `JNZ imm` | J-Type | `if (Z == 0) PC = imm[7:0]` | — |
| `1101` | `LOAD rd, [rs1]` | M-Type | `rd = RAM[rs1[7:0]]` | — |
| `1110` | `STORE [rs1], rs2` | M-Type | `RAM[rs1[7:0]] = rs2` | — |
| `1111` | `CALL imm` / `RET` / `NOP` | S-Type | Bit `11=0`: Push `PC+1`, `PC=imm`; Bit `11=1`: Pop `PC` | — |

---

## Memory-Mapped I/O (MMIO) Address Map

| RAM Address | Access | Peripheral / Register | Function |
| :---: | :---: | :--- | :--- |
| `0` – `127` | R/W | General-Purpose RAM | Program variables, vectors, and game state |
| `128` – `191` | R/W | ASCII Framebuffer | `8 × 8` character screen buffer (`row * 8 + col + 128`) |
| `248` | W | `NPU_IN_ADDR` | Base RAM address of input activation vector |
| `249` | W | `NPU_W_ADDR` | Base Weight ROM address of model weights |
| `250` | W | `NPU_LEN` | Vector length N for dot-product computation |
| `251` | W / R | `NPU_SHIFT` / `NPU_BUSY` | Write: arithmetic right-shift (`>>>`); Read: `1` while busy |
| `252` | W / R | `NPU_START` / `NPU_RESULT` | Write: pulse NPU start; Read: scaled 16-bit signed dot product |
| `253` | R | `KEY_IN` | Live keyboard input register (`ASCII` key code) |
| `254` | W | `GPU_RENDER` | Triggers terminal rendering of the `8 × 8` ASCII framebuffer |
| `255` | W | `UART_PRINT` | Prints `16-bit` word in decimal and hex to stdout |

---

## Quick Start (Linux Simulation)

### Prerequisites
```bash
sudo apt update && sudo apt install iverilog gtkwave graphviz python3
```

### Assemble & Simulate `cpu_v4` (NPU Inference Test)
```bash
cd v4
python3 asm.py npu_test.asm npu_test.hex
iverilog -o npu_sim npu_tb.v
vvp npu_sim
```

### Generate Architecture Schematic
```bash
dot -Tpng -Gdpi=300 cpu_v4_arch.dot -o cpu_v4_arch.png
```
