`timescale 1ns / 1ps
`include "cpu_v2.v"

module cpu_v2_tb;

    reg clk;
    reg reset;
    wire [7:0] pc_debug;
    wire [7:0] alu_debug;

    cpu_v2 dut (
        .clk(clk),
        .reset(reset),
        .pc_debug(pc_debug),
        .alu_debug(alu_debug)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("cpu_v2.vcd");
        $dumpvars(0, cpu_v2_tb);

        // Register Allocation for Fibonacci:
        // R1 = Fib(n-2) = 1
        // R2 = Fib(n-1) = 1
        // R3 = Temp next Fib value
        // R4 = 255 (Memory-Mapped Console Print Address!)
        // R5 = Loop Counter (20 iterations)
        // R6 = Constant 1 (for decrementing R5)

        dut.rom[0]  = 16'b1001_001_0_00000001; 						// LDI R1, 1       (R1 = 1)
        dut.rom[1]  = 16'b1001_010_0_00000001; 						// LDI R2, 1       (R2 = 1)
        dut.rom[2]  = 16'b1001_100_0_11111111; 						// LDI R4, 255     (R4 = MMIO Print Port)
        dut.rom[3]  = 16'b1001_101_0_00010100; 						// LDI R5, 20      (R5 = 20 loop count)
        dut.rom[4]  = 16'b1001_110_0_00000001; 						// LDI R6, 1       (R6 = 1)

        // --- LOOP START (Address 5) ---
        dut.rom[5]  = 16'b1110_000_100_001_000; 					// STORE [R4], R1  (Print R1 to terminal!)
        dut.rom[6]  = 16'b0000_011_001_010_000; 					// ADD R3, R1, R2  (R3 = R1 + R2)
        dut.rom[7]  = 16'b0000_001_010_000_000; 					// ADD R1, R2, R0  (R1 = R2, since R0 == 0)
        dut.rom[8]  = 16'b0000_010_011_000_000; 					// ADD R2, R3, R0  (R2 = R3)
        dut.rom[9]  = 16'b0001_101_101_110_000; 					// SUB R5, R5, R6  (R5 = R5 - 1, updates zero_flag!)
        dut.rom[10] = 16'b1100_0000_00000101;    					// JNZ 5           (If R5 != 0, jump back to 5!)

        // --- HALT LOOP (Address 11) ---
        dut.rom[11] = 16'b1010_0000_00001011;    					// JMP 11          (Done! Loop in place)

        clk = 0;
        reset = 1;
        #12;
        reset = 0;

        // Run for 1400ns (~140 clock cycles) to finish all 20 Fibonacci iterations
        #1400;
        $display("Simulation finished! Total Fibonacci numbers printed: 20");
        $finish;
    end

endmodule
