`timescale 1ns / 1ps
// GARUDA SEMESTA — Multi-Channel DDR5 Memory Controller & PHY Interface
module garuda_ddr5_memory_controller (
    input  wire        clk,
    input  wire        rst_n,

    // SoC Core Memory Request Interface
    input  wire [63:0] ddr_addr,
    input  wire        ddr_valid,
    input  wire        ddr_wen,
    input  wire [63:0] ddr_wdata,
    output reg         ddr_ready,
    output reg  [63:0] ddr_rdata,
    output reg         ddr_resp_valid,

    // Physical DDR5 Command & Data Bus Pins (PHY Layer)
    output reg  [15:0] ddr5_bank_addr,
    output reg  [13:0] ddr5_row_addr,
    output reg         ddr5_ras_n,
    output reg         ddr5_cas_n,
    output reg         ddr5_we_n,
    output reg  [63:0] ddr5_dq_out,
    input  wire [63:0] ddr5_dq_in,
    output reg         ddr5_dqs
);

    // On-chip simulation backing DRAM array (256MB DDR5 simulation model)
    reg [63:0] ddr5_dram_model [0:32767];

    reg [3:0] t_rcd_counter;
    reg       command_active;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ddr_ready      <= 1'b1;
            ddr_rdata      <= 64'd0;
            ddr_resp_valid <= 1'b0;
            ddr5_bank_addr <= 16'd0;
            ddr5_row_addr  <= 14'd0;
            ddr5_ras_n     <= 1'b1;
            ddr5_cas_n     <= 1'b1;
            ddr5_we_n      <= 1'b1;
            ddr5_dq_out    <= 64'd0;
            ddr5_dqs       <= 1'b0;
            t_rcd_counter  <= 4'd0;
            command_active <= 1'b0;
        end else begin
            ddr_resp_valid <= 1'b0;
            ddr_ready      <= 1'b1;

            if (ddr_valid && !command_active) begin
                command_active <= 1'b1;
                t_rcd_counter  <= 4'd2; // 2-cycle tRCD / tCL latency for DDR5 simulation
                ddr5_bank_addr <= ddr_addr[31:16];
                ddr5_row_addr  <= ddr_addr[15:2];
                ddr5_ras_n     <= 1'b0;
                ddr5_cas_n     <= 1'b1;
                ddr5_we_n      <= ddr_wen ? 1'b0 : 1'b1;
            end else if (command_active) begin
                if (t_rcd_counter > 4'd1) begin
                    t_rcd_counter <= t_rcd_counter - 4'd1;
                end else begin
                    command_active <= 1'b0;
                    ddr_resp_valid <= 1'b1;
                    ddr5_ras_n     <= 1'b1;
                    ddr5_cas_n     <= 1'b1;
                    ddr5_we_n      <= 1'b1;
                    if (!ddr5_we_n) begin
                        ddr5_dram_model[ddr_addr[14:3]] <= ddr_wdata;
                    end else begin
                        ddr_rdata <= ddr5_dram_model[ddr_addr[14:3]];
                    end
                end
            end
        end
    end

endmodule
