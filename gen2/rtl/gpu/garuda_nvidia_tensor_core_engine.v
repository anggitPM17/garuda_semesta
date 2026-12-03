`timescale 1ns / 1ps
// GARUDA SEMESTA — NVIDIA-Class Hardware Tensor Core (Mixed-Precision Matrix Multiply-Accumulate)
module garuda_nvidia_tensor_core_engine (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        tensor_start,

    // Matrix Multiply-Accumulate Inputs: D = A x B + C
    input  wire [255:0] matrix_a_flat, // 16 x 16-bit
    input  wire [255:0] matrix_b_flat, // 16 x 16-bit
    input  wire [511:0] matrix_c_flat, // 16 x 32-bit

    output reg  [511:0] matrix_d_flat, // 16 x 32-bit result matrix
    output reg          tensor_done
);

    wire [15:0] a [0:3][0:3];
    wire [15:0] b [0:3][0:3];
    reg  [31:0] c [0:3][0:3];
    reg  [31:0] d [0:3][0:3];

    genvar r, col;
    generate
        for (r = 0; r < 4; r = r + 1) begin : ROW_GEN
            for (col = 0; col < 4; col = col + 1) begin : COL_GEN
                assign a[r][col] = matrix_a_flat[(r*4 + col)*16 +: 16];
                assign b[r][col] = matrix_b_flat[(r*4 + col)*16 +: 16];
            end
        end
    endgenerate

    integer i, j, k;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            tensor_done   <= 1'b0;
            matrix_d_flat <= 512'd0;
            for (i = 0; i < 4; i = i + 1) begin
                for (j = 0; j < 4; j = j + 1) begin
                    c[i][j] <= 32'd0;
                    d[i][j] <= 32'd0;
                end
            end
        end else begin
            tensor_done <= 1'b0;
            if (tensor_start) begin
                for (i = 0; i < 4; i = i + 1) begin
                    for (j = 0; j < 4; j = j + 1) begin
                        c[i][j] = matrix_c_flat[(i*4 + j)*32 +: 32];
                        d[i][j] = c[i][j];
                        for (k = 0; k < 4; k = k + 1) begin
                            d[i][j] = d[i][j] + ($signed(a[i][k]) * $signed(b[k][j]));
                        end
                        matrix_d_flat[(i*4 + j)*32 +: 32] <= d[i][j];
                    end
                end
                tensor_done <= 1'b1;
            end
        end
    end

endmodule
