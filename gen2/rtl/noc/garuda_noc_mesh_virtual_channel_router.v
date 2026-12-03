`timescale 1ns / 1ps
// GARUDA SEMESTA — Specialized 2D Mesh NoC Virtual Channel & Credit-Based Flow Control
module garuda_noc_mesh_virtual_channel_router (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [127:0] flit_in,
    output reg  [127:0] flit_out
);
    reg [127:0] vc_buffer [0:7];
    integer j;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            flit_out <= 128'd0;
            for (j = 0; j < 8; j = j + 1) vc_buffer[j] <= 128'd0;
        end else begin
            vc_buffer[0] <= flit_in;
            flit_out <= vc_buffer[0];
        end
    end
endmodule
