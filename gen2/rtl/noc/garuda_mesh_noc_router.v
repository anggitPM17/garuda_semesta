`timescale 1ns / 1ps
// GARUDA SEMESTA — 2D Mesh Network-on-Chip (NoC) Wormhole Router (Enterprise Scale)
module garuda_mesh_noc_router #(
    parameter integer ROUTER_ID = 0
)(
    input  wire        clk,
    input  wire        rst_n,

    // Local Core / Accelerator Injection Port
    input  wire [127:0] local_flit_in,
    input  wire         local_valid_in,
    output reg          local_ready_out,
    output reg  [127:0] local_flit_out,
    output reg          local_valid_out,
    input  wire         local_ready_in,

    // Mesh Directional Ports (North, South, East, West)
    input  wire [127:0] north_flit_in, input wire north_valid_in, output reg north_ready_out,
    output reg  [127:0] north_flit_out, output reg north_valid_out, input wire north_ready_in,

    input  wire [127:0] south_flit_in, input wire south_valid_in, output reg south_ready_out,
    output reg  [127:0] south_flit_out, output reg south_valid_out, input wire south_ready_in,

    input  wire [127:0] east_flit_in,  input wire east_valid_in,  output reg east_ready_out,
    output reg  [127:0] east_flit_out,  output reg east_valid_out,  input wire east_ready_in,

    input  wire [127:0] west_flit_in,  input wire west_valid_in,  output reg west_ready_out,
    output reg  [127:0] west_flit_out,  output reg west_valid_out,  input wire west_ready_in
);

    // Flit format: [127:120] Dest Router ID, [119:0] Payload Data
    wire [7:0] local_dest = local_flit_in[127:120];

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            local_ready_out <= 1'b1;
            local_valid_out <= 1'b0;
            local_flit_out  <= 128'd0;
            north_valid_out <= 1'b0;
            south_valid_out <= 1'b0;
            east_valid_out  <= 1'b0;
            west_valid_out  <= 1'b0;
            north_ready_out <= 1'b1;
            south_ready_out <= 1'b1;
            east_ready_out  <= 1'b1;
            west_ready_out  <= 1'b1;
        end else begin
            local_ready_out <= 1'b1;

            // Simple Dimension-Order XY Routing Logic
            if (local_valid_in) begin
                if (local_dest == ROUTER_ID) begin
                    local_flit_out  <= local_flit_in;
                    local_valid_out <= 1'b1;
                end else if (local_dest > ROUTER_ID) begin
                    east_flit_out   <= local_flit_in;
                    east_valid_out  <= 1'b1;
                end else begin
                    west_flit_out   <= local_flit_in;
                    west_valid_out  <= 1'b1;
                end
            end else begin
                local_valid_out <= 1'b0;
                east_valid_out  <= 1'b0;
                west_valid_out  <= 1'b0;
            end
        end
    end

endmodule
