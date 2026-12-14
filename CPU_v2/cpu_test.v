`timescale 1ns / 1ps
`include "single_cycle_CPU.v"

module cpu_tb;
    // 1. Testbench signals
    reg clk;
    reg reset;
    wire [7:0] pc_debug;
    wire [7:0] alu_debug;
    integer idx;
    // 2. Instantiate your CPU (Device Under Test)
    simple_cpu dut (
        .clk(clk),
        .reset(reset),
        .pc_debug(pc_debug),
        .alu_debug(alu_debug)
    );

    always #1 clk = ~clk;

    // 4. Load program into ROM and run simulation
    initial begin
        // Setup waveform dumping for GTKWave
        $dumpfile("cpu.vcd");
        $dumpvars(0, cpu_tb);
        for (idx = 0; idx < 8; idx = idx + 1) begin
            $dumpvars(0, dut.reg_file.regs[idx]);
        end

        // Print signal changes automatically in the terminal
        $monitor("Time=%0t ns | Reset=%b | PC=%0d | Instr=%b | ALU_Out=%0d",
                 $time, reset, pc_debug, dut.instr, alu_debug);

        // Load a 5-instruction test program into ROM:
        dut.rom[0] = 16'b1001_001_0_00001010;   // LDI R1, 10      (R1 = 10)
        dut.rom[1] = 16'b1001_010_0_00011001;   // LDI R2, 25      (R2 = 25)
        dut.rom[2] = 16'b0000_011_001_010_000;  // ADD R3, R1, R2  (R3 = 10 + 25 = 35)
        dut.rom[3] = 16'b1001_110_0_01001011;   // LDI R6, 75      (R6 = 75)
        dut.rom[4] = 16'b0001_101_011_001_000;  // SUB R5, R3, R1  (R4 = 35 - 10 = 25)
        dut.rom[5] = 16'b1010_0000_00000010;    // JMP 2           (Jump back to address 2)

        // Initialize signals and pulse reset
        clk = 0;
        reset = 1;
        #12;            // Hold reset across the first rising clock edge (at 5ns)
        reset = 0;      // Release reset; CPU starts executing from PC = 0

        // Let the CPU execute for 70ns (7 clock cycles)
        #70;
        $finish;
    end

endmodule
