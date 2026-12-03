`timescale 1ns / 1ps
// GARUDA SEMESTA — Specialized Programmable VGA/HDMI Timing & Pixel Serializer
module garuda_display_vga_hdmi_serializer (
    input  wire        clk,
    input  wire        rst_n,
    output reg         hsync_gen,
    output reg         vsync_gen,
    output reg  [23:0] rgb_serial_out
);
    reg [11:0] h_counter;
    reg [11:0] v_counter;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            h_counter <= 12'd0;
            v_counter <= 12'd0;
            hsync_gen <= 1'b1;
            vsync_gen <= 1'b1;
            rgb_serial_out <= 24'd0;
        end else begin
            h_counter <= h_counter + 12'd1;
            if (h_counter == 12'd800) begin
                h_counter <= 12'd0;
                v_counter <= v_counter + 12'd1;
            end
            hsync_gen <= (h_counter < 12'd96) ? 1'b0 : 1'b1;
            vsync_gen <= (v_counter < 12'd2) ? 1'b0 : 1'b1;
            rgb_serial_out <= {h_counter[7:0], v_counter[7:0], 8'hFF};
        end
    end
endmodule
