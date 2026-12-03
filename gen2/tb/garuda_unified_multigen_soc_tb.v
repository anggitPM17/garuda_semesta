`timescale 1ns / 1ps

module garuda_unified_multigen_soc_tb;
    reg clk;
    reg rst_n;

    wire [31:0] gpio_pins;
    wire        uart_tx;
    reg         uart_rx;
    wire [5:0]  pwm_out;
    wire        hsync;
    wire        vsync;
    wire [23:0] rgb_out;
    wire [3:0]  gen2_cpu_status;
    wire        gen3_gpu_vpu_done;
    wire        gen4_npu_done;
    wire        gen5_mcu_ready;
    wire        cosmic_megastructure_active;

    garuda_unified_multigen_soc uut (
        .clk(clk),
        .rst_n(rst_n),
        .gpio_pins(gpio_pins),
        .uart_tx(uart_tx),
        .uart_rx(uart_rx),
        .pwm_out(pwm_out),
        .hsync(hsync),
        .vsync(vsync),
        .rgb_out(rgb_out),
        .gen2_cpu_status(gen2_cpu_status),
        .gen3_gpu_vpu_done(gen3_gpu_vpu_done),
        .gen4_npu_done(gen4_npu_done),
        .gen5_mcu_ready(gen5_mcu_ready),
        .cosmic_megastructure_active(cosmic_megastructure_active)
    );

    always #5 clk = ~clk;

    initial begin
        $display("=========================================================");
        $display(" GARUDA SEMESTA — UNIFIED MULTI-GENERATIONAL SOC TEST");
        $display("=========================================================");

        clk = 0;
        rst_n = 0;
        uart_rx = 1;

        #20;
        rst_n = 1;

        @(posedge gen4_npu_done);
        #50;

        $display("Gen2 CPU Cluster Status = %b", gen2_cpu_status);
        $display("Gen3 GPU VPU Done       = %b", gen3_gpu_vpu_done);
        $display("Gen4 Super-NPU Done     = %b", gen4_npu_done);
        $display("Gen5 MCU Ready          = %b", gen5_mcu_ready);
        $display("Cosmic Active           = %b", cosmic_megastructure_active);

        if (gen4_npu_done === 1'b1 && gen5_mcu_ready === 1'b1 && cosmic_megastructure_active === 1'b1) begin
            $display("PASS: Unified Multi-Generational Enterprise SoC verified successfully.");
            $display("\n=========================================================");
            $display(" >>> ALL UNIFIED MULTI-GEN SOC TESTS PASSED — SUCCESS <<<");
            $display("=========================================================");
            $finish;
        end else begin
            $display("FAIL: Unified Multi-Gen SoC Verification Failed!");
            $fatal(1, "UNIFIED MULTI-GEN SOC TEST FAILED");
        end
    end
endmodule
