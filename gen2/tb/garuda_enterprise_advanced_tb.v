`timescale 1ns / 1ps

module garuda_enterprise_advanced_tb;
    reg clk;
    reg rst_n;

    // NoC Signals
    reg [127:0] local_flit_in;
    reg         local_valid_in;
    wire        local_ready_out;
    wire [127:0] local_flit_out;
    wire        local_valid_out;
    reg         local_ready_in;

    // Hypervisor Signals
    reg         is_hypervisor_instr;
    reg  [63:0] hstatus_in;
    wire [63:0] hstatus_out;
    wire        virtualization_mode_active;
    reg  [63:0] hgatp_in;
    wire [63:0] hgatp_out;
    wire        guest_page_fault;

    garuda_mesh_noc_router #(.ROUTER_ID(8'h01)) noc_router (
        .clk(clk),
        .rst_n(rst_n),
        .local_flit_in(local_flit_in),
        .local_valid_in(local_valid_in),
        .local_ready_out(local_ready_out),
        .local_flit_out(local_flit_out),
        .local_valid_out(local_valid_out),
        .local_ready_in(local_ready_in),
        .north_flit_in(128'd0), .north_valid_in(1'b0), .north_ready_out(),
        .north_flit_out(), .north_valid_out(), .north_ready_in(1'b1),
        .south_flit_in(128'd0), .south_valid_in(1'b0), .south_ready_out(),
        .south_flit_out(), .south_valid_out(), .south_ready_in(1'b1),
        .east_flit_in(128'd0),  .east_valid_in(1'b0),  .east_ready_out(),
        .east_flit_out(),  .east_valid_out(),  .east_ready_in(1'b1),
        .west_flit_in(128'd0),  .west_valid_in(1'b0),  .west_ready_out(),
        .west_flit_out(),  .west_valid_out(),  .west_ready_in(1'b1)
    );

    garuda_hypervisor_extension hypervisor_ext (
        .clk(clk),
        .rst_n(rst_n),
        .is_hypervisor_instr(is_hypervisor_instr),
        .hstatus_in(hstatus_in),
        .hstatus_out(hstatus_out),
        .virtualization_mode_active(virtualization_mode_active),
        .hgatp_in(hgatp_in),
        .hgatp_out(hgatp_out),
        .guest_page_fault(guest_page_fault)
    );

    always #5 clk = ~clk;

    initial begin
        $display("=========================================================");
        $display(" GARUDA SEMESTA — ENTERPRISE ADVANCED FEATURES TEST");
        $display("=========================================================");

        clk = 0;
        rst_n = 0;
        local_valid_in = 0;
        local_flit_in = 0;
        local_ready_in = 1;
        is_hypervisor_instr = 0;
        hstatus_in = 0;
        hgatp_in = 0;
        #20;
        rst_n = 1;

        // Test 1: NoC Flit Routing (Dest ID = 1 matches router ID)
        #10;
        local_flit_in = {8'h01, 120'hCAFE_BABE_9876_5432};
        local_valid_in = 1; #10;
        local_valid_in = 0; #20;

        $display("NoC Routed Flit Out = %h (Expected Payload: CAFE_BABE_9876_5432)", local_flit_out[119:0]);
        if (local_flit_out[119:0] !== 120'hCAFE_BABE_9876_5432) $fatal(1, "NoC Routing Failed");

        // Test 2: Hypervisor Extension Activation (V-bit set in hstatus)
        #10;
        is_hypervisor_instr = 1;
        hstatus_in = 64'h0000_0000_0000_0080; // V-bit at bit 7
        hgatp_in = 64'h8000_0000_0005_F000;
        #10;
        is_hypervisor_instr = 0; #20;

        $display("Virtualization Mode Active = %b (Expected: 1)", virtualization_mode_active);
        if (virtualization_mode_active !== 1'b1) $fatal(1, "Hypervisor Extension Failed");

        $display("\n=========================================================");
        $display(" >>> ALL ENTERPRISE ADVANCED TESTS PASSED — SUCCESS <<<");
        $display("=========================================================");
        $finish;
    end
endmodule
