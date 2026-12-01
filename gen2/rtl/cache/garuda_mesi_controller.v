`timescale 1ns / 1ps
// GARUDA SEMESTA — Hardware MESI Cache Coherency Controller (Modified, Exclusive, Shared, Invalid)
module garuda_mesi_controller (
    input  wire        clk,
    input  wire        rst_n,

    // CPU / Core Request Interface
    input  wire        cpu_read,
    input  wire        cpu_write,
    input  wire [31:0] cache_line_addr,
    output reg  [1:0]  mesi_state_out, // 00=Invalid, 01=Shared, 10=Exclusive, 11=Modified
    output reg         hit,
    output reg         miss,

    // Bus Snooping Interface for Multicore Coherency
    input  wire        snoop_bus_rd,   // Another core is reading this line
    input  wire        snoop_bus_rdx,  // Another core is writing/invalidating this line
    output reg         snoop_invalidate_out
);

    localparam STATE_INVALID   = 2'b00;
    localparam STATE_SHARED    = 2'b01;
    localparam STATE_EXCLUSIVE = 2'b10;
    localparam STATE_MODIFIED  = 2'b11;

    reg [1:0] current_state;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            current_state        <= STATE_INVALID;
            mesi_state_out       <= STATE_INVALID;
            hit                  <= 1'b0;
            miss                 <= 1'b1;
            snoop_invalidate_out <= 1'b0;
        end else begin
            hit                  <= 1'b0;
            miss                 <= 1'b0;
            snoop_invalidate_out <= 1'b0;

            // Bus snoop handling from other cores
            if (snoop_bus_rdx || snoop_bus_rd) begin
                if (current_state == STATE_MODIFIED || current_state == STATE_EXCLUSIVE) begin
                    current_state        <= STATE_SHARED;
                    snoop_invalidate_out <= 1'b1;
                end else if (current_state == STATE_SHARED && snoop_bus_rdx) begin
                    current_state        <= STATE_INVALID;
                    snoop_invalidate_out <= 1'b1;
                end
            end

            // CPU local request handling
            if (cpu_read) begin
                case (current_state)
                    STATE_INVALID: begin
                        miss          <= 1'b1;
                        current_state <= STATE_EXCLUSIVE; // Fetch from memory -> Exclusive
                    end
                    STATE_SHARED, STATE_EXCLUSIVE, STATE_MODIFIED: begin
                        hit <= 1'b1;
                    end
                    default: current_state <= STATE_INVALID;
                endcase
            end else if (cpu_write) begin
                case (current_state)
                    STATE_INVALID, STATE_SHARED: begin
                        miss          <= 1'b1;
                        current_state <= STATE_MODIFIED; // Write miss / invalidation -> Modified
                    end
                    STATE_EXCLUSIVE, STATE_MODIFIED: begin
                        hit           <= 1'b1;
                        current_state <= STATE_MODIFIED; // Write hit -> Modified
                    end
                    default: current_state <= STATE_INVALID;
                endcase
            end

            mesi_state_out <= current_state;
        end
    end

endmodule
