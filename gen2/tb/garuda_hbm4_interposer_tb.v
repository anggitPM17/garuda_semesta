`timescale 1ns / 1ps

module garuda_hbm4_interposer_tb;
    reg clk;
    reg rst_n;
    reg req_valid;
    reg [31:0] req_addr;
    reg req_wen;
    reg [255:0] wdata_256;
    wire ready;
    wire [255:0] rdata_256;
    wire resp_valid;

    garuda_hbm4_interposer_interface uut (
        .clk(clk), .rst_n(rst_n),
        .hbm4_req_valid(req_valid),
        .hbm4_req_addr(req_addr),
        .hbm4_req_wen(req_wen),
        .hbm4_wdata_256(wdata_256),
        .hbm4_ready(ready),
        .hbm4_rdata_256(rdata_256),
        .hbm4_resp_valid(resp_valid)
    );

    always #5 clk = ~clk;

    initial begin
        $display("=========================================================");
        $display(" GARUDA SEMESTA — HBM4 256-BIT INTERPOSER MEMORY TEST");
        $display("=========================================================");

        clk = 0; rst_n = 0;
        req_valid = 0; req_addr = 0; req_wen = 0; wdata_256 = 0;

        #20;
        rst_n = 1;

        #20;
        req_addr = 32'h00000010;
        req_wen = 1;
        wdata_256 = {4{64'hCAFEBABE_12345678}};
        req_valid = 1;
        @(posedge resp_valid);
        req_valid = 0;

        #20;
        req_addr = 32'h00000010;
        req_wen = 0;
        req_valid = 1;
        @(posedge resp_valid);
        req_valid = 0;

        #10;
        $display("HBM4 256-bit Read Data [63:0] = %h (Expected: CAFEBABE_12345678)", rdata_256[63:0]);
        if (rdata_256[63:0] !== 64'hCAFEBABE_12345678) $fatal(1, "HBM4 Interposer Test Failed");

        $display("\n=========================================================");
        $display(" >>> ALL HBM4 INTERPOSER TESTS PASSED — SUCCESS (PASS) <<<");
        $display("=========================================================");
        $finish;
    end
endmodule
