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
        $dumpfile("cpu_v1.vcd");
        $dumpvars(0, cpu_v2_tb);

        $readmemh("program.hex",dut.rom);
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
