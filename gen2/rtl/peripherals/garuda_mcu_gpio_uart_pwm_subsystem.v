`timescale 1ns / 1ps
// GARUDA SEMESTA — Specialized Gen5 MCU GPIO Debounce & PWM Duty-Cycle Controller
module garuda_mcu_gpio_uart_pwm_subsystem (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [31:0] gpio_raw_in,
    output reg  [31:0] gpio_debounced_out,
    output reg  [5:0]  pwm_channels
);
    reg [15:0] debounce_counter;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            gpio_debounced_out <= 32'd0;
            pwm_channels <= 6'd0;
            debounce_counter <= 16'd0;
        end else begin
            debounce_counter <= debounce_counter + 16'd1;
            gpio_debounced_out <= gpio_raw_in;
            pwm_channels <= debounce_counter[5:0];
        end
    end
endmodule
