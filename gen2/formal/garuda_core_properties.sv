`timescale 1ns / 1ps
// GARUDA SEMESTA — Formal Property Verification Assertions (SVA) for Bus Arbiter & Interconnect
module garuda_core_properties (
    input wire        clk,
    input wire        rst_n,
    input wire [3:0]  req,
    input wire [3:0]  transaction_done,
    input wire [3:0]  grant,
    input wire [1:0]  owner_id
);

    // Property 1: Exclusive Grant (At most 1 hart granted at a time)
    property exclusive_grant_p;
        @(posedge clk) disable iff (!rst_n)
        ($onehot0(grant));
    endproperty
    assert property (exclusive_grant_p);

    // Property 2: Grant stability during locked transaction
    property grant_stability_p;
        @(posedge clk) disable iff (!rst_n)
        (arbiter_inst.locked) |-> ($stable(grant) && $stable(owner_id));
    endproperty

endmodule
