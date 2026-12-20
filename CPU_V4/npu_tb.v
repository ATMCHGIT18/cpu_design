`timescale 1ns / 1ps
`include "cpu_v4.v"

module npu_tb;
    reg clk;
    reg reset;
    reg [15:0] key_in;
    wire [7:0] pc_debug;
    wire [15:0] alu_debug;
    wire frame_done;

    cpu_v4 dut (
        .clk(clk),
        .reset(reset),
        .key_in(key_in),
        .pc_debug(pc_debug),
        .alu_debug(alu_debug),
        .frame_done(frame_done)
    );

    always #5 clk = ~clk;

    integer k;
    initial begin
        for (k = 0; k < 256; k = k + 1) dut.rom[k] = 16'hF400;
        $readmemh("npu_test.hex", dut.rom);

        // Preload signed weights [24, 32, -8, 48] into Weight ROM[0..3]
        dut.npu.weight_rom[0] = 16'sd24;
        dut.npu.weight_rom[1] = 16'sd32;
        dut.npu.weight_rom[2] = -16'sd8;
        dut.npu.weight_rom[3] = 16'sd48;

        clk = 0;
        reset = 1;
        key_in = 16'd0;
        #12;
        reset = 0;

        #500;
        $display("Signed NPU Result = %0d (Expected: -32)", $signed(dut.reg_file.regs[5]));
        $finish;
    end
endmodule
