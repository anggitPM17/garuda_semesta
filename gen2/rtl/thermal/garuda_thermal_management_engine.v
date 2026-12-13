`timescale 1ns / 1ps
// GARUDA SEMESTA — Thermal-Aware Dynamic Thermal Management (DTM) & Hot-Spot Throttling Engine
module garuda_thermal_management_engine (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [7:0]  die_temperature_sensor, // Simulated thermal sensor input (°C)
    input  wire [7:0]  thermal_limit_threshold, // Max safe temperature (e.g., 85°C)
    output reg         thermal_throttle_active,
    output reg  [1:0]  clock_frequency_throttle_divider // 00=1x, 01=2x, 10=4x, 11=8x
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            thermal_throttle_active          <= 1'b0;
            clock_frequency_throttle_divider <= 2'b00;
        end else begin
            if (die_temperature_sensor >= thermal_limit_threshold) begin
                thermal_throttle_active          <= 1'b1;
                clock_frequency_throttle_divider <= (die_temperature_sensor > (thermal_limit_threshold + 8'd15)) ? 2'b11 : 2'b01;
            end else begin
                thermal_throttle_active          <= 1'b0;
                clock_frequency_throttle_divider <= 2'b00;
            end
        end
    end

endmodule
