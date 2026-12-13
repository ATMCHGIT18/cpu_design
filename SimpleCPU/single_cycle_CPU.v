`timescale 1ns / 1ps
`include "pc_final.v"
`include "alu.v"
`include "register.v"
`include "rom.v"


module simple_cpu #(
    parameter WIDTH=8,                                  // width
    parameter NUMS_OPS=4,                               // Number of operations
    parameter INSTR_WIDTH=16,                           // Instruction width
    parameter REGISTER_WIDTH=8,                         // Registry width
    parameter REGISTER_ADDR=3,                          // Number of registry address bits
    parameter NUM_REGS=8,                               // Number of registries 
    parameter ADDR_WIDTH=3                              // Address width
    )(
	input wire clk,
	input wire reset,
	output wire [WIDTH-1:0] pc_debug,					// Exposes for testbench observation.
	output wire [WIDTH-1:0] alu_debug);				    // Exposes lower 8 bits of ALU result.

	reg [INSTR_WIDTH-1:0] rom [0:255];				    // Instruction Memory (256 X 16-bit ROM)
	wire [INSTR_WIDTH-1:0] instr;

    wire [WIDTH-1:0] pc_out, imm, read_data1, read_data2, reg_write_data;
    wire [2*WIDTH-1:0] alu_result;
    wire [NUMS_OPS-1:0] alu_op;
    wire [ADDR_WIDTH-1:0] rd, rs1,rs2;
    wire reg_write_en, use_imm, jump_en, alu_zero;

    assign instr = rom[pc_out];

    assign reg_write_data = use_imm ? imm : alu_result[REGISTER_WIDTH-1:0];

 
    program_counter #(.WIDTH(WIDTH)) prog_count (
    	.clk(clk),
    	.reset(reset),
    	.jump_en(jump_en),
    	.jump_addr(imm),
    	.pc_out(pc_out)
    	);
    
    instruction_decoder #(
        .WIDTH(INSTR_WIDTH),
        .NUMS_OPS(NUMS_OPS),
        .REGISTER_WIDTH(REGISTER_WIDTH),
        .REGISTER_ADDR(REGISTER_ADDR)
        ) instr_dec (
    	.instr(instr),
    	.alu_zero(alu_zero),
    	.alu_op(alu_op),
    	.rd(rd),
    	.rs1(rs1),
    	.rs2(rs2),
    	.imm(imm),
    	.reg_write_en(reg_write_en),
    	.use_imm(use_imm),
    	.jump_en(jump_en)
    	);

    register_file #(
        .WIDTH(REGISTER_WIDTH),
        .NUM_REGS(NUM_REGS),
        .ADDR_WIDTH(ADDR_WIDTH)
        ) reg_file (
    	.clk(clk),
    	.reset(reset),
    	.write_en(reg_write_en),
    	.write_addr(rd),
    	.write_data(reg_write_data),
    	.read_addr1(rs1),
    	.read_addr2(rs2),
    	.read_data1(read_data1),
    	.read_data2(read_data2)
    	);

    simple_alu #(
        .WIDTH(REGISTER_WIDTH)
        ) alu (
    	.a(read_data1),
    	.b(read_data2),
    	.opcode(alu_op),
    	.result(alu_result),
    	.zero(alu_zero)
    	);

    assign pc_debug = pc_out;
    assign alu_debug = alu_result[REGISTER_WIDTH-1:0];

endmodule