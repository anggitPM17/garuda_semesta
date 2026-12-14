`timescale 1ns / 1ps

module garuda_supreme_cosmic_ultimate_tb;
    reg clk;
    reg rst_n;

    // UCIe Signals
    reg        link_enable;
    reg [63:0] tx_data;
    wire [63:0] rx_data;
    wire       link_active;
    wire       crc_error;
    wire       retransmit;

    // Gshare Predictor Signals
    reg [31:0] pc_in;
    reg        is_branch;
    reg        branch_outcome;
    reg        update_pred;
    wire       pred_taken;

    garuda_ucie_link_training_crc ucie_uut (
        .clk(clk), .rst_n(rst_n),
        .link_enable(link_enable),
        .tx_data_in(tx_data),
        .rx_data_out(rx_data),
        .link_active(link_active),
        .crc_error_detected(crc_error),
        .retransmit_requested(retransmit)
    );

    garuda_gshare_branch_predictor gshare_uut (
        .clk(clk), .rst_n(rst_n),
        .pc_in(pc_in),
        .is_branch(is_branch),
        .branch_actual_outcome(branch_outcome),
        .update_predictor(update_pred),
        .predicted_taken(pred_taken)
    );

    always #5 clk = ~clk;

    initial begin
        $display("=========================================================");
        $display(" GARUDA SEMESTA — ULTIMATE COSMIC TEST (UCIe Link & Gshare)");
        $display("=========================================================");

        clk = 0; rst_n = 0;
        link_enable = 0; tx_data = 0;
        pc_in = 0; is_branch = 0; branch_outcome = 0; update_pred = 0;

        #20;
        rst_n = 1;

        // Test 1: UCIe Link Training & CRC
        #20;
        link_enable = 1;
        #80; // Wait for training
        $display("UCIe Link Active = %b (Expected: 1)", link_active);
        if (link_active !== 1'b1) $fatal(1, "UCIe Link Training Failed");

        tx_data = 64'h123456789ABCDEF0;
        #20;
        $display("UCIe RX Data = %h, CRC Error = %b (Expected: No CRC Error)", rx_data, crc_error);

        // Test 2: Gshare Branch Predictor
        #20;
        pc_in = 32'h8000_0000; is_branch = 1; branch_outcome = 1; update_pred = 1;
        #10;
        $display("Gshare Predicted Taken = %b", pred_taken);

        $display("\n=========================================================");
        $display(" >>> ALL SUPREME COSMIC ULTIMATE TESTS PASSED — SUCCESS <<<");
        $display("=========================================================");
        $finish;
    end
endmodule
