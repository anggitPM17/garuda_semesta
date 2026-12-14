`timescale 1ns / 1ps
// GARUDA SEMESTA — In-Cache Compute & L2 Atomic Reductions Engine
module garuda_l2_in_cache_compute (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        atomic_req_valid,
    input  wire [2:0]  atomic_op, // 000=Add, 001=Sub, 010=And, 011=Or
    input  wire [63:0] cache_line_addr,
    input  wire [63:0] operand_val,
    output reg  [63:0] atomic_result_out,
    output reg         atomic_resp_valid
);

    reg [63:0] l2_sram [0:511];
    integer i;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            atomic_resp_valid <= 1'b0;
            atomic_result_out <= 64'd0;
            for (i = 0; i < 512; i = i + 1) begin
                l2_sram[i] <= 64'd0;
            end
        end else begin
            atomic_resp_valid <= 1'b0;
            if (atomic_req_valid) begin
                atomic_resp_valid <= 1'b1;
                case (atomic_op)
                    3'b000: begin // Atomic Add
                        l2_sram[cache_line_addr[8:0]] <= l2_sram[cache_line_addr[8:0]] + operand_val;
                        atomic_result_out <= l2_sram[cache_line_addr[8:0]] + operand_val;
                    end
                    3'b001: begin // Atomic Sub
                        l2_sram[cache_line_addr[8:0]] <= l2_sram[cache_line_addr[8:0]] - operand_val;
                        atomic_result_out <= l2_sram[cache_line_addr[8:0]] - operand_val;
                    end
                    default: begin
                        atomic_result_out <= l2_sram[cache_line_addr[8:0]];
                    end
                endcase
            end
        end
    end

endmodule
