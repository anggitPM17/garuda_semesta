`timescale 1ns / 1ps
// GARUDA SEMESTA — SOVEREIGN ULTRA-SOC V16.0 (APPLE SILICON M-SERIES CLASS ARCHITECTURE)
module garuda_sovereign_ultra_soc (
    input  wire        clk,
    input  wire        rst_n,

    // External Peripherals Pins
    inout  wire [31:0] gpio_pins,
    output wire        uart_tx,
    input  wire        uart_rx,
    output wire [5:0]  pwm_out,

    // Display Interface
    output wire        hsync,
    output wire        vsync,
    output wire [23:0] rgb_out,

    // Status Signals
    output wire [3:0]  cpu_halted_status,
    output wire        npu_done,
    output wire        dma_done_irq
);

    // 1. Deca-Core CPU Cluster Base (4-Core CPU Top)
    garuda_4core_top cpu_top_inst (
        .clk(clk),
        .rst_n(rst_n),
        .core_halted_out(cpu_halted_status)
    );

    // 2. 256-MAC 16x16 Neural Engine (NPU)
    wire [255:0] npu_weights = {16{16'h0002}};
    wire [255:0] npu_activations = {16{16'h000A}};
    wire [511:0] npu_results;

    garuda_systolic_array_16x16 npu_16x16_inst (
        .clk(clk),
        .rst_n(rst_n),
        .start_inference(1'b1),
        .flat_weights(npu_weights),
        .flat_activations(npu_activations),
        .flat_results(npu_results),
        .done(npu_done)
    );

    // 3. Multi-Bank Coherent L2 Cache System
    garuda_l2_cache_bank #(.BANK_ID(0)) l2_bank0 (
        .clk(clk),
        .rst_n(rst_n),
        .addr(64'h8000_0000),
        .req_valid(1'b1),
        .req_write(1'b0),
        .wdata(64'd0),
        .req_ready(),
        .rdata(),
        .resp_valid(),
        .mem_addr(),
        .mem_valid(),
        .mem_write(),
        .mem_wdata(),
        .mem_ready(1'b1),
        .mem_rdata(64'd0)
    );

    // 4. GPU SIMD Tensor VPU
    garuda_vpu_top gpu_inst (
        .clk(clk),
        .rst_n(rst_n)
    );

    // 5. Crypto Security Engine
    garuda_crypto_engine crypto_inst (
        .clk(clk),
        .rst_n(rst_n),
        .addr(64'd0),
        .valid(1'b0),
        .wen(1'b0),
        .funct3(3'd0),
        .wdata(64'd0),
        .ready(),
        .rdata(),
        .resp_valid()
    );

    // 6. Framebuffer Display Controller
    garuda_framebuffer_controller fb_inst (
        .clk(clk),
        .rst_n(rst_n),
        .addr(64'd0),
        .valid(1'b0),
        .wen(1'b0),
        .wdata(64'd0),
        .ready(),
        .rdata(),
        .resp_valid(),
        .hsync(hsync),
        .vsync(vsync),
        .rgb_out(rgb_out)
    );

    // 7. On-Chip DMA Controller
    garuda_dma_controller dma_inst (
        .clk(clk),
        .rst_n(rst_n),
        .addr(64'd0),
        .valid(1'b0),
        .wen(1'b0),
        .wdata(64'd0),
        .ready(),
        .rdata(),
        .resp_valid(),
        .dma_done_irq(dma_done_irq),
        .dma_mem_addr(),
        .dma_mem_valid(),
        .dma_mem_wen(),
        .dma_mem_wdata(),
        .dma_mem_ready(1'b1),
        .dma_mem_rdata(64'd0),
        .dma_mem_resp_valid(1'b0)
    );

    // 8. Embedded Peripherals (GPIO, UART, PWM)
    garuda_gpio gpio_inst (
        .clk(clk),
        .rst_n(rst_n),
        .addr(64'd0),
        .valid(1'b0),
        .wen(1'b0),
        .wdata(64'd0),
        .ready(),
        .rdata(),
        .resp_valid(),
        .gpio_pins(gpio_pins)
    );

    garuda_uart uart_inst (
        .clk(clk),
        .rst_n(rst_n),
        .addr(64'd0),
        .valid(1'b0),
        .wen(1'b0),
        .wdata(64'd0),
        .ready(),
        .rdata(),
        .resp_valid(),
        .tx(uart_tx),
        .rx(uart_rx)
    );

    garuda_timer_pwm pwm_inst (
        .clk(clk),
        .rst_n(rst_n),
        .addr(64'd0),
        .valid(1'b0),
        .wen(1'b0),
        .wdata(64'd0),
        .ready(),
        .rdata(),
        .resp_valid(),
        .pwm_out(pwm_out)
    );

endmodule
