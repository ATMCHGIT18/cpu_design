`timescale 1ns / 1ps
`include "pc_final.v"
`include "alu.v"
`include "register.v"
`include "rom.v"
`include "ram.v"
`include "flag_register.v"
`include "call_stack.v"
`include "npu.v"

module cpu_v4 #(
    parameter WIDTH          = 8,   						// PC & RAM address width (8-bit = 256 words)
    parameter NUMS_OPS       = 4,   						// Opcode width
    parameter INSTR_WIDTH    = 16,  						// Instruction width
    parameter REGISTER_WIDTH = 16,  						// 16-bit data path & registers
    parameter REGISTER_ADDR  = 3,   						// 3-bit register address (R0-R7)
    parameter NUM_REGS       = 8,   						// 8 general-purpose registers
    parameter ADDR_WIDTH     = 3,
    parameter ADDR_WIDTH_RAM = 8,
    parameter W_ADDR_W       = 12   						// 4096-word NPU Weight ROM
) (
    input  wire                      clk,
    input  wire                      reset,
    input  wire [REGISTER_WIDTH-1:0] key_in,
    output wire [WIDTH-1:0]          pc_debug,
    output wire [REGISTER_WIDTH-1:0] alu_debug,
    output wire                      frame_done
);

    // ---------------------------------------------------------
    // 1. Instruction ROM & Core Datapath Wires
    // ---------------------------------------------------------
    reg  [INSTR_WIDTH-1:0]    rom [0:(2**WIDTH)-1];
    wire [INSTR_WIDTH-1:0]    instr;

    wire [WIDTH-1:0]          pc_out, imm, stack_top_addr;
    wire [REGISTER_WIDTH-1:0] read_data1, read_data2, reg_write_data;
    wire [2*REGISTER_WIDTH-1:0] alu_result;
    wire [NUMS_OPS-1:0]       alu_op;
    wire [ADDR_WIDTH-1:0]     rd, rs1, rs2;
    wire                      alu_zero, alu_neg;
    wire                      reg_write_en, jump_en, zero_flag, neg_flag;
    wire                      flag_write_en, mem_write_en, call_en, ret_en;
    wire [1:0]                write_back_sel;
    wire [REGISTER_WIDTH-1:0] mem_read_data;

    // ---------------------------------------------------------
    // 2. NPU Memory-Mapped Control Registers (Addresses 248..252)
    // ---------------------------------------------------------
    reg  [ADDR_WIDTH_RAM-1:0] npu_in_addr_reg;
    reg  [W_ADDR_W-1:0]       npu_w_addr_reg;
    reg  [ADDR_WIDTH_RAM-1:0] npu_len_reg;
    reg  [3:0]                npu_shift_reg;
    reg                       npu_start_pulse;

    wire [ADDR_WIDTH_RAM-1:0] npu_ram_addr;
    wire [REGISTER_WIDTH-1:0] npu_ram_data;
    wire                      npu_busy;
    wire signed [REGISTER_WIDTH-1:0] npu_result_out;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            npu_in_addr_reg <= 8'd0;
            npu_w_addr_reg  <= 12'd0;
            npu_len_reg     <= 8'd0;
            npu_shift_reg   <= 4'd0;
            npu_start_pulse <= 1'b0;
        end else begin
            npu_start_pulse <= 1'b0; // Default: 1-cycle pulse returns to 0
            if (mem_write_en) begin
                case (read_data1[ADDR_WIDTH_RAM-1:0])
                    8'd248: npu_in_addr_reg <= read_data2[ADDR_WIDTH_RAM-1:0];
                    8'd249: npu_w_addr_reg  <= read_data2[W_ADDR_W-1:0];
                    8'd250: npu_len_reg     <= read_data2[ADDR_WIDTH_RAM-1:0];
                    8'd251: npu_shift_reg   <= read_data2[3:0];
                    8'd252: npu_start_pulse <= 1'b1; // Launch NPU!
                endcase
            end
        end
    end

    // Intercept LOAD from NPU status/result registers (251 & 252)
    wire [REGISTER_WIDTH-1:0] final_mem_data =
        (read_data1[ADDR_WIDTH_RAM-1:0] == 8'd251) ? {15'd0, npu_busy} :
        (read_data1[ADDR_WIDTH_RAM-1:0] == 8'd252) ? npu_result_out :
                                                     mem_read_data;

    // Prevent NPU MMIO writes (248..252) from overwriting normal RAM cells
    wire is_npu_mmio = (read_data1[ADDR_WIDTH_RAM-1:0] >= 8'd248) &&
                       (read_data1[ADDR_WIDTH_RAM-1:0] <= 8'd252);

    // ---------------------------------------------------------
    // 3. Instruction Fetch & 3-Way Write-Back MUX
    // ---------------------------------------------------------
    assign instr = rom[pc_out];

    assign reg_write_data =
        (write_back_sel == 2'b01) ? {{(REGISTER_WIDTH-WIDTH){1'b0}}, imm} :
        (write_back_sel == 2'b10) ? final_mem_data :
                                    alu_result[REGISTER_WIDTH-1:0];

    // ---------------------------------------------------------
    // 4. Instantiate All Hardware Modules
    // ---------------------------------------------------------
    call_stack #(.WIDTH(WIDTH)) c_stack (
        .clk(clk),
        .reset(reset),
        .call_en(call_en),
        .ret_en(ret_en),
        .return_addr(pc_out + 1'b1),
        .top_addr(stack_top_addr)
    );

    program_counter #(.WIDTH(WIDTH)) prog_count (
        .clk(clk),
        .reset(reset),
        .jump_en(jump_en | call_en | ret_en),
        .jump_addr(ret_en ? stack_top_addr : imm),
        .pc_out(pc_out)
    );

    flag_register flag_reg (
        .clk(clk),
        .reset(reset),
        .flag_write_en(flag_write_en),
        .alu_zero_in(alu_zero),
        .alu_neg_in(alu_neg),
        .zero_flag(zero_flag),
        .neg_flag(neg_flag)
    );

    instruction_decoder #(
        .WIDTH(INSTR_WIDTH),
        .NUMS_OPS(NUMS_OPS),
        .REGISTER_WIDTH(WIDTH),
        .REGISTER_ADDR(REGISTER_ADDR)
    ) instr_dec (
        .instr(instr),
        .zero_flag(zero_flag),
        .alu_op(alu_op),
        .rd(rd),
        .rs1(rs1),
        .rs2(rs2),
        .imm(imm),
        .reg_write_en(reg_write_en),
        .write_back_sel(write_back_sel),
        .flag_write_en(flag_write_en),
        .jump_en(jump_en),
        .mem_write_en(mem_write_en),
        .call_en(call_en),
        .ret_en(ret_en)
    );

    register_file #(
        .WIDTH(REGISTER_WIDTH),
        .NUM_REGS(NUM_REGS),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) reg_file (
        .clk(clk),
        .reset(reset),
        .write_en(reg_write_en),
        .write_addr(rd),
        .write_data(reg_write_data),
        .read_addr1(rs1),
        .read_addr2(rs2),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    simple_alu #(.WIDTH(REGISTER_WIDTH)) alu (
        .a(read_data1),
        .b(read_data2),
        .opcode(alu_op),
        .result(alu_result),
        .zero(alu_zero),
        .neg(alu_neg)
    );

    data_memory #(
        .WIDTH(REGISTER_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH_RAM)
    ) dt_ram (
        .clk(clk),
        .reset(reset),
        .mem_write_en(mem_write_en && !is_npu_mmio),
        .addr(read_data1[ADDR_WIDTH_RAM-1:0]),
        .write_data(read_data2),
        .key_in(key_in),
        .read_data(mem_read_data),
        .frame_done(frame_done),
        .npu_addr(npu_ram_addr),
        .npu_read_data(npu_ram_data)
    );

    npu_accelerator #(
        .DATA_WIDTH(REGISTER_WIDTH),
        .ACC_WIDTH(32),
        .RAM_ADDR_W(ADDR_WIDTH_RAM),
        .W_ADDR_W(W_ADDR_W)
    ) npu (
        .clk(clk),
        .reset(reset),
        .start(npu_start_pulse),
        .in_base_addr(npu_in_addr_reg),
        .w_base_addr(npu_w_addr_reg),
        .vec_len(npu_len_reg),
        .shift_amt(npu_shift_reg),
        .ram_read_addr(npu_ram_addr),
        .ram_read_data(npu_ram_data),
        .busy(npu_busy),
        .result_out(npu_result_out)
    );

    assign pc_debug  = pc_out;
    assign alu_debug = alu_result[REGISTER_WIDTH-1:0];

endmodule
