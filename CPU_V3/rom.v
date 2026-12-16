// Here is the Instruction Memory and Instruction Decoder

/*
Now our CPU has 3 different options for the data
2'b00 : Register
2'b01 : Immediate
2'b10 : RAM

I implemented the flag_register friendly
*/

// For 16bit instruction and 8bit registery
module instruction_decoder #(
	parameter WIDTH =16,
	parameter NUMS_OPS = 4,
	parameter REGISTER_WIDTH=8,
	parameter REGISTER_ADDR = 3
	)(
    input wire [WIDTH-1:0] instr,
    input wire zero_flag,           						// Zero flag coming from the ALU
    output wire [NUMS_OPS-1:0] alu_op,      					// Operation code sent to the ALU
    output wire [REGISTER_ADDR-1:0] rd,          				// Destination register address
    output wire [REGISTER_ADDR-1:0] rs1,         				// Source register 1 address
    output wire [REGISTER_ADDR-1:0] rs2,         				// Source register 2 address
    output wire [REGISTER_WIDTH-1:0] imm,         				// 8-bit immediate / jump address
    output reg reg_write_en,      				 		// 1 = write result into Register File
    output reg [1:0] write_back_sel,            				// 1 = write 'imm' into Register File instead of ALU result
    output reg jump_en,								// 1 = tell Program Counter to jump to 'imm'
    output reg flag_write_en,
    output reg mem_write_en,
    output reg call_en,								// Output the call stack is enabled or not (CALL)
    output reg ret_en								// Output the return is enabled or not (RET)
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
			write_back_sel = 2'b00;
			flag_write_en = 1'b1;
			mem_write_en = 1'b0;
			jump_en = 1'b0;
			call_en = 1'b0;
			ret_en = 1'b0;
		end else if (alu_op == 4'b1001) begin  				// LDI- Load the 8-bit constant imm
			reg_write_en = 1'b1;
			write_back_sel = 2'b01;					// IMMediate loading
			flag_write_en = 1'b0;
			mem_write_en = 1'b0;
			jump_en = 1'b0;
			call_en = 1'b0;
			ret_en = 1'b0;
		end else if (alu_op == 4'b1010) begin 				// JMP - imm unconditional jump
			reg_write_en = 1'b0;
			write_back_sel = 2'b00;
			flag_write_en = 1'b0;
			mem_write_en = 1'b0;
			jump_en = 1'b1;
			call_en = 1'b0;
			ret_en = 1'b0;
		end else if (alu_op == 4'b1011) begin  				// JZ - imm Jump Zero
			reg_write_en = 1'b0;
			write_back_sel = 2'b00;
			flag_write_en = 1'b0;
			mem_write_en = 1'b0;
			jump_en = zero_flag;
			call_en = 1'b0;
			ret_en = 1'b0;
		end else if (alu_op == 4'b1100) begin   			// JNZ - imm  Jump if not zero
			reg_write_en = 1'b0;
			write_back_sel = 2'b00;
			flag_write_en = 1'b0;
			mem_write_en = 1'b0;
			jump_en = ~zero_flag;
			call_en = 1'b0;
			ret_en = 1'b0;
		end else if (alu_op == 4'b1101)begin  				// LOAD - rd , [rs1]
			reg_write_en = 1'b1;
			write_back_sel = 2'b10;
			flag_write_en = 1'b0;
			mem_write_en = 1'b0;
			jump_en = 1'b0;
			call_en = 1'b0;
			ret_en = 1'b0;
		end else if (alu_op == 4'b1110) begin 				// STORE - [rs1] , rs2
			reg_write_en = 1'b0;
			write_back_sel = 2'b00;
			flag_write_en = 1'b0;
			mem_write_en = 1'b1;
			jump_en = 1'b0;
			call_en = 1'b0;
			ret_en = 1'b0;
		end else if ( alu_op == 4'b1111) begin
			reg_write_en = 1'b0;
		    	write_back_sel = 2'b00;
		    	flag_write_en = 1'b0;
		    	mem_write_en = 1'b0;
		    	jump_en = 1'b0;
		    	call_en = ~instr[11]; 					// 0 = CALL imm
		    	ret_en = instr[11];  					// 1 = RET
		end else begin 							// Others do not fail and latch.
			reg_write_en = 1'b0;
			write_back_sel = 2'b00;
			flag_write_en = 1'b0;
			mem_write_en = 1'b0;
			jump_en = 1'b0;
			call_en = 1'b0;
			ret_en = 1'b0;
		end
	end

endmodule