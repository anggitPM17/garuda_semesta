`timescale 1ns / 1ps

module garuda_supreme_enterprise_advanced_tb;
    reg clk;
    reg rst_n;

    // CDC FIFO Signals
    reg        wclk, wrst_n, winc;
    reg [63:0] wdata;
    wire       wfull;
    reg        rclk, rrst_n, rinc;
    wire [63:0] rdata;
    wire       rempty;

    // ECC Signals
    reg [63:0] ecc_data_in;
    wire [71:0] ecc_encoded_out;
    reg [71:0] ecc_encoded_in;
    wire [63:0] ecc_corrected_out;
    wire       ecc_single_corrected;
    wire       ecc_double_detected;

    // TrustZone Signals
    reg        tz_secure;
    reg [63:0] tz_addr;
    reg        tz_write;
    wire       tz_permitted;
    wire       tz_violation;

    garuda_cdc_async_fifo #(.DATA_WIDTH(64), .FIFO_DEPTH(16)) cdc_uut (
        .wclk(wclk), .wrst_n(wrst_n), .winc(winc), .wdata(wdata), .wfull(wfull),
        .rclk(rclk), .rrst_n(rrst_n), .rinc(rinc), .rdata(rdata), .rempty(rempty)
    );

    garuda_ecc_hamming_engine ecc_uut (
        .data_in(ecc_data_in),
        .encoded_data_out(ecc_encoded_out),
        .encoded_data_in(ecc_encoded_in),
        .corrected_data_out(ecc_corrected_out),
        .single_error_corrected(ecc_single_corrected),
        .double_error_detected(ecc_double_detected)
    );

    garuda_trustzone_mpu mpu_uut (
        .clk(clk),
        .rst_n(rst_n),
        .current_privilege_secure(tz_secure),
        .requested_addr(tz_addr),
        .request_write(tz_write),
        .access_permitted(tz_permitted),
        .security_violation_fault(tz_violation)
    );

    always #5 clk = ~clk;
    always #7 wclk = ~wclk;
    always #11 rclk = ~rclk;

    initial begin
        $display("=========================================================");
        $display(" GARUDA SEMESTA — SUPREME ADVANCED FEATURES TEST (CDC, ECC, MPU)");
        $display("=========================================================");

        clk = 0; rst_n = 0;
        wclk = 0; wrst_n = 0; winc = 0; wdata = 0;
        rclk = 0; rrst_n = 0; rinc = 0;
        ecc_data_in = 0; ecc_encoded_in = 0;
        tz_secure = 0; tz_addr = 0; tz_write = 0;

        #20;
        rst_n = 1; wrst_n = 1; rrst_n = 1;

        // Test 1: CDC Async FIFO Write & Read
        #20;
        wdata = 64'hDEADBEEF_CAFEF00D; winc = 1; #14;
        winc = 0; #50;
        rinc = 1; #22;
        rinc = 0; #20;

        $display("CDC Async FIFO Read Data = %h (Expected: DEADBEEF_CAFEF00D)", rdata);
        if (rdata !== 64'hDEADBEEF_CAFEF00D) $fatal(1, "CDC FIFO Test Failed");

        // Test 2: ECC Hamming Engine
        #20;
        ecc_data_in = 64'h123456789ABCDEF0; #10;
        ecc_encoded_in = ecc_encoded_out; #10;
        $display("ECC Corrected Data = %h (Expected: 123456789ABCDEF0)", ecc_corrected_out);
        if (ecc_corrected_out !== 64'h123456789ABCDEF0) $fatal(1, "ECC Test Failed");

        // Test 3: TrustZone MPU Security Violation
        #20;
        tz_secure = 0; tz_addr = 64'h1000; tz_write = 1; #10;
        $display("TrustZone Secure Region Access by Non-Secure (Violation = %b, Expected = 1)", tz_violation);
        if (tz_violation !== 1'b1) $fatal(1, "TrustZone MPU Test Failed");

        $display("\n=========================================================");
        $display(" >>> ALL SUPREME ADVANCED TESTS PASSED — SUCCESS (PASS) <<<");
        $display("=========================================================");
        $finish;
    end
endmodule
