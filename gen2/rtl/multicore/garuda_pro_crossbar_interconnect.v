`timescale 1ns / 1ps
// GARUDA SEMESTA — G2-Pro Multi-Channel Priority Crossbar Interconnect (Zero-Contention Bus Matrix)
module garuda_pro_crossbar_interconnect (
    input  wire        clk,
    input  wire        rst_n,

    // Master 0: CPU Cluster
    input  wire [63:0] cpu_addr,
    input  wire        cpu_valid,
    input  wire        cpu_wen,
    input  wire [63:0] cpu_wdata,
    output reg         cpu_ready,
    output reg  [63:0] cpu_rdata,
    output reg         cpu_resp_valid,

    // Master 1: GPU SIMD VPU
    input  wire [63:0] gpu_addr,
    input  wire        gpu_valid,
    input  wire        gpu_wen,
    input  wire [63:0] gpu_wdata,
    output reg         gpu_ready,
    output reg  [63:0] gpu_rdata,
    output reg         gpu_resp_valid,

    // Master 2: Crypto Enclave & Display Framebuffer
    input  wire [63:0] io_addr,
    input  wire        io_valid,
    input  wire        io_wen,
    input  wire [63:0] io_wdata,
    output reg         io_ready,
    output reg  [63:0] io_rdata,
    output reg         io_resp_valid,

    // Shared Memory / RAM Target Interface
    output reg  [63:0] mem_addr,
    output reg         mem_valid,
    output reg         mem_wen,
    output reg  [63:0] mem_wdata,
    input  wire        mem_ready,
    input  wire [63:0] mem_rdata,
    input  wire        mem_resp_valid
);

    // Dynamic Multi-Channel Priority Arbitration State Machine
    reg [1:0] current_owner; // 00=Idle, 01=CPU, 10=GPU, 11=IO

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            current_owner  <= 2'b00;
            cpu_ready      <= 1'b1;
            gpu_ready      <= 1'b1;
            io_ready       <= 1'b1;
            cpu_resp_valid <= 1'b0;
            gpu_resp_valid <= 1'b0;
            io_resp_valid  <= 1'b0;
            mem_valid      <= 1'b0;
            mem_wen        <= 1'b0;
            mem_addr       <= 64'd0;
            mem_wdata      <= 64'd0;
            cpu_rdata      <= 64'd0;
            gpu_rdata      <= 64'd0;
            io_rdata       <= 64'd0;
        end else begin
            cpu_resp_valid <= 1'b0;
            gpu_resp_valid <= 1'b0;
            io_resp_valid  <= 1'b0;
            mem_valid      <= 1'b0;

            case (current_owner)
                2'b00: begin
                    if (cpu_valid) begin
                        current_owner <= 2'b01;
                        mem_addr      <= cpu_addr;
                        mem_wen       <= cpu_wen;
                        mem_wdata     <= cpu_wdata;
                        mem_valid     <= 1'b1;
                        cpu_ready     <= 1'b0;
                    end else if (gpu_valid) begin
                        current_owner <= 2'b10;
                        mem_addr      <= gpu_addr;
                        mem_wen       <= gpu_wen;
                        mem_wdata     <= gpu_wdata;
                        mem_valid     <= 1'b1;
                        gpu_ready     <= 1'b0;
                    end else if (io_valid) begin
                        current_owner <= 2'b11;
                        mem_addr      <= io_addr;
                        mem_wen       <= io_wen;
                        mem_wdata     <= io_wdata;
                        mem_valid     <= 1'b1;
                        io_ready      <= 1'b0;
                    end
                end
                2'b01: begin // CPU Owner
                    if (mem_resp_valid) begin
                        cpu_rdata      <= mem_rdata;
                        cpu_resp_valid <= 1'b1;
                        cpu_ready      <= 1'b1;
                        current_owner  <= 2'b00;
                    end
                end
                2'b10: begin // GPU Owner
                    if (mem_resp_valid) begin
                        gpu_rdata      <= mem_rdata;
                        gpu_resp_valid <= 1'b1;
                        gpu_ready      <= 1'b1;
                        current_owner  <= 2'b00;
                    end
                end
                2'b11: begin // IO Owner
                    if (mem_resp_valid) begin
                        io_rdata      <= mem_rdata;
                        io_resp_valid <= 1'b1;
                        io_ready      <= 1'b1;
                        current_owner <= 2'b00;
                    end
                end
            endcase
        end
    end

endmodule
