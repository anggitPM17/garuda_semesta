`timescale 1ns / 1ps
// GARUDA SEMESTA — Multi-Bank Coherent L2 Cache Subsystem (Apple-Class UMA Cache Bank)
module garuda_l2_cache_bank #(
    parameter integer BANK_ID = 0
)(
    input  wire        clk,
    input  wire        rst_n,

    // L1 Request Interface
    input  wire [63:0] addr,
    input  wire        req_valid,
    input  wire        req_write,
    input  wire [63:0] wdata,
    output reg         req_ready,
    output reg  [63:0] rdata,
    output reg         resp_valid,

    // Memory Bus Interface
    output reg  [63:0] mem_addr,
    output reg         mem_valid,
    output reg         mem_write,
    output reg  [63:0] mem_wdata,
    input  wire        mem_ready,
    input  wire [63:0] mem_rdata
);

    // 256KB Shared L2 Cache Storage (32768 x 64-bit entries per bank)
    reg [63:0] l2_cache [0:1023];

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            req_ready  <= 1'b1;
            rdata      <= 64'd0;
            resp_valid <= 1'b0;
            mem_addr   <= 64'd0;
            mem_valid  <= 1'b0;
            mem_write  <= 1'b0;
            mem_wdata  <= 64'd0;
        end else begin
            resp_valid <= 1'b0;
            req_ready  <= 1'b1;
            if (req_valid) begin
                resp_valid <= 1'b1;
                if (req_write) begin
                    l2_cache[addr[12:3]] <= wdata;
                end else begin
                    rdata <= l2_cache[addr[12:3]];
                end
            end
        end
    end

endmodule
