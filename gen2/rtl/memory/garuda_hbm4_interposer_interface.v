`timescale 1ns / 1ps
// GARUDA SEMESTA — HBM3e/HBM4 256-Bit Wide Interposer Memory Subsystem
module garuda_hbm4_interposer_interface (
    input  wire         clk,
    input  wire         rst_n,
    input  wire         hbm4_req_valid,
    input  wire [31:0]  hbm4_req_addr,
    input  wire         hbm4_req_wen,
    input  wire [255:0] hbm4_wdata_256,
    output reg          hbm4_ready,
    output reg  [255:0] hbm4_rdata_256,
    output reg          hbm4_resp_valid
);

    reg [255:0] hbm4_memory_stack [0:255];

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            hbm4_ready      <= 1'b1;
            hbm4_rdata_256  <= 256'd0;
            hbm4_resp_valid <= 1'b0;
        end else begin
            hbm4_resp_valid <= 1'b0;
            hbm4_ready      <= 1'b1;
            if (hbm4_req_valid) begin
                hbm4_resp_valid <= 1'b1;
                if (hbm4_req_wen) begin
                    hbm4_memory_stack[hbm4_req_addr[7:0]] <= hbm4_wdata_256;
                end else begin
                    hbm4_rdata_256 <= hbm4_memory_stack[hbm4_req_addr[7:0]];
                end
            end
        end
    end

endmodule
