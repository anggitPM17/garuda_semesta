`timescale 1ns / 1ps
// GARUDA SEMESTA — Specialized Coherent L1/L2 MSHR & MESI Snoop State Machine
module garuda_cache_mshr_mesi_controller (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        snoop_req,
    output reg  [1:0]  mesi_state_resolved
);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            mesi_state_resolved <= 2'b00; // Invalid
        end else begin
            if (snoop_req) mesi_state_resolved <= 2'b01; // Shared
            else mesi_state_resolved <= 2'b10; // Exclusive
        end
    end
endmodule
