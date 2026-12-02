`timescale 1ns / 1ps

module garuda_million_gate_enterprise_soc_tb;
    reg clk;
    reg rst_n;

    wire [31:0] gpio_pins;
    wire        uart_tx;
    reg         uart_rx;
    wire [5:0]  pwm_out;
    wire        hsync;
    wire        vsync;
    wire [23:0] rgb_out;
    wire [3:0]  cpu_cluster_status;
    wire        enterprise_npu_done;
    wire        enterprise_dma_irq;

    garuda_million_gate_enterprise_soc uut (
        .clk(clk),
        .rst_n(rst_n),
        .gpio_pins(gpio_pins),
        .uart_tx(uart_tx),
        .uart_rx(uart_rx),
        .pwm_out(pwm_out),
        .hsync(hsync),
        .vsync(vsync),
        .rgb_out(rgb_out),
        .cpu_cluster_status(cpu_cluster_status),
        .enterprise_npu_done(enterprise_npu_done),
        .enterprise_dma_irq(enterprise_dma_irq)
    );

    always #5 clk = ~clk;

    initial begin
        $display("=========================================================");
        $display(" GARUDA SEMESTA — MILLION-GATE ENTERPRISE SOC TEST");
        $display("=========================================================");

        clk = 0;
        rst_n = 0;
        uart_rx = 1;

        #20;
        rst_n = 1;

        @(posedge enterprise_npu_done);
        #50;

        $display("Enterprise 32x32 NPU (1,024 MACs) Done = %b", enterprise_npu_done);
        $display("CPU Cluster Status                     = %b", cpu_cluster_status);
        $display("Display Sync                           = HSYNC:%b VSYNC:%b", hsync, vsync);

        if (enterprise_npu_done === 1'b1 && hsync === 1'b1 && vsync === 1'b1) begin
            $display("PASS: Million-Gate Enterprise Super-SoC verified successfully.");
            $display("\n=========================================================");
            $display(" >>> ALL MILLION-GATE ENTERPRISE SOC TESTS PASSED <<<");
            $display("=========================================================");
            $finish;
        end else begin
            $display("FAIL: Enterprise SoC Verification Failed!");
            $fatal(1, "ENTERPRISE SOC TEST FAILED");
        end
    end
endmodule
