// PC final version to be used in my CPU project.

/*
Functional Requirements

1. Clock Edge: All state updates must happen synchronously on the rising edge of clk.
2. Reset Priority (Highest): When reset is 1, pc_out must be set to 0 (8'd0).
3. Jump Priority (Second): When reset is 0 and jump_en is 1, pc_out must load the value from jump_addr.
4. Normal Increment (Default): When both reset and jump_en are 0, pc_out must increment by 1 (pc_out + 1).
*/

module program_counter #(parameter WIDTH = 8) (
    input wire clk,
    input wire reset,
    input wire jump_en,
    input wire [WIDTH-1:0] jump_addr,
    output reg [WIDTH-1:0] pc_out
);
	always @(posedge clk) begin
		if (reset)
			pc_out <= {WIDTH{1'b0}};
		else if (jump_en)
			pc_out <= jump_addr;
		else 
			pc_out <= pc_out + 1'b1;
	end

endmodule