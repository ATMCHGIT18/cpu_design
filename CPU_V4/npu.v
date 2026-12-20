/*

Functional Requirements (3-State FSM)

Use a 2-bit state register (localparam S_IDLE = 2'd0, S_RUN = 2'd1, S_DONE = 2'd2;) and a counter reg [RAM_ADDR_W-1:0] idx;:
1. S_IDLE (Waiting for CPU):
	• busy <= 1'b0;
	• When start == 1'b1:
		• Reset idx <= 0;
		• Pulse clear_acc = 1'b1 (so mac_unit resets its accumulator to 0 on this clock edge!)
		• Set busy <= 1'b1; and transition to S_RUN.
2. S_RUN (Streaming 1 Multiply-Accumulate per Clock Cycle):
	• Continuously drive ram_read_addr = in_base_addr + idx; and read weight_val = weight_rom[w_base_addr + idx];.
	• While idx < vec_len:
		• Assert mac_en = 1'b1 so mac_unit computes acc <= acc + (ram_read_data * weight_val);.
		• Increment idx <= idx + 1'b1;.
	• When idx == vec_len:
		• De-assert mac_en = 1'b0, set busy <= 1'b0, and transition back to S_IDLE.
3. Fixed-Point Output Scaling (result_out):
	• Use arithmetic right-shift (>>>) so negative numbers keep their sign bit:

	wire signed [ACC_WIDTH-1:0] shifted_acc = acc >>> shift_amt;
	assign result_out = shifted_acc[DATA_WIDTH-1:0];

*/
`include "mac.v"

module npu_accelerator #(
    parameter DATA_WIDTH  = 16,
    parameter ACC_WIDTH   = 32,
    parameter RAM_ADDR_W  = 8,     						// 256-word RAM address space
    parameter W_ADDR_W    = 12      						// 4096-word Weight ROM address space (2^12 = 4096)
) (
    input wire clk,
    input wire reset,
    input wire start,       					                // 1-cycle pulse to begin dot product
    input wire [RAM_ADDR_W-1:0] in_base_addr,   				// Starting RAM address of input vector
    input wire [W_ADDR_W-1:0]   w_base_addr,    				// Starting Weight ROM address
    input wire [RAM_ADDR_W-1:0] vec_len,        				// Number of elements (N) in dot product
    input wire [3:0]            shift_amt,      				// Fixed-point right-shift (e.g., 8 for Q8.8)
    output wire [RAM_ADDR_W-1:0] ram_read_addr, 				// Address NPU wants to read from RAM
    input wire signed [DATA_WIDTH-1:0] ram_read_data, 				// Data coming back from RAM
    output reg busy,                           			 		// 1 while NPU is computing, 0 when done
    output wire signed [DATA_WIDTH-1:0] result_out 				// Scaled 16-bit result (acc >>> shift_amt)
);

    localparam S_IDLE = 2'd0;							// State parameters
    localparam S_RUN  = 2'd1;							// State parameters

    reg [1:0] state;
    reg [RAM_ADDR_W-1:0] idx;

    reg signed [DATA_WIDTH-1:0] weight_rom [0:(2**W_ADDR_W)-1];			// Weight ROM (4096 x 16-bit signed weights)

    assign ram_read_addr = in_base_addr + idx;					// Combinational Address & Control Signals for mac_unit
    wire signed [DATA_WIDTH-1:0] current_weight = weight_rom[w_base_addr + idx];// assign the current weight based on the last weight inside the weight memory

    wire clear_acc = (state == S_IDLE) && start;
    wire mac_en    = (state == S_RUN)  && (idx < vec_len);

    wire signed [ACC_WIDTH-1:0] acc;						// Instantiate the mac_unit!
    mac_unit #(.DATA_WIDTH(DATA_WIDTH), .ACC_WIDTH(ACC_WIDTH)) mac_inst (
        .clk(clk),
        .reset(reset),
        .clear_acc(clear_acc),
        .mac_en(mac_en),
        .a(ram_read_data),
        .b(current_weight),
        .acc(acc)
    );

    always @(posedge clk or posedge reset) begin				// FSM Sequential Logic
        if (reset) begin
            state <= S_IDLE;
            busy  <= 1'b0;
            idx   <= {RAM_ADDR_W{1'b0}};
        end else begin
            case (state)
                S_IDLE: begin
                    if (start) begin
                    	idx <= {RAM_ADDR_W{1'b0}};
                    	busy <= 1'b1;
                    	state <= S_RUN;
                    end
                end

                S_RUN: begin
                    if (idx < vec_len) begin
                    	idx <= idx + 1'b1;
                    end else begin
                    	busy <= 1'b0;
                    	state <= S_IDLE;
                    end
                end

                default: state <= S_IDLE;
            endcase
        end
    end

    wire signed [ACC_WIDTH-1:0] shifted_acc = acc >>> shift_amt;		// Fixed-Point Output Scaling
    assign result_out = shifted_acc[DATA_WIDTH-1:0];

endmodule
