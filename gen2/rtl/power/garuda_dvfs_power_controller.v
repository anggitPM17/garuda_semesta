`timescale 1ns / 1ps
// GARUDA SEMESTA — Dynamic Voltage & Frequency Scaling (DVFS) & Power Gating Controller
module garuda_dvfs_power_controller (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        gpu_idle_signal,
    input  wire        npu_idle_signal,
    output reg  [1:0]  cpu_frequency_scaler, // 00=Full, 01=Half, 10=Quarter
    output reg         gpu_power_gate_n,     // 0=Powered Off, 1=Powered On
    output reg         npu_power_gate_n      // 0=Powered Off, 1=Powered On
);

    reg [7:0] idle_counter;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cpu_frequency_scaler <= 2'b00;
            gpu_power_gate_n     <= 1'b1;
            npu_power_gate_n     <= 1'b1;
            idle_counter         <= 8'd0;
        end else begin
            if (gpu_idle_signal) begin
                gpu_power_gate_n <= 1'b0; // Power gate idle GPU
            end else begin
                gpu_power_gate_n <= 1'b1;
            end

            if (npu_idle_signal) begin
                npu_power_gate_n <= 1'b0; // Power gate idle NPU
            end else begin
                npu_power_gate_n <= 1'b1;
            end

            idle_counter <= idle_counter + 8'd1;
            if (idle_counter > 8'd200) begin
                cpu_frequency_scaler <= 2'b01; // Scale down frequency to save power
            end else begin
                cpu_frequency_scaler <= 2'b00;
            end
        end
    end

endmodule
