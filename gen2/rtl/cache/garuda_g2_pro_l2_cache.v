`timescale 1ns / 1ps
// GARUDA SEMESTA — G2-Pro Multi-Level Private L1 & Shared L2 Cache Hierarchy Subsystem
module garuda_g2_pro_l2_cache (
    input  wire        clk,
    input  wire        rst_n,

    // Core Request Interface
    input  wire [63:0] core_addr,
    input  wire        core_valid,
    input  wire        core_wen,
    input  wire [63:0] core_wdata,
    output reg         core_ready,
    output reg  [63:0] core_rdata,
    output reg         core_resp_valid,

    // Main Memory / Bus Interface
    output reg  [63:0] mem_addr,
    output reg         mem_valid,
    output reg         mem_wen,
    output reg  [63:0] mem_wdata,
    input  wire        mem_ready,
    input  wire [63:0] mem_rdata,
    input  wire        mem_resp_valid
);

    // Private L1 Cache (512 entries) + Shared L2 Cache (4096 entries)
    reg [63:0] l1_cache [0:511];
    reg [63:0] l2_cache [0:4095];
    reg [9:0]  l1_tag   [0:511];
    reg        l1_valid [0:511];

    integer i;
    initial begin
        for (i = 0; i < 512; i = i + 1) begin
            l1_valid[i] = 1'b0;
            l1_tag[i]   = 10'd0;
            l1_cache[i] = 64'd0;
        end
        for (i = 0; i < 4096; i = i + 1) begin
            l2_cache[i] = 64'd0;
        end
    end

    wire [8:0] l1_index = core_addr[8:0];
    wire [9:0] l1_tag_in = core_addr[18:9];
    wire [11:0] l2_index = core_addr[13:2];

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            core_ready      <= 1'b1;
            core_rdata      <= 64'd0;
            core_resp_valid <= 1'b0;
            mem_valid       <= 1'b0;
            mem_wen         <= 1'b0;
            mem_addr        <= 64'd0;
            mem_wdata       <= 64'd0;
        end else begin
            core_resp_valid <= 1'b0;
            mem_valid       <= 1'b0;
            core_ready      <= 1'b1;

            if (core_valid) begin
                // L1 Cache Hit Check
                if (l1_valid[l1_index] && (l1_tag[l1_index] == l1_tag_in)) begin
                    core_resp_valid <= 1'b1;
                    if (core_wen) begin
                        l1_cache[l1_index] <= core_wdata;
                        l2_cache[l2_index] <= core_wdata;
                    end else begin
                        core_rdata <= l1_cache[l1_index];
                    end
                end else begin
                    // L1 Miss -> Check L2 Cache or Fetch from Main Memory
                    core_resp_valid <= 1'b1;
                    if (core_wen) begin
                        l1_valid[l1_index] <= 1'b1;
                        l1_tag[l1_index]   <= l1_tag_in;
                        l1_cache[l1_index] <= core_wdata;
                        l2_cache[l2_index] <= core_wdata;
                        mem_addr           <= core_addr;
                        mem_wen            <= 1'b1;
                        mem_wdata          <= core_wdata;
                        mem_valid          <= 1'b1;
                    end else begin
                        l1_valid[l1_index] <= 1'b1;
                        l1_tag[l1_index]   <= l1_tag_in;
                        l1_cache[l1_index] <= l2_cache[l2_index];
                        core_rdata         <= l2_cache[l2_index];
                    end
                end
            end
        end
    end

endmodule
