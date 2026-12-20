/*

Functional Requirements

1. Internal Storage & Pointer:
	• Declare a stack array: reg [WIDTH-1:0] stack_mem [0:DEPTH-1];
	• Declare a Stack Pointer register: reg [PTR_WIDTH-1:0] sp; (starts at 0 on reset, pointing to the next free slot).
2. Asynchronous Read (top_addr):
	• Because sp points to the next empty slot, the most recently pushed address sits at sp - 1.
	• Use assign to continuously output stack_mem[sp - 1'b1] (or 0 when sp == 0).
3. Synchronous Push & Pop (always @(posedge clk)):
	• Reset (reset == 1): Set sp <= 0 and clear stack_mem entries to 0.
	• Push (call_en == 1): Store return_addr into stack_mem[sp], and increment sp <= sp + 1'b1.
	• Pop (ret_en == 1): Decrement sp <= sp - 1'b1 (only when sp > 0 to prevent underflow).
*/

module call_stack #(
    parameter WIDTH = 8,        						// PC width (8-bit addresses)
    parameter DEPTH = 16,       						// Max nested function calls
    parameter PTR_WIDTH = 4     						// 2^4 = 16 stack slots
) (
    input wire clk,
    input wire reset,
    input wire call_en,                 					// 1 = push return_addr onto stack
    input wire ret_en,                  					// 1 = pop return_addr from stack
    input wire [WIDTH-1:0] return_addr, 					// Address to save (pc_out + 1)
    output wire [WIDTH-1:0] top_addr    					// Address on top of stack (for RET)
);
	integer i;
	reg [WIDTH-1:0] stack_mem [0:DEPTH-1];					// Declare the stack_mem
	reg [PTR_WIDTH-1:0] sp;							// Stack Pointer definition

	assign top_addr = (sp > 0 ) ? stack_mem[sp - 1'b1] : {WIDTH{1'b0}};	// Asynchronous Read

	always @(posedge clk or posedge reset) begin
		if (reset) begin
			sp <= 0;						// Stack Pointer get 0 after reset
			for (i =0; i< DEPTH;i=i+1) begin
				stack_mem[i] <= {WIDTH{1'b0}};			// All stack memories got 0
			end
		end else if (call_en) begin
			stack_mem[sp] <= return_addr;				// Push the address into the stack
			sp <= sp + 1'b1;
		end else if (ret_en) begin
			sp <= (sp > 0) ? sp -1'b1 : {PTR_WIDTH{1'b0}};		// Prevent underflow
		end

	end
endmodule