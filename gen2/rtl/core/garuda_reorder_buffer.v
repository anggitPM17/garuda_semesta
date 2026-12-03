`timescale 1ns / 1ps
// GARUDA SEMESTA — Reorder Buffer (ROB) for Out-of-Order In-Order Commit (Enterprise Scale)
module garuda_reorder_buffer #(
    parameter integer ROB_SIZE = 32
)(
    input  wire        clk,
    input  wire        rst_n,

    // Dispatch / Allocate Interface
    input  wire        alloc_valid,
    input  wire [31:0] alloc_instruction,
    input  wire [4:0]  alloc_dest_reg,
    output reg  [$clog2(ROB_SIZE)-1:0] alloc_rob_tag,
    output reg         rob_full,

    // Execution / Writeback Interface
    input  wire        wb_valid,
    input  wire [$clog2(ROB_SIZE)-1:0] wb_rob_tag,
    input  wire [63:0] wb_result,
    input  wire        wb_exception,

    // Commit Interface (In-Order)
    output reg         commit_valid,
    output reg [4:0]   commit_dest_reg,
    output reg [63:0]  commit_result,
    output reg         commit_exception
);

    reg [31:0] rob_inst   [0:ROB_SIZE-1];
    reg [4:0]  rob_dest   [0:ROB_SIZE-1];
    reg [63:0] rob_data   [0:ROB_SIZE-1];
    reg        rob_ready  [0:ROB_SIZE-1];
    reg        rob_except [0:ROB_SIZE-1];
    reg        rob_valid  [0:ROB_SIZE-1];

    reg [$clog2(ROB_SIZE)-1:0] head_ptr;
    reg [$clog2(ROB_SIZE)-1:0] tail_ptr;
    reg [ROB_SIZE:0]          count;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            head_ptr     <= 0;
            tail_ptr     <= 0;
            count        <= 0;
            rob_full     <= 1'b0;
            commit_valid <= 1'b0;
            commit_dest_reg <= 5'd0;
            commit_result <= 64'd0;
            commit_exception <= 1'b0;

            for (integer i = 0; i < ROB_SIZE; i = i + 1) begin
                rob_valid[i]  <= 1'b0;
                rob_ready[i]  <= 1'b0;
                rob_except[i] <= 1'b0;
            end
        end else begin
            commit_valid <= 1'b0;
            rob_full     <= (count >= ROB_SIZE);

            // Allocation (Dispatch)
            if (alloc_valid && !rob_full) begin
                rob_inst[tail_ptr]   <= alloc_instruction;
                rob_dest[tail_ptr]   <= alloc_dest_reg;
                rob_valid[tail_ptr]  <= 1'b1;
                rob_ready[tail_ptr]  <= 1'b0;
                rob_except[tail_ptr] <= 1'b0;
                alloc_rob_tag        <= tail_ptr;
                tail_ptr             <= (tail_ptr + 1) % ROB_SIZE;
                count                <= count + 1;
            end

            // Writeback (Out-of-Order Completion)
            if (wb_valid) begin
                rob_data[wb_rob_tag]   <= wb_result;
                rob_ready[wb_rob_tag]  <= 1'b1;
                rob_except[wb_rob_tag] <= wb_exception;
            end

            // Commit (Strictly In-Order)
            if (count > 0 && rob_valid[head_ptr] && rob_ready[head_ptr]) begin
                commit_valid     <= 1'b1;
                commit_dest_reg  <= rob_dest[head_ptr];
                commit_result    <= rob_data[head_ptr];
                commit_exception <= rob_except[head_ptr];
                rob_valid[head_ptr] <= 1'b0;
                head_ptr         <= (head_ptr + 1) % ROB_SIZE;
                count            <= count - 1;
            end
        end
    end

endmodule
