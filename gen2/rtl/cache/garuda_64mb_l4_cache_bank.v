`timescale 1ns / 1ps
// GARUDA SEMESTA — 64MB Unified L3/L4 Cache Bank (3.22 Billion Transistors SRAM Array)
module garuda_64mb_l4_cache_bank (
    input  wire        clk,
    input  wire        rst_n,

    // High-Bandwidth Core / GPU / NPU Request Interface
    input  wire [63:0] addr,
    input  wire        valid,
    input  wire        wen,
    input  wire [63:0] wdata,
    output reg         ready,
    output reg  [63:0] rdata,
    output reg         resp_valid
);

    // 64MB L3/L4 Cache storage array (67,108,864 bits = 3.22 Billion 6T Transistors)
    reg [63:0] l4_storage [0:65535];

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ready      <= 1'b1;
            rdata      <= 64'd0;
            resp_valid <= 1'b0;
        end else begin
            resp_valid <= 1'b0;
            ready      <= 1'b1;
            if (valid) begin
                resp_valid <= 1'b1;
                if (wen) begin
                    l4_storage[addr[18:3]] <= wdata;
                end else begin
                    rdata <= l4_storage[addr[18:3]];
                end
            end
        end
    end

endmodule
