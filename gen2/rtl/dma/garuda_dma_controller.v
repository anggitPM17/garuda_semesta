`timescale 1ns / 1ps
// GARUDA SEMESTA — On-Chip DMA (Direct Memory Access) Controller
module garuda_dma_controller (
    input  wire        clk,
    input  wire        rst_n,

    // MMIO Control Interface from CPU Host
    input  wire [63:0] addr,
    input  wire        valid,
    input  wire        wen,
    input  wire [63:0] wdata,
    output reg         ready,
    output reg  [63:0] rdata,
    output reg         resp_valid,
    output reg         dma_done_irq,

    // Master Memory Bus Interface for DMA Data Transfer
    output reg  [63:0] dma_mem_addr,
    output reg         dma_mem_valid,
    output reg         dma_mem_wen,
    output reg  [63:0] dma_mem_wdata,
    input  wire        dma_mem_ready,
    input  wire [63:0] dma_mem_rdata,
    input  wire        dma_mem_resp_valid
);

    reg [63:0] dma_src;
    reg [63:0] dma_dst;
    reg [63:0] dma_len;
    reg        dma_start;
    reg        dma_busy;
    reg        dma_done;

    reg [63:0] current_src;
    reg [63:0] current_dst;
    reg [63:0] words_transferred;
    reg [63:0] temp_read_data;

    localparam STATE_IDLE = 3'd0;
    localparam STATE_READ = 3'd1;
    localparam STATE_WAIT_R = 3'd2;
    localparam STATE_WRITE = 3'd3;
    localparam STATE_WAIT_W = 3'd4;
    localparam STATE_DONE = 3'd5;

    reg [2:0] state;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            dma_src           <= 64'd0;
            dma_dst           <= 64'd0;
            dma_len           <= 64'd0;
            dma_start         <= 1'b0;
            dma_busy          <= 1'b0;
            dma_done          <= 1'b0;
            dma_done_irq      <= 1'b0;
            ready             <= 1'b1;
            rdata             <= 64'd0;
            resp_valid        <= 1'b0;
            dma_mem_addr      <= 64'd0;
            dma_mem_valid     <= 1'b0;
            dma_mem_wen       <= 1'b0;
            dma_mem_wdata     <= 64'd0;
            state             <= STATE_IDLE;
            current_src       <= 64'd0;
            current_dst       <= 64'd0;
            words_transferred <= 64'd0;
            temp_read_data    <= 64'd0;
        end else begin
            resp_valid   <= 1'b0;
            ready        <= 1'b1;
            dma_done_irq <= 1'b0;
            dma_start    <= 1'b0;

            if (valid && !dma_busy) begin
                resp_valid <= 1'b1;
                if (wen) begin
                    case (addr[5:0])
                        6'h00: dma_src   <= wdata;
                        6'h08: dma_dst   <= wdata;
                        6'h10: dma_len   <= wdata;
                        6'h18: begin
                            dma_start   <= wdata[0];
                            if (wdata[0]) begin
                                dma_busy          <= 1'b1;
                                dma_done          <= 1'b0;
                                current_src       <= dma_src;
                                current_dst       <= dma_dst;
                                words_transferred <= 64'd0;
                                state             <= STATE_READ;
                            end
                        end
                        default: ;
                    endcase
                end else begin
                    case (addr[5:0])
                        6'h00: rdata <= dma_src;
                        6'h08: rdata <= dma_dst;
                        6'h10: rdata <= dma_len;
                        6'h18: rdata <= {63'd0, dma_busy};
                        6'h20: rdata <= {63'd0, dma_done};
                        default: rdata <= 64'd0;
                    endcase
                end
            end

            case (state)
                STATE_IDLE: begin
                    dma_mem_valid <= 1'b0;
                end

                STATE_READ: begin
                    dma_mem_addr  <= current_src;
                    dma_mem_valid <= 1'b1;
                    dma_mem_wen   <= 1'b0;
                    state         <= STATE_WAIT_R;
                end

                STATE_WAIT_R: begin
                    if (dma_mem_resp_valid) begin
                        temp_read_data <= dma_mem_rdata;
                        dma_mem_valid  <= 1'b0;
                        state          <= STATE_WRITE;
                    end
                end

                STATE_WRITE: begin
                    dma_mem_addr  <= current_dst;
                    dma_mem_valid <= 1'b1;
                    dma_mem_wen   <= 1'b1;
                    dma_mem_wdata <= temp_read_data;
                    state         <= STATE_WAIT_W;
                end

                STATE_WAIT_W: begin
                    if (dma_mem_resp_valid || dma_mem_ready) begin
                        dma_mem_valid     <= 1'b0;
                        words_transferred <= words_transferred + 64'd1;
                        current_src       <= current_src + 64'd8;
                        current_dst       <= current_dst + 64'd8;
                        if (words_transferred + 64'd1 >= dma_len) begin
                            state <= STATE_DONE;
                        end else begin
                            state <= STATE_READ;
                        end
                    end
                end

                STATE_DONE: begin
                    dma_busy     <= 1'b0;
                    dma_done     <= 1'b1;
                    dma_done_irq <= 1'b1;
                    state        <= STATE_IDLE;
                end

                default: state <= STATE_IDLE;
            endcase
        end
    end

endmodule
