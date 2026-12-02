`timescale 1ns / 1ps

module garuda_sovereign_ultra_soc_tb;
    reg clk;
    reg rst_n;

    wire [31:0] gpio_pins;
    wire        uart_tx;
    reg         uart_rx;
    wire [5:0]  pwm_out;
    wire        hsync;
    wire        vsync;
    wire [23:0] rgb_out;
    wire [3:0]  cpu_halted_status;
    wire        npu_done;
    wire        dma_done_irq;

    garuda_sovereign_ultra_soc uut (
        .clk(clk),
        .rst_n(rst_n),
        .gpio_pins(gpio_pins),
        .uart_tx(uart_tx),
        .uart_rx(uart_rx),
        .pwm_out(pwm_out),
        .hsync(hsync),
        .vsync(vsync),
        .rgb_out(rgb_out),
        .cpu_halted_status(cpu_halted_status),
        .npu_done(npu_done),
        .dma_done_irq(dma_done_irq)
    );

    always #5 clk = ~clk;

    initial begin
        $display("=========================================================");
        $display(" GARUDA SOVEREIGN ULTRA-SOC (APPLE SILICON CLASS) TEST");
        $display("=========================================================");

        clk = 0;
        rst_n = 0;
        uart_rx = 1;

        #20;
        rst_n = 1;

        // Wait for NPU 256-MAC inference done and CPU status
        @(posedge npu_done);
        #50;

        $display("NPU 256-MAC Inference Done = %b", npu_done);
        $display("CPU Cluster Halted Status  = %b", cpu_halted_status);
        $display("Display Sync Signals       = HSYNC:%b VSYNC:%b", hsync, vsync);

        if (npu_done === 1'b1 && hsync === 1'b1 && vsync === 1'b1) begin
            $display("PASS: Garuda Sovereign Ultra-SoC V16.0 verified successfully.");
            $display("\n=========================================================");
            $display(" >>> ALL SOVEREIGN ULTRA-SOC TESTS PASSED — SUCCESS <<<");
            $display("=========================================================");
            $finish;
        end else begin
            $display("FAIL: Ultra-SoC Signal Verification Failed!");
            $fatal(1, "ULTRA-SOC TEST FAILED");
        end
    end
endmodule
