`timescale 1ns / 1ps

module garuda_g2_pro_soc_tb;
    reg clk;
    reg rst_n;

    wire        hsync;
    wire        vsync;
    wire [23:0] rgb_out;
    wire [3:0]  g2_pro_cpu_status;
    wire        g2_pro_ready;

    garuda_g2_pro_heterogeneous_soc uut (
        .clk(clk),
        .rst_n(rst_n),
        .hsync(hsync),
        .vsync(vsync),
        .rgb_out(rgb_out),
        .g2_pro_cpu_status(g2_pro_cpu_status),
        .g2_pro_ready(g2_pro_ready)
    );

    always #5 clk = ~clk;

    initial begin
        $display("=========================================================");
        $display(" GARUDA SEMESTA — G2-PRO ENTERPRISE SOC TEST");
        $display("=========================================================");

        clk = 0;
        rst_n = 0;
        #20;
        rst_n = 1;

        #100;
        $display("G2-Pro CPU Status = %b", g2_pro_cpu_status);
        $display("G2-Pro Ready      = %b", g2_pro_ready);
        $display("Display Sync      = HSYNC:%b VSYNC:%b", hsync, vsync);

        if (g2_pro_ready === 1'b1 && hsync === 1'b1 && vsync === 1'b1) begin
            $display("PASS: G2-Pro Enterprise Heterogeneous Super-SoC verified successfully.");
            $display("\n=========================================================");
            $display(" >>> ALL G2-PRO SOC TESTS PASSED — SUCCESS <<<");
            $display("=========================================================");
            $finish;
        end else begin
            $display("FAIL: G2-Pro SoC Verification Failed!");
            $fatal(1, "G2-PRO SOC TEST FAILED");
        end
    end
endmodule
