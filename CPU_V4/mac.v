/*

Functional Requirements

1. Clock Edge (posedge clk): All updates to acc must happen synchronously on the rising edge of clk (you may also include or posedge reset if you prefer asynchronous reset, matching your other modules).
2. Reset Priority (Highest): When reset is 1, set acc <= {ACC_WIDTH{1'b0}}; (or 32'sd0).
3. Clear Priority (Second): When reset is 0 and clear_acc is 1, clear acc to 0 so the hardware is ready to start a fresh neuron dot product.
4. Accumulate (Third): When mac_en is 1, multiply a * b and add it to acc:
acc <= acc + (a * b);
*/


module mac_unit #(
    parameter DATA_WIDTH = 16,      						// 16-bit signed weights & activations
    parameter ACC_WIDTH  = 32       						// 32-bit signed accumulator (prevents overflow)
) (
    input wire clk,
    input wire reset,
    input wire clear_acc,                   					// 1 = reset accumulator to 0 for a new dot product
    input wire mac_en,                      					// 1 = compute acc + (a * b) on posedge clk
    input wire signed [DATA_WIDTH-1:0] a,   					// Signed input activation
    input wire signed [DATA_WIDTH-1:0] b,   					// Signed model weight
    output reg signed [ACC_WIDTH-1:0] acc   					// Running 32-bit signed sum
);
	always @(posedge clk or posedge reset) begin
		if (reset) begin
			acc <= {ACC_WIDTH{1'b0}};
		end else if (clear_acc) begin
			acc <= {ACC_WIDTH{1'b0}};
		end else if (mac_en) begin
			acc <= acc + (a * b);
		end
	end
endmodule