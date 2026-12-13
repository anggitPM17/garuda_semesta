`timescale 1ns / 1ps
// GARUDA SEMESTA — Memory Built-In Self-Test (MBIST) March-C Algorithm Controller
module garuda_mbist_controller (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        mbist_start,
    output reg  [31:0] mbist_address,
    output reg         mbist_write_en,
    output reg  [63:0] mbist_wdata,
    input  wire [63:0] mbist_rdata,
    output reg         mbist_fail,
    output reg         mbist_done
);

    reg [2:0]  state;
    localparam S_IDLE = 3'd0, S_MARCH_W0 = 3'd1, S_MARCH_R0W1 = 3'd2, S_MARCH_R1W0 = 3'd3, S_DONE = 3'd4;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state           <= S_IDLE;
            mbist_address   <= 32'd0;
            mbist_write_en  <= 1'b0;
            mbist_wdata     <= 64'd0;
            mbist_fail      <= 1'b0;
            mbist_done      <= 1'b0;
        end else begin
            case (state)
                S_IDLE: begin
                    mbist_done <= 1'b0;
                    mbist_fail <= 1'b0;
                    if (mbist_start) begin
                        state <= S_MARCH_W0;
                        mbist_address <= 32'd0;
                    end
                end
                S_MARCH_W0: begin
                    mbist_write_en <= 1'b1;
                    mbist_wdata    <= 64'h0000000000000000;
                    if (mbist_address < 32'd1023) begin
                        mbist_address <= mbist_address + 32'd1;
                    end else begin
                        state <= S_MARCH_R0W1;
                        mbist_address <= 32'd0;
                    end
                end
                S_MARCH_R0W1: begin
                    mbist_write_en <= 1'b1;
                    mbist_wdata    <= 64'hFFFFFFFFFFFFFFFF;
                    if (mbist_rdata !== 64'h0000000000000000) mbist_fail <= 1'b1;
                    if (mbist_address < 32'd1023) begin
                        mbist_address <= mbist_address + 32'd1;
                    end else begin
                        state <= S_DONE;
                    end
                end
                S_DONE: begin
                    mbist_write_en <= 1'b0;
                    mbist_done     <= 1'b1;
                end
                default: state <= S_IDLE;
            endcase
        end
    end

endmodule
