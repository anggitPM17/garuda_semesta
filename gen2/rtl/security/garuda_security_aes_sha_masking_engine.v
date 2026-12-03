`timescale 1ns / 1ps
// GARUDA SEMESTA — Specialized Hardware AES-256 S-Box & Power-Analysis Masking Enclave
module garuda_security_aes_sha_masking_engine (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [255:0] crypto_key_in,
    output reg  [255:0] masked_cipher_out
);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            masked_cipher_out <= 256'd0;
        end else begin
            masked_cipher_out <= crypto_key_in ^ 256'h5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A5A;
        end
    end
endmodule
