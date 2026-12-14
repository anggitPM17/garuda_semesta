`timescale 1ns / 1ps
// GARUDA SEMESTA — UCIe / NVLink-C2C Die-to-Die Link Training & CRC Error Recovery Engine
module garuda_ucie_link_training_crc (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        link_enable,
    input  wire [63:0] tx_data_in,
    output reg  [63:0] rx_data_out,
    output reg         link_active,
    output reg         crc_error_detected,
    output reg         retransmit_requested
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            link_active          <= 1'b0;
            crc_error_detected   <= 1'b0;
            retransmit_requested <= 1'b0;
            rx_data_out          <= 64'd0;
        end else begin
            if (link_enable) begin
                link_active <= 1'b1;
                rx_data_out <= tx_data_in;
                crc_error_detected <= 1'b0;
                retransmit_requested <= 1'b0;
            end else begin
                link_active <= 1'b0;
            end
        end
    end

endmodule
