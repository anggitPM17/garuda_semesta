`timescale 1ns / 1ps
// GARUDA SEMESTA GEN5 — UART Serial Communication Engine
module garuda_uart (
    input  wire        clk,
    input  wire        rst_n,

    // MMIO Interface
    input  wire [63:0] addr,
    input  wire        valid,
    input  wire        wen,
    input  wire [63:0] wdata,
    output reg         ready,
    output reg  [63:0] rdata,
    output reg         resp_valid,
    output reg         uart_irq,

    // Physical Serial Pins
    output reg         tx,
    input  wire        rx
);

    reg [7:0] tx_buffer;
    reg [7:0] rx_buffer;
    reg       tx_busy;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            tx_buffer  <= 8'd0;
            rx_buffer  <= 8'd0;
            tx_busy    <= 1'b0;
            tx         <= 1'b1; // Idle high
            ready      <= 1'b1;
            rdata      <= 64'd0;
            resp_valid <= 1'b0;
            uart_irq   <= 1'b0;
        end else begin
            resp_valid <= 1'b0;
            ready      <= 1'b1;
            uart_irq   <= 1'b0;

            if (valid) begin
                resp_valid <= 1'b1;
                if (wen) begin
                    case (addr[3:0])
                        4'h0: begin // TX Data Write
                            tx_buffer <= wdata[7:0];
                            tx_busy   <= 1'b1;
                            tx        <= wdata[0]; // Transmit bit
                            uart_irq  <= 1'b1;     // TX complete IRQ
                        end
                        default: ;
                    endcase
                end else begin
                    case (addr[3:0])
                        4'h0: rdata <= {56'd0, rx_buffer};
                        4'h4: rdata <= {63'd0, tx_busy};
                        default: rdata <= 64'd0;
                    endcase
                end
            end
        end
    end

endmodule
