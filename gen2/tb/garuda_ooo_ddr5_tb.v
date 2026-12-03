`timescale 1ns / 1ps

module garuda_ooo_ddr5_tb;
    reg clk;
    reg rst_n;

    // ROB Signals
    reg        alloc_valid;
    reg [31:0] alloc_instruction;
    reg [4:0]  alloc_dest_reg;
    wire [$clog2(32)-1:0] alloc_rob_tag;
    wire       rob_full;
    reg        wb_valid;
    reg [$clog2(32)-1:0] wb_rob_tag;
    reg [63:0] wb_result;
    reg        wb_exception;
    wire       commit_valid;
    wire [4:0] commit_dest_reg;
    wire [63:0] commit_result;
    wire       commit_exception;

    // DDR5 Signals
    reg [63:0] ddr_addr;
    reg        ddr_valid;
    reg        ddr_wen;
    reg [63:0] ddr_wdata;
    wire       ddr_ready;
    wire [63:0] ddr_rdata;
    wire       ddr_resp_valid;

    rv64i_reorder_buffer #(.ROB_SIZE(32)) rob_uut (
        .clk(clk),
        .rst_n(rst_n),
        .alloc_valid(alloc_valid),
        .alloc_instruction(alloc_instruction),
        .alloc_dest_reg(alloc_dest_reg),
        .alloc_rob_tag(alloc_rob_tag),
        .rob_full(rob_full),
        .wb_valid(wb_valid),
        .wb_rob_tag(wb_rob_tag),
        .wb_result(wb_result),
        .wb_exception(wb_exception),
        .commit_valid(commit_valid),
        .commit_dest_reg(commit_dest_reg),
        .commit_result(commit_result),
        .commit_exception(commit_exception)
    );

    garuda_ddr5_memory_controller ddr5_uut (
        .clk(clk),
        .rst_n(rst_n),
        .ddr_addr(ddr_addr),
        .ddr_valid(ddr_valid),
        .ddr_wen(ddr_wen),
        .ddr_wdata(ddr_wdata),
        .ddr_ready(ddr_ready),
        .ddr_rdata(ddr_rdata),
        .ddr_resp_valid(ddr_resp_valid),
        .ddr5_bank_addr(),
        .ddr5_row_addr(),
        .ddr5_ras_n(),
        .ddr5_cas_n(),
        .ddr5_we_n(),
        .ddr5_dq_out(),
        .ddr5_dq_in(64'd0),
        .ddr5_dqs()
    );

    always #5 clk = ~clk;

    initial begin
        $display("=========================================================");
        $display(" GARUDA SEMESTA — OOO EXECUTION & DDR5 PHY SIMULATION TEST");
        $display("=========================================================");

        clk = 0;
        rst_n = 0;
        alloc_valid = 0;
        wb_valid = 0;
        ddr_valid = 0;
        #20;
        rst_n = 1;

        // Test 1: ROB Allocate & Commit
        #10;
        alloc_valid = 1; alloc_instruction = 32'h00500093; alloc_dest_reg = 5'd1; #10;
        alloc_valid = 0;

        // Simulate out-of-order writeback
        #20;
        wb_valid = 1; wb_rob_tag = 0; wb_result = 64'h42; wb_exception = 0; #10;
        wb_valid = 0;

        @(posedge commit_valid);
        $display("ROB In-Order Commit Verified: Reg x%0d = %0d (Expected: 42)", commit_dest_reg, commit_result);
        if (commit_result !== 64'h42) $fatal(1, "ROB Commit Failed");

        // Test 2: DDR5 Memory Controller Write & Read
        #20;
        ddr_valid = 1; ddr_wen = 1; ddr_addr = 64'h100; ddr_wdata = 64'hCAFEBABE_12345678; #10;
        ddr_valid = 0;
        @(posedge ddr_resp_valid);

        #20;
        ddr_valid = 1; ddr_wen = 0; ddr_addr = 64'h100; #10;
        ddr_valid = 0;
        @(posedge ddr_resp_valid);

        $display("DDR5 Read Data = %h (Expected: CAFEBABE_12345678)", ddr_rdata);
        if (ddr_rdata !== 64'hCAFEBABE_12345678) $fatal(1, "DDR5 Read Failed");

        $display("\n=========================================================");
        $display(" >>> ALL OOO & DDR5 PHY TESTS PASSED — SUCCESS (PASS) <<<");
        $display("=========================================================");
        $finish;
    end
endmodule
