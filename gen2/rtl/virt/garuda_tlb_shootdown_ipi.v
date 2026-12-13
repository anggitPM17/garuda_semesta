`timescale 1ns / 1ps
// GARUDA SEMESTA — Hardware TLB Shootdown Inter-Processor Interrupt (IPI) Engine
module garuda_tlb_shootdown_ipi (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        trigger_shootdown_ipi,
    input  wire [3:0]  target_core_bitmap,
    output reg  [3:0]  tlb_flush_ack_vector
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            tlb_flush_ack_vector <= 4'd0;
        end else begin
            if (trigger_shootdown_ipi) begin
                tlb_flush_ack_vector <= target_core_bitmap;
            end
        end
    end

endmodule
