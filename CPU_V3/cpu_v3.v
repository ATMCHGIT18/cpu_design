`include "pc_final.v"
`include "alu.v"
`include "register.v"
`include "rom.v"
`include "ram.v"
`include "flag_register.v"
`include "call_stack.v"


module cpu_v3 #(
    parameter WIDTH=8,                                  			// width
    parameter NUMS_OPS=4,                               			// Number of operations
    parameter INSTR_WIDTH=16,                           			// Instruction width
    parameter REGISTER_WIDTH=16,                        			// Registry width
    parameter REGISTER_ADDR=3,                          			// Number of registry address bits
    parameter NUM_REGS=8,                               			// Number of registries
    parameter ADDR_WIDTH=3,                             			// Address width
    parameter ADDR_WIDTH_RAM=8                          			// Address width of RAM
    )(
	input wire clk,
	input wire reset,
	input wire [REGISTER_WIDTH-1:0] key_in,					// key_in for handling the keyboard interactions
	output wire [WIDTH-1:0] pc_debug,					// Exposes for testbench observation.
	output wire [WIDTH-1:0] alu_debug);				    	// Exposes lower 8 bits of ALU result.

    reg [INSTR_WIDTH-1:0] rom [0:255];				    		// Instruction Memory (256 X 16-bit ROM)
    wire [INSTR_WIDTH-1:0] instr;

    wire [WIDTH-1:0] pc_out, imm;
    wire [REGISTER_WIDTH-1:0] read_data1, read_data2, reg_write_data;
    wire [2*REGISTER_WIDTH-1:0] alu_result;
    wire [NUMS_OPS-1:0] alu_op;
    wire [ADDR_WIDTH-1:0] rd, rs1,rs2;
    wire alu_zero , alu_neg;
    wire reg_write_en, use_imm, jump_en, zero_flag, neg_flag;
    wire flag_write_en,mem_write_en;
    wire [1:0] write_back_sel;
    wire [REGISTER_WIDTH-1:0] mem_read_data;
    wire [WIDTH-1:0] stack_top_addr;
    wire call_en, ret_en;

    assign instr = rom[pc_out];

    assign reg_write_data = (write_back_sel == 2'b01) ? {{(REGISTER_WIDTH-WIDTH){1'b0}}, imm} :
                        (write_back_sel == 2'b10) ? mem_read_data :
                                                    alu_result;

    call_stack #(.WIDTH(WIDTH)) c_stack (
	.clk(clk),
	.reset(reset),
	.call_en(call_en),
	.ret_en(ret_en),
	.return_addr(pc_out + 1'b1),
	.top_addr(stack_top_addr)
	);

    program_counter #(.WIDTH(WIDTH)) prog_count (
	.clk(clk),
	.reset(reset),
	.jump_en(jump_en | call_en | ret_en),					// This is where it changed
	.jump_addr(ret_en ? stack_top_addr : imm),				// This is where it changed
	.pc_out(pc_out)
	);

    flag_register flag_reg (
        .clk(clk),
        .reset(reset),
        .flag_write_en(flag_write_en),
        .alu_zero_in(alu_zero),
        .alu_neg_in(alu_neg),
        .zero_flag(zero_flag),
        .neg_flag(neg_flag)
        );

    data_memory #(
        .WIDTH(REGISTER_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH_RAM)
        ) dt_ram (
        .clk(clk),
        .reset(reset),
        .mem_write_en(mem_write_en),
        .addr(read_data1[ADDR_WIDTH_RAM-1:0]),
        .write_data(read_data2),
        .key_in(key_in),
        .read_data(mem_read_data)
        );

    instruction_decoder #(
        .WIDTH(INSTR_WIDTH),
        .NUMS_OPS(NUMS_OPS),
        .REGISTER_WIDTH(WIDTH),
        .REGISTER_ADDR(REGISTER_ADDR)
        ) instr_dec (
    	.instr(instr),
    	.zero_flag(zero_flag),
    	.alu_op(alu_op),
    	.rd(rd),
    	.rs1(rs1),
    	.rs2(rs2),
    	.imm(imm),
    	.reg_write_en(reg_write_en),
        .write_back_sel(write_back_sel),
    	.flag_write_en(flag_write_en),
    	.jump_en(jump_en),
        .mem_write_en(mem_write_en),
        .call_en(call_en),
        .ret_en(ret_en)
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
    	.zero(alu_zero),
        .neg(alu_neg)
    	);

    assign pc_debug = pc_out;
    assign alu_debug = alu_result[REGISTER_WIDTH-1:0];

endmodule