# CPU v1 — Foundational 8-Bit Single-Cycle Datapath (`simple_cpu`)

`v1` establishes the core fetch-decode-execute datapath of a parameterized single-cycle processor in Verilog. It validates synchronous state transitions, combinational ALU operations, and instruction bit-slicing without external memory complexity.

---

## Included Hardware Modules

* **`pc_final.v` (`program_counter`):** Parameterized synchronous register supporting reset priority, unconditional branching (`jump_en`), and natural binary wrap-around increment (`pc_out + 1`).
* **`alu.v` (`simple_alu`):** Purely combinational arithmetic and logic unit supporting 9 single-cycle operations (`ADD`, `SUB`, `AND`, `OR`, `MUL`, `XOR`, `NOT`, `SHR`, `SHL`) with a wide NOR `zero` flag output.
* **`register.v` (`register_file`):** `8 × 8-bit` dual-read, single-write register bank with asynchronous read ports (`read_data1`, `read_data2`) and synchronous parallel reset.
* **`rom.v` (`instruction_decoder`):** Decodes 16-bit instructions (`[15:12]` opcode, `[11:9]` `rd`, `[8:6]` `rs1`, `[5:3]` `rs2`, `[7:0]` `imm`) into control signals (`reg_write_en`, `use_imm`, `jump_en`).
* **`simple_cpu.v`:** Top-level structural integration wiring Instruction ROM, Decoder, Register File, ALU, and a 2-way Write-Back MUX.

---

## Key Design Decisions & Limitations

* **Latch Prevention:** All combinational `always @(*)` blocks assign default values across every branch to guarantee synthesis into pure logic gates rather than inferred latches.
* **Architectural Limitation (Solved in `v2`):** Conditional jumps (`JZ`) read the combinational `alu_zero` signal directly from the current instruction cycle rather than a latched flag register, motivating the dedicated `flag_register` introduced in `v2`.

---

## Running `v1` Simulation

```bash
iverilog -o cpu_v1_sim cpu_tb.v
vvp cpu_v1_sim
gtkwave cpu.vcd &
```
