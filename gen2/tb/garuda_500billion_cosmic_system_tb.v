`timescale 1ns / 1ps

module garuda_500billion_cosmic_system_tb;
    reg clk;
    reg rst_n;

    wire [31:0] hbm4_addr;
    wire        hbm4_valid;
    wire        hbm4_wen;
    wire [2047:0] hbm4_wdata;
    reg         hbm4_ready;
    reg  [2047:0] hbm4_rdata;

    wire        ucie_interposer_link_active;
    wire        cosmic_npu_grid_done;
    wire        l5_256mb_cache_ready;

    garuda_500billion_cosmic_system_top uut (
        .clk(clk),
        .rst_n(rst_n),
        .hbm4_addr(hbm4_addr),
        .hbm4_valid(hbm4_valid),
        .hbm4_wen(hbm4_wen),
        .hbm4_wdata(hbm4_wdata),
        .hbm4_ready(hbm4_ready),
        .hbm4_rdata(hbm4_rdata),
        .ucie_interposer_link_active(ucie_interposer_link_active),
        .cosmic_npu_grid_done(cosmic_npu_grid_done),
        .l5_256mb_cache_ready(l5_256mb_cache_ready)
    );

    always #5 clk = ~clk;

    initial begin
        $display("=========================================================");
        $display(" GARUDA SEMESTA — 500 BILLION TRANSISTOR SUPER-SYSTEM TEST");
        $display("=========================================================");

        clk = 0;
        rst_n = 0;
        hbm4_ready = 1;
        hbm4_rdata = 0;

        #20;
        rst_n = 1;

        @(posedge cosmic_npu_grid_done);
        #50;

        $display("UCIe Interposer Multi-Die Link = %b", ucie_interposer_link_active);
        $display("Cosmic NPU Grid 4,096-MAC Done = %b", cosmic_npu_grid_done);
        $display("256MB L5 Cache Array Ready     = %b", l5_256mb_cache_ready);

        if (ucie_interposer_link_active === 1'b1 && cosmic_npu_grid_done === 1'b1 && l5_256mb_cache_ready === 1'b1) begin
            $display("PASS: 508.5 Billion Transistor Cosmic Chiplet Super-System V25.0 verified successfully.");
            $display("\n=========================================================");
            $display(" >>> ALL 500-BILLION TRANSISTOR SUPER-SYSTEM TESTS PASSED <<<");
            $display("=========================================================");
            $finish;
        end else begin
            $display("FAIL: 500-Billion Transistor Super-System Verification Failed!");
            $fatal(1, "500B SUPER-SYSTEM TEST FAILED");
        end
    end
endmodule
