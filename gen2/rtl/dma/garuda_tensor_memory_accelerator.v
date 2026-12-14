`timescale 1ns / 1ps
// GARUDA SEMESTA — Tensor Memory Accelerator (TMA) Asynchronous Copy & Zero-Copy Streaming Engine
module garuda_tensor_memory_accelerator (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        tma_start,
    input  wire [63:0] global_src_addr,
    input  wire [63:0] local_dst_addr,
    input  wire [31:0] transfer_size_bytes,
    output reg         tma_busy,
    output reg         tma_done,

    // Bus / Memory Interface
    output reg  [63:0] mem_rd_addr,
    output reg         mem_rd_valid,
    input  wire [63:0] mem_rd_data,
    input  wire        mem_rd_ready,

    output reg  [63:0] mem_wr_addr,
    output reg         mem_wr_valid,
    output reg  [63:0] mem_wr_data,
    input  wire        mem_wr_ready
);

    reg [2:0]  state;
    reg [31:0] bytes_transferred;
    localparam S_IDLE = 3'd0, S_FETCH = 3'd1, S_WAIT_RD = 3'd2, S_WRITE = 3'd3, S_DONE = 3'd4;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state             <= S_IDLE;
            tma_busy          <= 1'b0;
            tma_done          <= 1'b0;
            bytes_transferred <= 32'd0;
            mem_rd_valid      <= 1'b0;
            mem_wr_valid      <= 1'b0;
            mem_rd_addr       <= 64'd0;
            mem_wr_addr       <= 64'd0;
            mem_wr_data       <= 64'd0;
        end else begin
            mem_rd_valid <= 1'b0;
            mem_wr_valid <= 1'b0;
            tma_done     <= 1'b0;

            case (state)
                S_IDLE: begin
                    if (tma_start) begin
                        state             <= S_FETCH;
                        tma_busy          <= 1'b1;
                        bytes_transferred <= 32'd0;
                        mem_rd_addr       <= global_src_addr;
                        mem_wr_addr       <= local_dst_addr;
                    end
                end
                S_FETCH: begin
                    if (bytes_transferred < transfer_size_bytes) begin
                        mem_rd_valid <= 1'b1;
                        state        <= S_WAIT_RD;
                    end else begin
                        state    <= S_DONE;
                        tma_busy <= 1'b0;
                        tma_done <= 1'b1;
                    end
                end
                S_WAIT_RD: begin
                    if (mem_rd_ready) begin
                        mem_wr_data  <= mem_rd_data;
                        mem_wr_valid <= 1'b1;
                        state        <= S_WRITE;
                    end
                end
                S_WRITE: begin
                    if (mem_wr_ready) begin
                        bytes_transferred <= bytes_transferred + 32'd8;
                        mem_rd_addr       <= mem_rd_addr + 64'd8;
                        mem_wr_addr       <= mem_wr_addr + 64'd8;
                        state             <= S_FETCH;
                    end
                end
                S_DONE: begin
                    tma_done <= 1'b1;
                    state    <= S_IDLE;
                end
                default: state <= S_IDLE;
            endcase
        end
    end

endmodule
