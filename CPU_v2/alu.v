// This is the primary implementation of the ALU for the CPU
// Requirements should be this
/*
1. Combinational Behavior: result must update immediately whenever a, b, or opcode changes (no clk signal).
2. Opcode Table: Implement the following 4 operations based on opcode:
	• 4'b0000: Addition (a + b)
	• 4'b0001: Subtraction (a - b)
	• 4'b0010: Bitwise AND (a & b)
	• 4'b0011: Bitwise OR (a | b)
	* 4'b0100: Multipilcation (a * b)
	* 4'b0101: Bitwise XOR (a ^ b)
	* 4'b0110: Bitwise Negation (~a)
	* 4'b0111: Logical Shift Right (a >> b)
	* 4'b1000: Logical Shift Left (a << b)
3. Zero Flag (zero): Notice zero is declared as an output wire. It must be 1'b1 whenever result is equal to 0, and 1'b0 otherwise.
*/

module simple_alu #(parameter WIDTH = 8) (
    input wire [WIDTH-1:0] a,
    input wire [WIDTH-1:0] b,
    input wire [3:0] opcode,
    output reg [2*WIDTH-1:0] result,
    output wire zero,
    output wire neg
);
	always@(*) begin
		if(opcode == 4'b0000) 			// ADD
			result = a + b;
		else if (opcode == 4'b0001) 	// SUB
			result = a - b;
		else if (opcode == 4'b0010)		// AND
			result = a & b;
		else if (opcode == 4'b0011)		// OR
			result = a | b;
		else if (opcode == 4'b0100)		// MUL
			result = a * b;
		else if (opcode == 4'b0101)		// XOR
			result = a ^ b;
		else if (opcode == 4'b0110)		// NOT
			result = ~a;
		else if (opcode == 4'b0111)		// SHR
			result = a >> b;
		else if (opcode == 4'b1000)		// SHL
			result = a << b;
		else begin
			result = {2*WIDTH{1'b0}};
			$display("Please place a correct opcode");
		end
	end
	assign zero = (result[WIDTH-1:0] == {2*WIDTH{1'b0}});
	assign neg  = result[2*WIDTH-1];
endmodule