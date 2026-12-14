`timescale 1ns / 1ps
// GARUDA SEMESTA — NVLink & NVSwitch Inter-Chip Coherent Fabric
module garuda_nvlink_switch_fabric #(
    parameter integer NUM_NODES = 4
)(
    input  wire         clk,
    input  wire         rst_n,

    input  wire [63:0]  node0_addr, input wire node0_valid, input wire node0_wen, input wire [63:0] node0_wdata, output reg [63:0] node0_rdata, output reg node0_resp,
    input  wire [63:0]  node1_addr, input wire node1_valid, input wire node1_wen, input wire [63:0] node1_wdata, output reg [63:0] node1_rdata, output reg node1_resp,
    input  wire [63:0]  node2_addr, input wire node2_valid, input wire node2_wen, input wire [63:0] node2_wdata, output reg [63:0] node2_rdata, output reg node2_resp,
    input  wire [63:0]  node3_addr, input wire node3_valid, input wire node3_wen, input wire [63:0] node3_wdata, output reg [63:0] node3_rdata, output reg node3_resp
);

    reg [63:0] shared_cluster_memory [0:1023];

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            node0_rdata <= 64'd0; node0_resp <= 1'b0;
            node1_rdata <= 64'd0; node1_resp <= 1'b0;
            node2_rdata <= 64'd0; node2_resp <= 1'b0;
            node3_rdata <= 64'd0; node3_resp <= 1'b0;
        end else begin
            node0_resp <= 1'b0; node1_resp <= 1'b0; node2_resp <= 1'b0; node3_resp <= 1'b0;

            if (node0_valid) begin
                node0_resp <= 1'b1;
                if (node0_wen) shared_cluster_memory[node0_addr[9:0]] <= node0_wdata;
                else node0_rdata <= shared_cluster_memory[node0_addr[9:0]];
            end

            if (node1_valid) begin
                node1_resp <= 1'b1;
                if (node1_wen) shared_cluster_memory[node1_addr[9:0]] <= node1_wdata;
                else node1_rdata <= shared_cluster_memory[node1_addr[9:0]];
            end

            if (node2_valid) begin
                node2_resp <= 1'b1;
                if (node2_wen) shared_cluster_memory[node2_addr[9:0]] <= node2_wdata;
                else node2_rdata <= shared_cluster_memory[node2_addr[9:0]];
            end

            if (node3_valid) begin
                node3_resp <= 1'b1;
                if (node3_wen) shared_cluster_memory[node3_addr[9:0]] <= node3_wdata;
                else node3_rdata <= shared_cluster_memory[node3_addr[9:0]];
            end
        end
    end

endmodule
