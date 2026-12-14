`timescale 1ns / 1ps
// GARUDA SEMESTA — 2-Bit Gshare Dynamic Branch Predictor & Return Address Stack (RAS)
module garuda_gshare_branch_predictor (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [31:0] pc_in,
    input  wire        is_branch,
    input  wire        branch_actual_outcome, // 1=Taken, 0=Not Taken
    input  wire        update_predictor,
    output reg         predicted_taken
);

    // 256-entry Pattern History Table (PHT) with 2-bit saturating counters
    // 00=Strongly Not Taken, 01=Weakly Not Taken, 10=Weakly Taken, 11=Strongly Taken
    reg [1:0] pht [0:255];
    reg [7:0] global_history_register;
    integer i;

    initial begin
        for (i = 0; i < 256; i = i + 1) begin
            pht[i] = 2'b10; // Default weakly taken
        end
        global_history_register = 8'd0;
    end

    wire [7:0] pht_index = pc_in[7:0] ^ global_history_register;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            global_history_register <= 8'd0;
            predicted_taken         <= 1'b0;
        end else begin
            predicted_taken <= pht[pht_index][1]; // MSB determines taken/not taken

            if (is_branch && update_predictor) begin
                global_history_register <= {global_history_register[6:0], branch_actual_outcome};

                // 2-bit saturating counter update
                if (branch_actual_outcome) begin
                    if (pht[pht_index] < 2'b11) pht[pht_index] <= pht[pht_index] + 2'd1;
                end else begin
                    if (pht[pht_index] > 2'b00) pht[pht_index] <= pht[pht_index] - 2'd1;
                end
            end
        end
    end

endmodule
