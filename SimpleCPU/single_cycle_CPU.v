`timescale 1ns / 1ps
`include "pc_final.v"
`include "alu.v"
`include "register.v"
`include "rom.v"


module simple_cpu #(parameter WIDHT=8)(
	input wire clk,
	input wire reset,
	output wire [7:0] pc_debug,					// Exposes for testbench observation.
	output wire [7:0] alu_debug);				// Exposes lower 8 bits of ALU result.

	reg [15:0] rom [0:255];						// Instruction Memory (256 X 16-bit ROM)
	wire [15:0] instr;

	// 2. Declare your internal wires here to connect the 4 modules:
    // (e.g., pc_out, alu_op, rd, rs1, rs2, imm, reg_write_en, use_imm, jump_en,
    //  read_data1, read_data2, alu_result, alu_zero, reg_write_data)

    wire [7:0] pc_out, imm, read_data1, read_data2, reg_write_data;
    wire [15:0] alu_result;
    wire [3:0] alu_op;
    wire [2:0] rd, rs1,rs2;
    wire reg_write_en, use_imm, jump_en, alu_zero;

    // 3. Fetch instruction from ROM
    assign instr = rom[pc_out];

    // 4. Write-back MUX: select 'imm' if use_imm is 1, else 'alu_result[7:0]'
    assign reg_write_data = use_imm ? imm : alu_result[7:0];

    // 5. Instantiate your 4 modules below:
    // - program_counter
    // - instruction_decoder
    // - register_file
    // - simple_alu
 
    program_counter prog_count (
    	.clk(clk),
    	.reset(reset),
    	.jump_en(jump_en),
    	.jump_addr(imm),
    	.pc_out(pc_out)
    	);
    
    instruction_decoder instr_dec(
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

    register_file reg_file(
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

    simple_alu alu(
    	.a(read_data1),
    	.b(read_data2),
    	.opcode(alu_op),
    	.result(alu_result),
    	.zero(alu_zero)
    	);

    // 6. Debug outputs
    assign pc_debug = pc_out;
    assign alu_debug = alu_result[7:0];

endmodule