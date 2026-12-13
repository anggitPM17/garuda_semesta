`timescale 1ns / 1ps
// GARUDA SEMESTA — Asynchronous Clock Domain Crossing (CDC) FIFO & Synchronizer
module garuda_cdc_async_fifo #(
    parameter integer DATA_WIDTH = 64,
    parameter integer FIFO_DEPTH = 16
)(
    input  wire                  wclk,
    input  wire                  wrst_n,
    input  wire                  winc,
    input  wire [DATA_WIDTH-1:0] wdata,
    output reg                   wfull,

    input  wire                  rclk,
    input  wire                  rrst_n,
    input  wire                  rinc,
    output reg  [DATA_WIDTH-1:0] rdata,
    output reg                   rempty
);

    reg [DATA_WIDTH-1:0] mem [0:FIFO_DEPTH-1];
    reg [3:0] wptr, rptr;
    reg [3:0] wq_rptr, rq_wptr;

    always @(posedge wclk or negedge wrst_n) begin
        if (!wrst_n) begin
            wptr <= 4'd0;
            wfull <= 1'b0;
            wq_rptr <= 4'd0;
        end else begin
            wq_rptr <= rptr;
            if (winc && !wfull) begin
                mem[wptr] <= wdata;
                wptr <= wptr + 4'd1;
            end
            wfull <= ((wptr + 4'd1) == wq_rptr);
        end
    end

    always @(posedge rclk or negedge rrst_n) begin
        if (!rrst_n) begin
            rptr <= 4'd0;
            rempty <= 1'b1;
            rq_wptr <= 4'd0;
            rdata <= {DATA_WIDTH{1'b0}};
        end else begin
            rq_wptr <= wptr;
            if (rinc && !rempty) begin
                rdata <= mem[rptr];
                rptr <= rptr + 4'd1;
            end
            rempty <= (rptr == rq_wptr);
        end
    end

endmodule
