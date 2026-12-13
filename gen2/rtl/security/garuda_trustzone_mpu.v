`timescale 1ns / 1ps
// GARUDA SEMESTA — TrustZone Hardware Security Isolation & MPU Physical Address Filtering
module garuda_trustzone_mpu (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        current_privilege_secure, // 1=Secure World, 0=Non-Secure World
    input  wire [63:0] requested_addr,
    input  wire        request_write,
    output reg         access_permitted,
    output reg         security_violation_fault
);

    // Secure memory boundary (e.g., lower 2MB is Secure World only)
    wire [63:0] secure_boundary = 64'h0000_0000_0020_0000;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            access_permitted         <= 1'b0;
            security_violation_fault <= 1'b0;
        end else begin
            security_violation_fault <= 1'b0;

            if (requested_addr < secure_boundary) begin
                if (current_privilege_secure) begin
                    access_permitted <= 1'b1;
                end else begin
                    access_permitted         <= 1'b0;
                    security_violation_fault <= 1'b1; // Non-secure access to secure region blocked!
                end
            end else begin
                access_permitted <= 1'b1; // Normal world access permitted
            end
        end
    end

endmodule
