/*

Functional Requirements

1. RAM Storage Array: Declare a WIDTH-bit memory array with 2**ADDR_WIDTH locations (reg [WIDTH-1:0] ram [0:(2**ADDR_WIDTH)-1];).
2. Asynchronous Read: Continuously output ram[addr] onto read_data using assign.
3. Synchronous Reset & Write (always @(posedge clk)):
	• When reset is 1, clear all 2**ADDR_WIDTH entries in ram to 0 using a for loop.
	• Else if mem_write_en is 1:
		• Memory-Mapped Print Port: If addr == {ADDR_WIDTH{1'b1}} (address 255), print the value to the console using $display("CPU OUTPUT: %0d (0x%0h)", write_data, write_data); (you can also store it in ram[addr]).
		• Normal RAM Write: Write write_data into ram[addr].
*/

module data_memory #(
    parameter WIDTH = 8,
    parameter ADDR_WIDTH = 8    						// 2^8 = 256 bytes of RAM (addresses 0 to 255)
) (
    input wire clk,
    input wire reset,
    input wire mem_write_en,            					// 1 = STORE to RAM on rising clock edge
    input wire [ADDR_WIDTH-1:0] addr,   					// Memory address (from rs1)
    input wire [WIDTH-1:0] write_data,  					// Data to write (from rs2)
    input wire [WIDTH-1:0] key_in,						// Handles the kyboard input that updates ram[253]
    output wire [WIDTH-1:0] read_data,   					// Data read from RAM at 'addr'
    input wire [ADDR_WIDTH-1:0] npu_addr,					// NPU address registries
    output wire [WIDTH-1:0] npu_read_data,					// NPU data read
    output reg frame_done
);
	integer i,j;
	reg [WIDTH-1:0] ram [0:(2**ADDR_WIDTH)-1];				// 2^ADDR_WIDTH  WIDTH-bit RAM slot
	assign read_data = (addr == 8'd253) ? key_in : ram[addr];		// Continuously updates ram[253] and read ram[addr]
	assign npu_read_data = ram[npu_addr];					// Read the data of NPU from RAM slots

	always @(posedge clk or posedge reset) begin
		if (reset) begin
			frame_done <= 1'b0;
			for (i = 0; i < 2**ADDR_WIDTH;i = i+1) begin
				ram[i] <= {WIDTH{1'b0}};
			end
		end else if (mem_write_en) begin
			frame_done <= 1'b0;
			if (addr == {ADDR_WIDTH{1'b1}}) begin
				ram[addr] <= write_data;
			end else if (mem_write_en && (addr == 8'd254)) begin	// Frame Renderer for rendering part of games
				frame_done <= 1'b1;
				for (i = 0; i < 8; i = i + 1) begin
					for (j = 0; j < 8 ; j = j + 1) begin
						$write("%c",
						       ram[128 + i*8 + j][7:0]);
					end
					$write("\n");
				end
			end else begin
				ram[addr] <= write_data;
			end
		end
	end
endmodule