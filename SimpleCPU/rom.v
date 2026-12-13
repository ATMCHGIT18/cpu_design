// Here is the Instruction Memory and Instruction Decoder

/*
Functional Requirements

1. Bit Slicing (assign): Continuously slice instr into rd, rs1, rs2, imm, and alu_op (note: alu_op can directly take instr[15:12]).
2. Control Logic (always @(*)): Decode the 4-bit opcode (instr[15:12]) to set reg_write_en, use_imm, and jump_en:
	• ALU Operations (4'b0000 through 4'b1000): Write the ALU result to rd (reg_write_en = 1, use_imm = 0, jump_en = 0).
	• Load Immediate (4'b1001 — LDI rd, imm): Load the 8-bit constant imm directly into rd (reg_write_en = 1, use_imm = 1, jump_en = 0).
	• Unconditional Jump (4'b1010 — JMP imm): Jump the PC to imm without writing to any register (reg_write_en = 0, use_imm = 0, jump_en = 1).
	• Jump If Zero (4'b1011 — JZ imm): Jump the PC to imm only if alu_zero == 1'b1 (jump_en = alu_zero), with reg_write_en = 0 and use_imm = 0.
	• Default / Unknown Opcodes: Set all three control signals (reg_write_en, use_imm, jump_en) to 1'b0 so no latches are inferred.

*/

// For 16bit instruction and 8bit registery
module instruction_decoder #(
	parameter WIDTH =16,
	parameter NUMS_OPS = 4,
	parameter REGISTER_WIDTH=8,
	parameter REGISTER_ADDR = 3
	)(
    input wire [WIDTH-1:0] instr,
    input wire alu_zero,           								// Zero flag coming from the ALU
    output wire [NUMS_OPS-1:0] alu_op,      					// Operation code sent to the ALU
    output wire [REGISTER_ADDR-1:0] rd,          				// Destination register address
    output wire [REGISTER_ADDR-1:0] rs1,         				// Source register 1 address
    output wire [REGISTER_ADDR-1:0] rs2,         				// Source register 2 address
    output wire [REGISTER_WIDTH-1:0] imm,         				// 8-bit immediate / jump address
    output reg reg_write_en,      				 				// 1 = write result into Register File
    output reg use_imm,            								// 1 = write 'imm' into Register File instead of ALU result
    output reg jump_en											// 1 = tell Program Counter to jump to 'imm'
);
	// Bit Slicing
	assign alu_op = instr[WIDTH-1 -: NUMS_OPS]; 				// I put the alu_op dirctly from instr
	assign rd = instr[WIDTH-NUMS_OPS-1 -:REGISTER_ADDR];
	assign rs1 = instr[WIDTH-NUMS_OPS-REGISTER_ADDR-1 -: REGISTER_ADDR];
	assign rs2 = instr[WIDTH-NUMS_OPS-REGISTER_ADDR-REGISTER_ADDR-1 -: REGISTER_ADDR];
	assign imm = instr[REGISTER_WIDTH-1:0];

	// Control Logic (use the same opcode for from ALU)
	always@(*) begin
		if (alu_op >= 4'b0000 && alu_op <= 4'b1000 )begin 		// ALU OPerations (ADD,SUB,MUL,AND,OR,XOR,SHR,SHL,NOT)
			reg_write_en = 1'b1;
			use_imm = 1'b0;
			jump_en = 1'b0;
		end
		else if (alu_op == 4'b1001) begin  						// LDI- Load the 8-bit constant imm 
			reg_write_en = 1'b1;
			use_imm = 1'b1;
			jump_en = 1'b0;
		end
		else if (alu_op == 4'b1010) begin 						// JMP - unconditional jump
			reg_write_en = 1'b0;
			use_imm = 1'b0;
			jump_en = 1'b1;
		end
		else if (alu_op == 4'b1011) begin  						// JZ - Jump Zero
			reg_write_en = 1'b0;
			use_imm = 1'b0;
			jump_en = alu_zero;
		end
		else begin 												// Others do not fail and latch.
			reg_write_en = 1'b0;
			use_imm = 1'b0;
			jump_en = 1'b0;
		end
	end

endmodule