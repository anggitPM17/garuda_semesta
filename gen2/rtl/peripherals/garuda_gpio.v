`timescale 1ns / 1ps
// GARUDA SEMESTA GEN5 — 32-bit Bidirectional GPIO Controller
module garuda_gpio (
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
    output reg         gpio_irq,

    // Physical Hardware Pins
    inout  wire [31:0] gpio_pins
);

    reg [31:0] gpio_dir;      // 0 = Input, 1 = Output
    reg [31:0] gpio_out;      // Data output register
    reg [31:0] gpio_in;       // Data input register
    reg [31:0] gpio_ie;       // Interrupt enable register

    genvar i;
    generate
        for (i = 0; i < 32; i = i + 1) begin : gpio_tri
            assign gpio_pins[i] = gpio_dir[i] ? gpio_out[i] : 1'bz;
        end
    endgenerate

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            gpio_dir   <= 32'd0;
            gpio_out   <= 32'd0;
            gpio_in    <= 32'd0;
            gpio_ie    <= 32'd0;
            ready      <= 1'b1;
            rdata      <= 64'd0;
            resp_valid <= 1'b0;
            gpio_irq   <= 1'b0;
        end else begin
            resp_valid <= 1'b0;
            ready      <= 1'b1;
            gpio_irq   <= 1'b0;

            // Sample physical input pins
            gpio_in <= gpio_pins;

            if (valid) begin
                resp_valid <= 1'b1;
                if (wen) begin
                    case (addr[3:0])
                        4'h0: gpio_dir <= wdata[31:0]; // Direction register
                        4'h4: gpio_out <= wdata[31:0]; // Data output register
                        4'h8: gpio_ie  <= wdata[31:0]; // Interrupt enable register
                        default: ;
                    endcase
                end else begin
                    case (addr[3:0])
                        4'h0: rdata <= {32'd0, gpio_dir};
                        4'h4: rdata <= {32'd0, gpio_out};
                        4'h8: rdata <= {32'd0, gpio_in};  // Read pin inputs
                        4'hC: rdata <= {32'd0, gpio_ie};
                        default: rdata <= 64'd0;
                    endcase
                end
            end
        end
    end

endmodule
