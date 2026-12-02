`timescale 1ns / 1ps
// GARUDA SEMESTA — Shared Main RAM Subsystem (32KB Synthesizable RAM with 64-bit Address Indexing)
module garuda_shared_ram #(
    parameter integer LATENCY = 1
)(
    input  wire        clk,
    input  wire        rst_n,
    input  wire [63:0] addr,
    input  wire        valid,
    input  wire        wen,
    input  wire [2:0]  funct3,
    input  wire [63:0] wdata,
    output reg         ready,
    output reg  [63:0] rdata,
    output reg         resp_valid
);

    // 32KB RAM memory array (32768 bytes)
    reg [7:0] dmem [0:32767];

    reg [3:0] latency_counter;
    reg       busy;

    integer idx;
    initial begin
        for (idx = 0; idx < 32768; idx = idx + 1) begin
            dmem[idx] = 8'd0;
        end
    end

    wire [14:0] a15 = addr[14:0];

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ready           <= 1'b1;
            rdata           <= 64'd0;
            resp_valid      <= 1'b0;
            latency_counter <= 4'd0;
            busy            <= 1'b0;
        end else begin
            resp_valid <= 1'b0;
            if (!busy) begin
                ready <= 1'b1;
                if (valid) begin
                    busy            <= 1'b1;
                    ready           <= 1'b0;
                    latency_counter <= (LATENCY == 0) ? 4'd0 : LATENCY[3:0];
                    if (LATENCY == 0) begin
                        resp_valid <= 1'b1;
                        busy       <= 1'b0;
                        ready      <= 1'b1;
                        if (wen) begin
                            case (funct3[1:0])
                                2'b00: if (a15 < 32768) dmem[a15] <= wdata[7:0];
                                2'b01: if (a15 < 32767) begin dmem[a15] <= wdata[7:0]; dmem[a15+1] <= wdata[15:8]; end
                                2'b10: if (a15 < 32765) begin dmem[a15] <= wdata[7:0]; dmem[a15+1] <= wdata[15:8]; dmem[a15+2] <= wdata[23:16]; dmem[a15+3] <= wdata[31:24]; end
                                2'b11: if (a15 < 32761) begin
                                    dmem[a15]   <= wdata[7:0];   dmem[a15+1] <= wdata[15:8];
                                    dmem[a15+2] <= wdata[23:16]; dmem[a15+3] <= wdata[31:24];
                                    dmem[a15+4] <= wdata[39:32]; dmem[a15+5] <= wdata[47:40];
                                    dmem[a15+6] <= wdata[55:48]; dmem[a15+7] <= wdata[63:56];
                                end
                            endcase
                        end else begin
                            case (funct3[1:0])
                                2'b00: rdata <= {{56{dmem[a15][7]}}, dmem[a15]};
                                2'b01: rdata <= {{48{dmem[a15+1][7]}}, dmem[a15+1], dmem[a15]};
                                2'b10: rdata <= {{32{dmem[a15+3][7]}}, dmem[a15+3], dmem[a15+2], dmem[a15+1], dmem[a15]};
                                2'b11: rdata <= {dmem[a15+7], dmem[a15+6], dmem[a15+5], dmem[a15+4], dmem[a15+3], dmem[a15+2], dmem[a15+1], dmem[a15]};
                            endcase
                        end
                    end
                end
            end else begin
                if (latency_counter > 4'd1) begin
                    latency_counter <= latency_counter - 4'd1;
                end else begin
                    resp_valid <= 1'b1;
                    busy       <= 1'b0;
                    ready      <= 1'b1;
                    if (wen) begin
                        case (funct3[1:0])
                            2'b00: if (a15 < 32768) dmem[a15] <= wdata[7:0];
                            2'b01: if (a15 < 32767) begin dmem[a15] <= wdata[7:0]; dmem[a15+1] <= wdata[15:8]; end
                            2'b10: if (a15 < 32765) begin dmem[a15] <= wdata[7:0]; dmem[a15+1] <= wdata[15:8]; dmem[a15+2] <= wdata[23:16]; dmem[a15+3] <= wdata[31:24]; end
                            2'b11: if (a15 < 32761) begin
                                dmem[a15]   <= wdata[7:0];   dmem[a15+1] <= wdata[15:8];
                                dmem[a15+2] <= wdata[23:16]; dmem[a15+3] <= wdata[31:24];
                                dmem[a15+4] <= wdata[39:32]; dmem[a15+5] <= wdata[47:40];
                                dmem[a15+6] <= wdata[55:48]; dmem[a15+7] <= wdata[63:56];
                            end
                        endcase
                    end else begin
                        case (funct3[1:0])
                            2'b00: rdata <= {{56{dmem[a15][7]}}, dmem[a15]};
                            2'b01: rdata <= {{48{dmem[a15+1][7]}}, dmem[a15+1], dmem[a15]};
                            2'b10: rdata <= {{32{dmem[a15+3][7]}}, dmem[a15+3], dmem[a15+2], dmem[a15+1], dmem[a15]};
                            2'b11: rdata <= {dmem[a15+7], dmem[a15+6], dmem[a15+5], dmem[a15+4], dmem[a15+3], dmem[a15+2], dmem[a15+1], dmem[a15]};
                        endcase
                    end
                end
            end
        end
    end

`ifndef SYNTHESIS
    task load_hex(input string filename);
        $readmemh(filename, dmem);
    endtask
`endif

endmodule
