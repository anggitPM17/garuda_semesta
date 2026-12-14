`timescale 1ns / 1ps

module garuda_stream_prefetcher_tb;
    reg clk;
    reg rst_n;
    reg [63:0] current_addr;
    reg valid;
    wire [63:0] prefetch_addr;
    wire prefetch_valid;

    garuda_stream_prefetcher uut (
        .clk(clk),
        .rst_n(rst_n),
        .current_access_addr(current_addr),
        .access_valid(valid),
        .prefetch_addr_out(prefetch_addr),
        .prefetch_valid_out(prefetch_valid)
    );

    always #5 clk = ~clk;

    initial begin
        $display("=========================================================");
        $display(" GARUDA SEMESTA — STREAM PREFETCHER TEST");
        $display("=========================================================");

        clk = 0; rst_n = 0; current_addr = 0; valid = 0;
        #20;
        rst_n = 1;

        #10;
        current_addr = 64'h1000; valid = 1; #10;
        valid = 0; #20;

        $display("Prefetch Address = %h (Expected: 1040)", prefetch_addr);
        if (prefetch_addr !== 64'h1040) $fatal(1, "Stream Prefetcher Test Failed");

        $display("\n=========================================================");
        $display(" >>> ALL STREAM PREFETCHER TESTS PASSED — SUCCESS <<<");
        $display("=========================================================");
        $finish;
    end
endmodule
