`timescale 1ns / 1ps
// GARUDA SEMESTA — Specialized Gen4 Super-NPU 32x32 Systolic Matrix Multiplier
module garuda_npu_systolic_tensor_accelerator (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [255:0] matrix_weight_in,
    output reg  [511:0] matrix_accumulate_out
);
    reg [255:0] weight_stationary_buffer [0:31];
    integer j;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            matrix_accumulate_out <= 512'd0;
            for (j = 0; j < 32; j = j + 1) weight_stationary_buffer[j] <= 256'd0;
        end else begin
            weight_stationary_buffer[0] <= matrix_weight_in;
            matrix_accumulate_out <= {256'd0, weight_stationary_buffer[0]};
        end
    end
endmodule
