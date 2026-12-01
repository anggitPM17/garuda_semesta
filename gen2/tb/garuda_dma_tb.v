`timescale 1ns / 1ps

module garuda_dma_tb;
    reg clk;
    reg rst_n;

    reg [63:0] addr;
    reg        valid;
    reg        wen;
    reg [63:0] wdata;
    wire       ready;
    wire [63:0] rdata;
    wire       resp_valid;
    wire       dma_done_irq;

    wire [63:0] dma_mem_addr;
    wire        dma_mem_valid;
    wire        dma_mem_wen;
    wire [63:0] dma_mem_wdata;
    reg         dma_mem_ready;
    reg  [63:0] dma_mem_rdata;
    reg         dma_mem_resp_valid;

    reg [63:0] sim_mem [0:1023];

    garuda_dma_controller uut (
        .clk(clk),
        .rst_n(rst_n),
        .addr(addr),
        .valid(valid),
        .wen(wen),
        .wdata(wdata),
        .ready(ready),
        .rdata(rdata),
        .resp_valid(resp_valid),
        .dma_done_irq(dma_done_irq),
        .dma_mem_addr(dma_mem_addr),
        .dma_mem_valid(dma_mem_valid),
        .dma_mem_wen(dma_mem_wen),
        .dma_mem_wdata(dma_mem_wdata),
        .dma_mem_ready(dma_mem_ready),
        .dma_mem_rdata(dma_mem_rdata),
        .dma_mem_resp_valid(dma_mem_resp_valid)
    );

    always #5 clk = ~clk;

    // Memory responder
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            dma_mem_ready      <= 1'b1;
            dma_mem_resp_valid <= 1'b0;
            dma_mem_rdata      <= 64'd0;
        end else begin
            dma_mem_resp_valid <= 1'b0;
            if (dma_mem_valid) begin
                dma_mem_resp_valid <= 1'b1;
                if (dma_mem_wen) begin
                    sim_mem[dma_mem_addr[11:3]] <= dma_mem_wdata;
                end else begin
                    dma_mem_rdata <= sim_mem[dma_mem_addr[11:3]];
                end
            end
        end
    end

    initial begin
        $display("=========================================================");
        $display(" GARUDA SEMESTA — ON-CHIP DMA CONTROLLER SIMULATION TEST");
        $display("=========================================================");

        clk = 0;
        rst_n = 0;
        valid = 0;
        wen = 0;
        addr = 0;
        wdata = 0;

        sim_mem[10] = 64'hDEADBEEF_CAFEF00D;
        sim_mem[11] = 64'h12345678_9ABCDEF0;

        #20;
        rst_n = 1;

        #10;
        valid = 1; wen = 1; addr = 64'h00; wdata = 64'd80;  #10;
        valid = 1; wen = 1; addr = 64'h08; wdata = 64'd160; #10;
        valid = 1; wen = 1; addr = 64'h10; wdata = 64'd2;   #10;
        valid = 1; wen = 1; addr = 64'h18; wdata = 64'd1;   #10;
        valid = 0;

        @(posedge dma_done_irq);
        #20;

        $display("DMA Transfer Completed!");
        $display("Destination Mem[20] = %h (Expected: DEADBEEF_CAFEF00D)", sim_mem[20]);
        $display("Destination Mem[21] = %h (Expected: 12345678_9ABCDEF0)", sim_mem[21]);

        if (sim_mem[20] === 64'hDEADBEEF_CAFEF00D && sim_mem[21] === 64'h12345678_9ABCDEF0) begin
            $display("PASS: On-Chip DMA Controller memory transfer verified successfully.");
            $display("\n=========================================================");
            $display(" >>> ALL ON-CHIP DMA TESTS PASSED — SUCCESS (PASS) <<<");
            $display("=========================================================");
            $finish;
        end else begin
            $display("FAIL: DMA Data Mismatch!");
            $fatal(1, "DMA TEST FAILED");
        end
    end
endmodule
