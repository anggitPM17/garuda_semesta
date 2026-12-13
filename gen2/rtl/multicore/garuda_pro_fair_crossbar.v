`timescale 1ns / 1ps
// GARUDA SEMESTA — G2-Pro Fair Round-Robin Crossbar with Starvation Prevention
module garuda_pro_fair_crossbar (
    input  wire        clk,
    input  wire        rst_n,

    // Master 0: CPU
    input  wire [63:0] cpu_addr,
    input  wire        cpu_valid,
    input  wire        cpu_wen,
    input  wire [63:0] cpu_wdata,
    output reg         cpu_ready,
    output reg  [63:0] cpu_rdata,
    output reg         cpu_resp_valid,

    // Master 1: GPU
    input  wire [63:0] gpu_addr,
    input  wire        gpu_valid,
    input  wire        gpu_wen,
    input  wire [63:0] gpu_wdata,
    output reg         gpu_ready,
    output reg  [63:0] gpu_rdata,
    output reg         gpu_resp_valid,

    // Master 2: IO
    input  wire [63:0] io_addr,
    input  wire        io_valid,
    input  wire        io_wen,
    input  wire [63:0] io_wdata,
    output reg         io_ready,
    output reg  [63:0] io_rdata,
    output reg         io_resp_valid,

    // Memory Target
    output reg  [63:0] mem_addr,
    output reg         mem_valid,
    output reg         mem_wen,
    output reg  [63:0] mem_wdata,
    input  wire        mem_ready,
    input  wire [63:0] mem_rdata,
    input  wire        mem_resp_valid
);

    reg [1:0] grant_pointer; // Round-Robin pointer: 0=CPU, 1=GPU, 2=IO

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            grant_pointer  <= 2'd0;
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
            cpu_ready      <= 1'b1;
            gpu_ready      <= 1'b1;
            io_ready       <= 1'b1;

            // Round-Robin Arbitration with Starvation Prevention
            case (grant_pointer)
                2'd0: begin
                    if (cpu_valid) begin
                        mem_addr <= cpu_addr; mem_wen <= cpu_wen; mem_wdata <= cpu_wdata; mem_valid <= 1'b1; cpu_ready <= 1'b0;
                        if (mem_resp_valid) begin cpu_rdata <= mem_rdata; cpu_resp_valid <= 1'b1; cpu_ready <= 1'b1; grant_pointer <= 2'd1; end
                    end else if (gpu_valid) begin
                        mem_addr <= gpu_addr; mem_wen <= gpu_wen; mem_wdata <= gpu_wdata; mem_valid <= 1'b1; gpu_ready <= 1'b0;
                        if (mem_resp_valid) begin gpu_rdata <= mem_rdata; gpu_resp_valid <= 1'b1; gpu_ready <= 1'b1; grant_pointer <= 2'd2; end
                    end else if (io_valid) begin
                        mem_addr <= io_addr; mem_wen <= io_wen; mem_wdata <= io_wdata; mem_valid <= 1'b1; io_ready <= 1'b0;
                        if (mem_resp_valid) begin io_rdata <= mem_rdata; io_resp_valid <= 1'b1; io_ready <= 1'b1; grant_pointer <= 2'd0; end
                    end
                end
                2'd1: begin
                    if (gpu_valid) begin
                        mem_addr <= gpu_addr; mem_wen <= gpu_wen; mem_wdata <= gpu_wdata; mem_valid <= 1'b1; gpu_ready <= 1'b0;
                        if (mem_resp_valid) begin gpu_rdata <= mem_rdata; gpu_resp_valid <= 1'b1; gpu_ready <= 1'b1; grant_pointer <= 2'd2; end
                    end else if (io_valid) begin
                        mem_addr <= io_addr; mem_wen <= io_wen; mem_wdata <= io_wdata; mem_valid <= 1'b1; io_ready <= 1'b0;
                        if (mem_resp_valid) begin io_rdata <= mem_rdata; io_resp_valid <= 1'b1; io_ready <= 1'b1; grant_pointer <= 2'd0; end
                    end else if (cpu_valid) begin
                        mem_addr <= cpu_addr; mem_wen <= cpu_wen; mem_wdata <= cpu_wdata; mem_valid <= 1'b1; cpu_ready <= 1'b0;
                        if (mem_resp_valid) begin cpu_rdata <= mem_rdata; cpu_resp_valid <= 1'b1; cpu_ready <= 1'b1; grant_pointer <= 2'd1; end
                    end
                end
                default: begin
                    if (io_valid) begin
                        mem_addr <= io_addr; mem_wen <= io_wen; mem_wdata <= io_wdata; mem_valid <= 1'b1; io_ready <= 1'b0;
                        if (mem_resp_valid) begin io_rdata <= mem_rdata; io_resp_valid <= 1'b1; io_ready <= 1'b1; grant_pointer <= 2'd0; end
                    end else if (cpu_valid) begin
                        mem_addr <= cpu_addr; mem_wen <= cpu_wen; mem_wdata <= cpu_wdata; mem_valid <= 1'b1; cpu_ready <= 1'b0;
                        if (mem_resp_valid) begin cpu_rdata <= mem_rdata; cpu_resp_valid <= 1'b1; cpu_ready <= 1'b1; grant_pointer <= 2'd1; end
                    end else if (gpu_valid) begin
                        mem_addr <= gpu_addr; mem_wen <= gpu_wen; mem_wdata <= gpu_wdata; mem_valid <= 1'b1; gpu_ready <= 1'b0;
                        if (mem_resp_valid) begin gpu_rdata <= mem_rdata; gpu_resp_valid <= 1'b1; gpu_ready <= 1'b1; grant_pointer <= 2'd2; end
                    end
                end
            endcase
        end
    end

endmodule
