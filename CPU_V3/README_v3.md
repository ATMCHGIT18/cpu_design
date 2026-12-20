# CPU v3 — Hardware Call Stack & Memory-Mapped ASCII Game Engine (`cpu_v3`)

`v3` adds subroutine support via a **LIFO Hardware Call Stack** and expands Memory-Mapped I/O with an **8×8 ASCII display framebuffer** and **keyboard input register**, enabling interactive bare-metal game execution (*Space Dodger*).

---

## What Changed From `v2` -> `v3`

* **Hardware Call Stack (`call_stack.v`):** Added a `16-level × 8-bit` LIFO stack with a 4-bit Stack Pointer (`sp`) and underflow protection. Encoded `CALL imm` and `RET` inside opcode `4'b1111` using bit `11` as a sub-opcode selector.
* **Memory-Mapped Display & Keyboard (`ram.v`):**
  * **`RAM[128..191]`:** 64-byte character framebuffer representing an `8 × 8` ASCII grid.
  * **`RAM[253]` (`key_in`):** Multiplexed read port exposing live keyboard input (`'A'` / `'D'`) to assembly code.
  * **`RAM[254]` (`GPU_RENDER`):** Writing to address `254` triggers hardware row/column traversal to render the `8 × 8` frame in the terminal.

---

## Running the *Space Dodger* Game (`game.asm`)

```bash
python3 asm.py game.asm game.hex
iverilog -o game_sim game_tb.v
vvp game_sim
```
**Gameplay Architecture:** `game.asm` manages player coordinates (`^`), falling obstacle coordinates (`*`), collision detection, score tracking, and subroutine calls (`CALL DRAW_FRAME`) entirely in custom assembly.
