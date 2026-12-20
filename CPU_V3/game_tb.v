`timescale 1ns / 1ps
`include "cpu_v3.v"

module game_tb;
    reg clk;
    reg reset;
    reg [15:0] key_in;
    wire [7:0] pc_debug;
    wire [7:0] alu_debug;

    cpu_v3 dut (
        .clk(clk),
        .reset(reset),
        .key_in(key_in),
        .pc_debug(pc_debug),
        .alu_debug(alu_debug)
    );

    always #5 clk = ~clk;

    integer k;

    initial begin
    	for (k = 0; k < 256; k = k + 1) dut.rom[k] = 16'hF400;
        $readmemh("game.hex", dut.rom);
        clk = 0;
        reset = 1;
        key_in = 16'd0;
        #12;
        reset = 0;

        // Simulate player pressing 'D' (move right) for a few frames, then 'A' (left)
        #3000;
        key_in = 16'd68; // 'D'
        #4000;
        key_in = 16'd0;  // Release key
        #8000;
        key_in = 16'd65; // 'A'
        #4000;
        key_in = 16'd0;
        #15000;
        $finish;
    end
endmodule
