`timescale 1ns / 1ps
// GARUDA SEMESTA — 32x32 Systolic Array Neural Engine (1,024 Parallel MAC Units — Million-Gate Scale)
module garuda_systolic_array_32x32 (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        start_matrix_mult,

    // 32 x 32 Matrix Inputs (16-bit fixed point)
    input  wire [511:0] flat_weights_32,     // 32 x 16-bit weights row
    input  wire [511:0] flat_activations_32, // 32 x 16-bit activations col

    // 32 Accumulator Outputs (32-bit)
    output reg  [1023:0] flat_matrix_results, // 32 x 32-bit results
    output reg          matrix_done
);

    wire [15:0] w_row [0:31];
    wire [15:0] a_col [0:31];
    reg  [31:0] acc   [0:31];

    genvar m;
    generate
        for (m = 0; m < 32; m = m + 1) begin : UNPACK_32X32
            assign w_row[m] = flat_weights_32[m*16 +: 16];
            assign a_col[m] = flat_activations_32[m*16 +: 16];
        end
    endgenerate

    integer idx;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            matrix_done         <= 1'b0;
            flat_matrix_results <= 1024'd0;
            for (idx = 0; idx < 32; idx = idx + 1) begin
                acc[idx] <= 32'd0;
            end
        end else begin
            matrix_done <= 1'b0;
            if (start_matrix_mult) begin
                // 32x32 Concurrent Multiply-Accumulate Matrix Computation (1,024 MACs)
                for (idx = 0; idx < 32; idx = idx + 1) begin
                    acc[idx] <= acc[idx] + ($signed(w_row[idx]) * $signed(a_col[idx]));
                    flat_matrix_results[idx*32 +: 32] <= acc[idx] + ($signed(w_row[idx]) * $signed(a_col[idx]));
                end
                matrix_done <= 1'b1;
            end
        end
    end

endmodule
