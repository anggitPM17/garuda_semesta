`timescale 1ns / 1ps
// GARUDA SEMESTA GEN5 — 6-Channel PWM Motor & LED Controller
module garuda_timer_pwm (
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

    // 6-Channel PWM Outputs
    output reg  [5:0]  pwm_out
);

    reg [15:0] pwm_counter;
    reg [15:0] duty_cycle [0:5];
    integer i;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pwm_counter   <= 16'd0;
            for (i = 0; i < 6; i = i + 1) duty_cycle[i] <= 16'd0;
            pwm_out       <= 6'b000000;
            ready         <= 1'b1;
            rdata         <= 64'd0;
            resp_valid    <= 1'b0;
        end else begin
            resp_valid  <= 1'b0;
            ready       <= 1'b1;
            pwm_counter <= pwm_counter + 16'd1;

            if (valid) begin
                resp_valid <= 1'b1;
                if (wen) begin
                    if (addr[3:0] <= 4'hA)
                        duty_cycle[addr[3:1]] <= wdata[15:0];
                end else begin
                    if (addr[3:0] <= 4'hA)
                        rdata <= {48'd0, duty_cycle[addr[3:1]]};
                end
            end

            // Compare PWM Counter against duty cycles
            for (i = 0; i < 6; i = i + 1) begin
                pwm_out[i] <= (pwm_counter < duty_cycle[i]);
            end
        end
    end

endmodule
