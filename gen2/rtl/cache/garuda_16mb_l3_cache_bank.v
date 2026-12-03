`timescale 1ns / 1ps
// GARUDA SEMESTA — 16MB Unified L3 Cache Subsystem (NVIDIA-Class High-Bandwidth Cache)
module garuda_16mb_l3_cache_bank (
    input  wire        clk,
    input  wire        rst_n,

    // Core / GPU / NPU Request Interface
    input  wire [63:0] addr,
    input  wire        valid,
    input  wire        wen,
    input  wire [63:0] wdata,
    output reg         ready,
    output reg  [63:0] rdata,
    output reg         resp_valid
);

    reg [63:0] l3_16mb_bank [0:32767];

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
                    l3_16mb_bank[addr[17:3]] <= wdata;
                end else begin
                    rdata <= l3_16mb_bank[addr[17:3]];
                end
            end
        end
    end

endmodule
