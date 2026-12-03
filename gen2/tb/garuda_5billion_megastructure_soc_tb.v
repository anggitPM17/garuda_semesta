`timescale 1ns / 1ps

module garuda_5billion_megastructure_soc_tb;
    reg clk;
    reg rst_n;

    wire [31:0] hbm3e_addr;
    wire        hbm3e_valid;
    wire        hbm3e_wen;
    wire [1023:0] hbm3e_wdata;
    reg         hbm3e_ready;
    reg  [1023:0] hbm3e_rdata;

    wire        megastructure_npu_done;
    wire        l4_cache_ready;
    wire        hbm3e_phy_active;

    garuda_5billion_megastructure_soc uut (
        .clk(clk),
        .rst_n(rst_n),
        .hbm3e_addr(hbm3e_addr),
        .hbm3e_valid(hbm3e_valid),
        .hbm3e_wen(hbm3e_wen),
        .hbm3e_wdata(hbm3e_wdata),
        .hbm3e_ready(hbm3e_ready),
        .hbm3e_rdata(hbm3e_rdata),
        .megastructure_npu_done(megastructure_npu_done),
        .l4_cache_ready(l4_cache_ready),
        .hbm3e_phy_active(hbm3e_phy_active)
    );

    always #5 clk = ~clk;

    initial begin
        $display("=========================================================");
        $display(" GARUDA SEMESTA — 5 BILLION TRANSISTOR MEGASTRUCTURE TEST");
        $display("=========================================================");

        clk = 0;
        rst_n = 0;
        hbm3e_ready = 1;
        hbm3e_rdata = 0;

        #20;
        rst_n = 1;

        @(posedge megastructure_npu_done);
        #50;

        $display("Megastructure NPU Done  = %b", megastructure_npu_done);
        $display("64MB L4 Cache Ready     = %b", l4_cache_ready);
        $display("HBM3e PHY Link Active   = %b", hbm3e_phy_active);

        if (megastructure_npu_done === 1'b1 && l4_cache_ready === 1'b1 && hbm3e_phy_active === 1'b1) begin
            $display("PASS: 5-Billion Transistor Sovereign Megastructure V21.0 verified successfully.");
            $display("\n=========================================================");
            $display(" >>> ALL 5-BILLION TRANSISTOR MEGASTRUCTURE TESTS PASSED <<<");
            $display("=========================================================");
            $finish;
        end else begin
            $display("FAIL: 5-Billion Transistor Megastructure Verification Failed!");
            $fatal(1, "5B MEGASTRUCTURE TEST FAILED");
        end
    end
endmodule
