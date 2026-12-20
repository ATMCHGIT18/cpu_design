// The Register File for my CPU
/*
Functional Requirements

1. Internal Memory Array: Declare an array of NUM_REGS registers, each WIDTH bits wide (syntax hint: reg [WIDTH-1:0] regs [0:NUM_REGS-1];).
2. Asynchronous Reads: read_data1 and read_data2 must continuously output the contents of regs[read_addr1] and regs[read_addr2] immediately whenever the read addresses change (no clock required).
3. Synchronous Reset & Write: On the rising edge of clk:
    • If reset is 1, clear all registers in regs to 0 (you can use an integer i; and a for loop inside always @(posedge clk)).
    • Else if write_en is 1, write write_data into regs[write_addr].
*/

module register_file #(
    parameter WIDTH = 8,
    parameter NUM_REGS = 8,
    parameter ADDR_WIDTH = 3   // 2^3 = 8 registers
) (
    input wire clk,
    input wire reset,
    input wire write_en,
    input wire [ADDR_WIDTH-1:0] write_addr,
    input wire [WIDTH-1:0] write_data,
    input wire [ADDR_WIDTH-1:0] read_addr1,
    input wire [ADDR_WIDTH-1:0] read_addr2,
    output wire [WIDTH-1:0] read_data1,
    output wire [WIDTH-1:0] read_data2
);
    reg [WIDTH-1:0] regs [0:NUM_REGS-1]; // These are the registries

    integer i;

    assign read_data1 = regs[read_addr1];
    assign read_data2 = regs[read_addr2];

    always @(posedge clk) begin
        if (reset) begin
            for (i =0 ; i < NUM_REGS; i = i + 1) begin
                regs[i] <= {WIDTH{1'b0}};
            end
        end
        else if (write_en)
            regs[write_addr] <= write_data;
    end
endmodule