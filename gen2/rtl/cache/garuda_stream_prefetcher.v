`timescale 1ns / 1ps
// GARUDA SEMESTA — Hardware Next-Line & Stream Instruction/Data Prefetcher
module garuda_stream_prefetcher (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [63:0] current_access_addr,
    input  wire        access_valid,
    output reg  [63:0] prefetch_addr_out,
    output reg         prefetch_valid_out
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            prefetch_addr_out  <= 64'd0;
            prefetch_valid_out <= 1'b0;
        end else begin
            if (access_valid) begin
                // Aggressively prefetch the next cache line (+64 bytes)
                prefetch_addr_out  <= current_access_addr + 64'd64;
                prefetch_valid_out <= 1'b1;
            end else begin
                prefetch_valid_out <= 1'b0;
            end
        end
    end

endmodule
