`timescale 1ns / 1ps

module garuda_supreme_cosmic_hyper_tb;
    reg clk;
    reg rst_n;

    // In-Cache Compute Signals
    reg        atomic_valid;
    reg [2:0]  atomic_op;
    reg [63:0] atomic_addr;
    reg [63:0] atomic_val;
    wire [63:0] atomic_res;
    wire       atomic_resp;

    // NVLink Signals
    reg [63:0] n0_addr, n1_addr, n2_addr, n3_addr;
    reg        n0_val, n1_val, n2_val, n3_val;
    reg        n0_wen, n1_wen, n2_wen, n3_wen;
    reg [63:0] n0_wdata, n1_wdata, n2_wdata, n3_wdata;
    wire [63:0] n0_rdata, n1_rdata, n2_rdata, n3_rdata;
    wire       n0_resp, n1_resp, n2_resp, n3_resp;

    garuda_l2_in_cache_compute cache_compute_uut (
        .clk(clk), .rst_n(rst_n),
        .atomic_req_valid(atomic_valid),
        .atomic_op(atomic_op),
        .cache_line_addr(atomic_addr),
        .operand_val(atomic_val),
        .atomic_result_out(atomic_res),
        .atomic_resp_valid(atomic_resp)
    );

    garuda_nvlink_switch_fabric #(.NUM_NODES(4)) nvlink_uut (
        .clk(clk), .rst_n(rst_n),
        .node0_addr(n0_addr), .node0_valid(n0_val), .node0_wen(n0_wen), .node0_wdata(n0_wdata), .node0_rdata(n0_rdata), .node0_resp(n0_resp),
        .node1_addr(n1_addr), .node1_valid(n1_val), .node1_wen(n1_wen), .node1_wdata(n1_wdata), .node1_rdata(n1_rdata), .node1_resp(n1_resp),
        .node2_addr(n2_addr), .node2_valid(n2_val), .node2_wen(n2_wen), .node2_wdata(n2_wdata), .node2_rdata(n2_rdata), .node2_resp(n2_resp),
        .node3_addr(n3_addr), .node3_valid(n3_val), .node3_wen(n3_wen), .node3_wdata(n3_wdata), .node3_rdata(n3_rdata), .node3_resp(n3_resp)
    );

    always #5 clk = ~clk;

    initial begin
        $display("=========================================================");
        $display(" GARUDA SEMESTA — HYPER SUPREME TEST (In-Cache ALU & NVLink)");
        $display("=========================================================");

        clk = 0; rst_n = 0;
        atomic_valid = 0; atomic_op = 0; atomic_addr = 0; atomic_val = 0;
        n0_addr = 0; n0_val = 0; n0_wen = 0; n0_wdata = 0;
        n1_addr = 0; n1_val = 0; n1_wen = 0; n1_wdata = 0;
        n2_addr = 0; n2_val = 0; n2_wen = 0; n2_wdata = 0;
        n3_addr = 0; n3_val = 0; n3_wen = 0; n3_wdata = 0;

        #20;
        rst_n = 1;

        // Test 1: In-Cache Atomic Add
        #20;
        atomic_addr = 64'h10; atomic_val = 64'd100; atomic_op = 3'b000; atomic_valid = 1; #10;
        atomic_valid = 0; #20;

        atomic_addr = 64'h10; atomic_val = 64'd50; atomic_op = 3'b000; atomic_valid = 1; #10;
        atomic_valid = 0; #20;

        $display("In-Cache Atomic Result = %0d (Expected: 150)", atomic_res);
        if (atomic_res !== 64'd150) $fatal(1, "In-Cache Compute Test Failed");

        // Test 2: NVLink Switch Fabric Coherent Write & Read across Nodes
        #20;
        n0_addr = 64'h20; n0_wdata = 64'hCAFEBABE_99999999; n0_wen = 1; n0_val = 1; #10;
        n0_val = 0; #20;

        #20;
        n0_addr = 64'h20; n0_wen = 0; n0_val = 1; #10;
        n0_val = 0; #20;

        $display("NVLink Node 0 Read Data = %h (Expected: CAFEBABE_99999999)", n0_rdata);
        if (n0_rdata !== 64'hCAFEBABE_99999999) $fatal(1, "NVLink Coherency Test Failed");

        $display("\n=========================================================");
        $display(" >>> ALL HYPER SUPREME TESTS PASSED — SUCCESS (PASS) <<<");
        $display("=========================================================");
        $finish;
    end
endmodule
