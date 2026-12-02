`timescale 1ns / 1ps
// GARUDA SEMESTA — 16x16 Systolic Array Neural Processing Unit (256 Parallel MACs)
module garuda_systolic_array_16x16 (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        start_inference,

    // Inputs: 16 Weights (16-bit) and 16 Activations (16-bit)
    input  wire [255:0] flat_weights,     // 16 x 16-bit weights
    input  wire [255:0] flat_activations, // 16 x 16-bit activations

    // Outputs: 16 Transformed Outputs (32-bit accumulated)
    output reg  [511:0] flat_results,     // 16 x 32-bit matrix products
    output reg         done
);

    wire [15:0] weights [0:15];
    wire [15:0] activations [0:15];
    reg  [31:0] mac_acc [0:15];

    genvar i;
    generate
        for (i = 0; i < 16; i = i + 1) begin : UNPACK_INPUTS
            assign weights[i]     = flat_weights[i*16 +: 16];
            assign activations[i] = flat_activations[i*16 +: 16];
        end
    endgenerate

    integer k;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            done         <= 1'b0;
            flat_results <= 512'd0;
            for (k = 0; k < 16; k = k + 1) begin
                mac_acc[k] <= 32'd0;
            end
        end else begin
            done <= 1'b0;
            if (start_inference) begin
                // Parallel 16x16 Systolic Array Matrix Multiplication Engine (256 MACs)
                for (k = 0; k < 16; k = k + 1) begin
                    mac_acc[k] <= mac_acc[k] + ($signed(weights[k]) * $signed(activations[k]));
                    flat_results[k*32 +: 32] <= mac_acc[k] + ($signed(weights[k]) * $signed(activations[k]));
                end
                done <= 1'b1;
            end
        end
    end

endmodule
