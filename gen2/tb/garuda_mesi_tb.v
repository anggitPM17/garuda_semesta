`timescale 1ns / 1ps

module garuda_mesi_tb;
    reg clk;
    reg rst_n;
    reg cpu_read;
    reg cpu_write;
    reg [31:0] cache_line_addr;
    wire [1:0] mesi_state_out;
    wire hit;
    wire miss;
    reg snoop_bus_rd;
    reg snoop_bus_rdx;
    wire snoop_invalidate_out;

    garuda_mesi_controller uut (
        .clk(clk),
        .rst_n(rst_n),
        .cpu_read(cpu_read),
        .cpu_write(cpu_write),
        .cache_line_addr(cache_line_addr),
        .mesi_state_out(mesi_state_out),
        .hit(hit),
        .miss(miss),
        .snoop_bus_rd(snoop_bus_rd),
        .snoop_bus_rdx(snoop_bus_rdx),
        .snoop_invalidate_out(snoop_invalidate_out)
    );

    always #5 clk = ~clk;

    initial begin
        $display("=========================================================");
        $display(" GARUDA SEMESTA — HARDWARE MESI CACHE COHERENCY TEST");
        $display("=========================================================");

        clk = 0;
        rst_n = 0;
        cpu_read = 0;
        cpu_write = 0;
        cache_line_addr = 32'h1000;
        snoop_bus_rd = 0;
        snoop_bus_rdx = 0;
        #20;
        rst_n = 1;

        // Test 1: CPU Read on Invalid line -> Miss, state -> Exclusive (2'b10)
        #10;
        cpu_read = 1; #10;
        cpu_read = 0; #20;
        $display("State after Read (Expected Exclusive = 2): %0d", mesi_state_out);
        if (mesi_state_out !== 2'b10) $fatal(1, "MESI Test 1 Failed");

        // Test 2: CPU Write on Exclusive line -> Hit, state -> Modified (2'b11)
        #10;
        cpu_write = 1; #10;
        cpu_write = 0; #20;
        $display("State after Write (Expected Modified = 3): %0d", mesi_state_out);
        if (mesi_state_out !== 2'b11) $fatal(1, "MESI Test 2 Failed");

        // Test 3: Snoop Bus RdX from another core -> State transitions to Shared (2'b01)
        #10;
        snoop_bus_rdx = 1; #10;
        snoop_bus_rdx = 0; #20;
        $display("State after Snoop RdX (Expected Shared = 1): %0d", mesi_state_out);
        if (mesi_state_out !== 2'b01) $fatal(1, "MESI Test 3 Failed");

        $display("\n=========================================================");
        $display(" >>> ALL HARDWARE MESI CACHE COHERENCY TESTS PASSED <<<");
        $display("=========================================================");
        $finish;
    end
endmodule
