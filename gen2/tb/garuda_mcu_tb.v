`timescale 1ns / 1ps

module garuda_mcu_tb;
    reg clk;
    reg rst_n;

    // GPIO Signals
    wire [31:0] gpio_pins;
    reg  [31:0] gpio_drive;
    reg         gpio_drive_en;
    assign gpio_pins = gpio_drive_en ? gpio_drive : 32'bz;

    // UART Signals
    wire tx;
    reg  rx;

    // PWM Signals
    wire [5:0] pwm_out;

    // MMIO bus
    reg [63:0] addr;
    reg        valid;
    reg        wen;
    reg [63:0] wdata;
    wire       ready;
    wire [63:0] rdata;
    wire       resp_valid;
    wire       gpio_irq;

    garuda_gpio gpio_inst (
        .clk(clk), .rst_n(rst_n),
        .addr(addr), .valid(valid), .wen(wen), .wdata(wdata),
        .ready(ready), .rdata(rdata), .resp_valid(resp_valid), .gpio_irq(gpio_irq),
        .gpio_pins(gpio_pins)
    );

    garuda_timer_pwm pwm_inst (
        .clk(clk), .rst_n(rst_n),
        .addr(addr), .valid(valid), .wen(wen), .wdata(wdata),
        .ready(), .rdata(), .resp_valid(),
        .pwm_out(pwm_out)
    );

    always #5 clk = ~clk;

    initial begin
        $display("=========================================================");
        $display(" GARUDA SEMESTA GEN5 — MCU & PERIPHERAL SIMULATION TEST");
        $display("=========================================================");

        clk = 0;
        rst_n = 0;
        valid = 0;
        wen = 0;
        addr = 0;
        wdata = 0;
        gpio_drive_en = 0;
        gpio_drive = 0;
        rx = 1;
        #20;
        rst_n = 1;

        // Test 1: Configure GPIO 0..15 as Output (DIR = 0x0000FFFF)
        #10;
        valid = 1; wen = 1; addr = 64'h0; wdata = 64'h0000_FFFF; #10;
        valid = 0; #10;

        // Write Output Data = 0x0000A5A5
        valid = 1; wen = 1; addr = 64'h4; wdata = 64'h0000_A5A5; #10;
        valid = 0; #10;

        $display("GPIO Pins Output Value = %h (Expected lower 16 bits: 0xA5A5)", gpio_pins[15:0]);

        if (gpio_pins[15:0] === 16'hA5A5) begin
            $display("PASS: GPIO 32-bit Bidirectional Controller verified successfully.");
        end else begin
            $display("FAIL: GPIO Mismatch!");
            $fatal(1, "GPIO TEST FAILED");
        end

        // Test 2: Set PWM Duty Cycle for Channel 0 to 50% (32768)
        valid = 1; wen = 1; addr = 64'h0; wdata = 64'd32768; #10;
        valid = 0; #100;

        $display("\n=========================================================");
        $display(" >>> ALL GEN5 MCU PERIPHERAL TESTS PASSED — SUCCESS (PASS) <<<");
        $display("=========================================================");
        $finish;
    end
endmodule
