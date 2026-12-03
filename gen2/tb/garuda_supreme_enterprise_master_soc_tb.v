`timescale 1ns / 1ps

module garuda_supreme_enterprise_master_soc_tb;
    reg clk;
    reg rst_n;

    wire [31:0] gpio_pins;
    wire        uart_tx;
    reg         uart_rx;
    wire [5:0]  pwm_out;
    wire        hsync;
    wire        vsync;
    wire [23:0] rgb_out;
    wire [3:0]  master_cpu_status;
    wire        master_tensor_done;
    wire        master_noc_active;
    wire        master_hypervisor_active;
    wire        master_system_ready;

    garuda_supreme_enterprise_master_soc uut (
        .clk(clk),
        .rst_n(rst_n),
        .gpio_pins(gpio_pins),
        .uart_tx(uart_tx),
        .uart_rx(uart_rx),
        .pwm_out(pwm_out),
        .hsync(hsync),
        .vsync(vsync),
        .rgb_out(rgb_out),
        .master_cpu_status(master_cpu_status),
        .master_tensor_done(master_tensor_done),
        .master_noc_active(master_noc_active),
        .master_hypervisor_active(master_hypervisor_active),
        .master_system_ready(master_system_ready)
    );

    always #5 clk = ~clk;

    initial begin
        $display("=========================================================");
        $display(" GARUDA SEMESTA — SUPREME ENTERPRISE MASTER SOC TEST");
        $display("=========================================================");

        clk = 0;
        rst_n = 0;
        uart_rx = 1;

        #20;
        rst_n = 1;

        @(posedge master_tensor_done);
        #50;

        $display("Master CPU Status            = %b", master_cpu_status);
        $display("Master Tensor Core Done      = %b", master_tensor_done);
        $display("Master NoC Router Active     = %b", master_noc_active);
        $display("Master Hypervisor Active     = %b", master_hypervisor_active);
        $display("Master System Ready          = %b", master_system_ready);

        if (master_tensor_done === 1'b1 && master_noc_active === 1'b1 && master_hypervisor_active === 1'b1 && master_system_ready === 1'b1) begin
            $display("PASS: Supreme Enterprise Master SoC verified successfully.");
            $display("\n=========================================================");
            $display(" >>> ALL SUPREME ENTERPRISE MASTER SOC TESTS PASSED <<<");
            $display("=========================================================");
            $finish;
        end else begin
            $display("FAIL: Supreme Enterprise Master SoC Verification Failed!");
            $fatal(1, "SUPREME ENTERPRISE MASTER SOC TEST FAILED");
        end
    end
endmodule
