/*
Functional Requirements

1. Clock Edge: Update synchronously on posedge clk.
2. Reset: When reset is 1, clear both zero_flag and neg_flag to 1'b0.
3. Conditional Update: When reset is 0 and flag_write_en is 1, save alu_zero_in into zero_flag and alu_neg_in into neg_flag.
4. Hold Value: When flag_write_en is 0, keep the existing flag values unchanged.

*/

module flag_register (
    input wire clk,
    input wire reset,
    input wire flag_write_en,   		// 1 = update flags on this clock edge (only during ALU ops!)
    input wire alu_zero_in,     		// Current zero wire from ALU
    input wire alu_neg_in,      		// Current negative wire from ALU (alu_result[7])
    output reg zero_flag,       		// Stored Zero flag
    output reg neg_flag         		// Stored Negative flag
);
	always @(posedge clk or posedge reset) begin
		if (reset) begin
			zero_flag <= 1'b0;
			neg_flag <= 1'b0;
		end else if (flag_write_en) begin
			zero_flag <= alu_zero_in;
			neg_flag <= alu_neg_in;
		end
	end
endmodule