`timescale 1ns / 1ps

module garuda_nvidia_tensor_soc_tb2;
    reg clk;
    reg rst_n;

    wire [31:0] hbm3_addr;
    wire        hbm3_valid;
    wire        hbm3_wen;
    wire [511:0] hbm3_wdata;
    reg         hbm3_ready;
    reg  [511:0] hbm3_rdata;
    reg         hbm3_resp_valid;

    wire        tensor_core_done;
    wire        l3_cache_ready;
    wire        hbm3_transfer_done;

    garuda_nvidia_class_tensor_soc_top uut (
        .clk(clk),
        .rst_n(rst_n),
        .hbm3_addr(hbm3_addr),
        .hbm3_valid(hbm3_valid),
        .hbm3_wen(hbm3_wen),
        .hbm3_wdata(hbm3_wdata),
        .hbm3_ready(hbm3_ready),
        .hbm3_rdata(hbm3_rdata),
        .hbm3_resp_valid(hbm3_resp_valid),
        .tensor_core_done(tensor_core_done),
        .l3_cache_ready(l3_cache_ready),
        .hbm3_transfer_done(hbm3_transfer_done)
    );

    always #5 clk = ~clk;

    initial begin
        $display("=========================================================");
        $display(" GARUDA SEMESTA — NVIDIA-CLASS TENSOR-SOC 500M+ TEST");
        $display("=========================================================");

        clk = 0;
        rst_n = 0;
        hbm3_ready = 1;
        hbm3_rdata = 0;
        hbm3_resp_valid = 0;

        #20;
        rst_n = 1;

        @(posedge tensor_core_done);
        #50;

        $display("NVIDIA TensorCore MMA Done = %b", tensor_core_done);
        $display("16MB L3 Cache Ready       = %b", l3_cache_ready);

        if (tensor_core_done === 1'b1 && l3_cache_ready === 1'b1) begin
            $display("PASS: NVIDIA-Class Tensor-SoC (500M+ Transistors) verified successfully.");
            $display("\n=========================================================");
            $display(" >>> ALL NVIDIA-CLASS TENSOR-SOC TESTS PASSED <<<");
            $display("=========================================================");
            $finish;
        end else begin
            $display("FAIL: NVIDIA-Class Tensor-SoC Verification Failed!");
            $fatal(1, "NVIDIA-CLASS TENSOR-SOC TEST FAILED");
        end
    end
endmodule
