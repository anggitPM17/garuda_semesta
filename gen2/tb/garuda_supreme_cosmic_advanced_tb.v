`timescale 1ns / 1ps

module garuda_supreme_cosmic_advanced_tb;
    reg clk;
    reg rst_n;

    // Thermal Signals
    reg [7:0] die_temp;
    reg [7:0] thermal_limit;
    wire      throttle_active;
    wire [1:0] freq_divider;

    // MBIST Signals
    reg       mbist_start;
    wire [31:0] mbist_addr;
    wire      mbist_wen;
    wire [63:0] mbist_wdata;
    reg  [63:0] mbist_rdata;
    wire      mbist_fail;
    wire      mbist_done;

    // TLB Shootdown Signals
    reg       tlb_trigger;
    reg [3:0] tlb_bitmap;
    wire [3:0] tlb_ack;

    garuda_thermal_management_engine thermal_uut (
        .clk(clk), .rst_n(rst_n),
        .die_temperature_sensor(die_temp),
        .thermal_limit_threshold(thermal_limit),
        .thermal_throttle_active(throttle_active),
        .clock_frequency_throttle_divider(freq_divider)
    );

    garuda_mbist_controller mbist_uut (
        .clk(clk), .rst_n(rst_n),
        .mbist_start(mbist_start),
        .mbist_address(mbist_addr),
        .mbist_write_en(mbist_wen),
        .mbist_wdata(mbist_wdata),
        .mbist_rdata(mbist_rdata),
        .mbist_fail(mbist_fail),
        .mbist_done(mbist_done)
    );

    garuda_tlb_shootdown_ipi tlb_uut (
        .clk(clk), .rst_n(rst_n),
        .trigger_shootdown_ipi(tlb_trigger),
        .target_core_bitmap(tlb_bitmap),
        .tlb_flush_ack_vector(tlb_ack)
    );

    always #5 clk = ~clk;

    initial begin
        $display("=========================================================");
        $display(" GARUDA SEMESTA — SUPREME COSMIC ADVANCED TEST (DTM, MBIST, TLB)");
        $display("=========================================================");

        clk = 0; rst_n = 0;
        die_temp = 8'd45; thermal_limit = 8'd85;
        mbist_start = 0; mbist_rdata = 0;
        tlb_trigger = 0; tlb_bitmap = 0;

        #20;
        rst_n = 1;

        // Test 1: Thermal Throttling
        #20;
        die_temp = 8'd95; #20;
        $display("Thermal Throttle Active = %b (Expected: 1), Divider = %0d", throttle_active, freq_divider);
        if (throttle_active !== 1'b1) $fatal(1, "Thermal DTM Test Failed");

        // Test 2: MBIST Controller
        #20;
        mbist_start = 1; #10;
        mbist_start = 0;
        @(posedge mbist_done);
        $display("MBIST Done = %b, Fail = %b (Expected: Done=1, Fail=0)", mbist_done, mbist_fail);
        if (mbist_done !== 1'b1 || mbist_fail !== 1'b0) $fatal(1, "MBIST Test Failed");

        // Test 3: TLB Shootdown IPI
        #20;
        @(posedge clk);
        tlb_trigger = 1; tlb_bitmap = 4'b1111; 
        @(posedge clk);
        @(posedge clk);
        tlb_trigger = 0; 
        @(posedge clk);
        $display("TLB Flush ACK Vector = %b (Expected: 1111)", tlb_ack);
        if (tlb_ack !== 4'b1111) $fatal(1, "TLB Shootdown Test Failed");

        $display("\n=========================================================");
        $display(" >>> ALL SUPREME COSMIC ADVANCED TESTS PASSED — SUCCESS (PASS) <<<");
        $display("=========================================================");
        $finish;
    end
endmodule
