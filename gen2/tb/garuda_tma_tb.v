`timescale 1ns / 1ps

module garuda_tma_tb;
    reg clk;
    reg rst_n;
    reg tma_start;
    reg [63:0] src_addr;
    reg [63:0] dst_addr;
    reg [31:0] size;
    wire tma_busy;
    wire tma_done;

    wire [63:0] rd_addr;
    wire        rd_valid;
    reg  [63:0] rd_data;
    reg         rd_ready;

    wire [63:0] wr_addr;
    wire        wr_valid;
    wire [63:0] wr_data;
    reg         wr_ready;

    garuda_tensor_memory_accelerator uut (
        .clk(clk), .rst_n(rst_n),
        .tma_start(tma_start),
        .global_src_addr(src_addr),
        .local_dst_addr(dst_addr),
        .transfer_size_bytes(size),
        .tma_busy(tma_busy),
        .tma_done(tma_done),
        .mem_rd_addr(rd_addr),
        .mem_rd_valid(rd_valid),
        .mem_rd_data(rd_data),
        .mem_rd_ready(rd_ready),
        .mem_wr_addr(wr_addr),
        .mem_wr_valid(wr_valid),
        .mem_wr_data(wr_data),
        .mem_wr_ready(wr_ready)
    );

    always #5 clk = ~clk;

    initial begin
        $display("=========================================================");
        $display(" GARUDA SEMESTA — TENSOR MEMORY ACCELERATOR (TMA) TEST");
        $display("=========================================================");

        clk = 0; rst_n = 0;
        tma_start = 0; src_addr = 0; dst_addr = 0; size = 0;
        rd_ready = 1; wr_ready = 1; rd_data = 64'hCAFEBABE_12345678;

        #20;
        rst_n = 1;

        #20;
        src_addr = 64'h1000; dst_addr = 64'h2000; size = 32'd32;
        tma_start = 1; #10;
        tma_start = 0;

        @(posedge tma_done);
        #20;

        $display("TMA Asynchronous Transfer Done = %b (Expected: 1)", tma_done);
        if (tma_done !== 1'b1) $fatal(1, "TMA Test Failed");

        $display("\n=========================================================");
        $display(" >>> ALL TMA TESTS PASSED — SUCCESS (PASS) <<<");
        $display("=========================================================");
        $finish;
    end
endmodule
