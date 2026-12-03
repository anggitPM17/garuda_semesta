`timescale 1ns / 1ps
// GARUDA SEMESTA — RISC-V Type-2 Hypervisor Extension (H-Extension & VS/HS Modes)
module garuda_hypervisor_extension (
    input  wire        clk,
    input  wire        rst_n,

    // Privilege Mode Control (00=U, 01=S, 10=H, 11=M)
    input  wire        is_hypervisor_instr,
    input  wire [63:0] hstatus_in,
    output reg  [63:0] hstatus_out,
    output reg         virtualization_mode_active,

    // Nested Guest Page Table Translation Pointer (hgatp)
    input  wire [63:0] hgatp_in,
    output reg  [63:0] hgatp_out,
    output reg         guest_page_fault
);

    reg [63:0] hstatus_reg;
    reg [63:0] hgatp_reg;
    reg        v_mode;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            hstatus_reg                <= 64'd0;
            hgatp_reg                  <= 64'd0;
            v_mode                     <= 1'b0;
            hstatus_out                <= 64'd0;
            hgatp_out                  <= 64'd0;
            virtualization_mode_active <= 1'b0;
            guest_page_fault           <= 1'b0;
        end else begin
            guest_page_fault <= 1'b0;

            if (is_hypervisor_instr) begin
                hstatus_reg <= hstatus_in;
                hgatp_reg   <= hgatp_in;
                v_mode      <= hstatus_in[7]; // V-bit in hstatus determines guest virtualization mode
            end

            hstatus_out                <= hstatus_reg;
            hgatp_out                  <= hgatp_reg;
            virtualization_mode_active <= v_mode;
        end
    end

endmodule
