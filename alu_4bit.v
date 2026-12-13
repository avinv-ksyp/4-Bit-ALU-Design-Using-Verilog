`timescale 1ns / 1ps
module alu_4bit (
    input  wire [3:0] A,
    input  wire [3:0] B,
    input  wire [1:0] opcode,
    output reg  [3:0] result,
    output reg        carry_borrow,
    output wire       zero
);
   // Opcode encoding
    localparam [1:0] OP_ADD = 2'b00,
                     OP_SUB = 2'b01,
                     OP_AND = 2'b10,
                     OP_OR  = 2'b11;

    // 5-bit intermediate bus to capture carry/borrow cleanly
    reg [4:0] ext_out;

    always @(*) begin
        // Default assignments prevent unintended latches
        ext_out      = 5'b00000;
        result       = 4'b0000;
        carry_borrow = 1'b0;

        case (opcode)
            OP_ADD: begin
                ext_out      = {1'b0, A} + {1'b0, B};
                result       = ext_out[3:0];
                carry_borrow = ext_out[4]; // Carry-out
            end

            OP_SUB: begin
                // A - B: ext_out[4] == 1 indicates borrow (A < B in unsigned)
                ext_out      = {1'b0, A} - {1'b0, B};
                result       = ext_out[3:0];
                carry_borrow = ext_out[4]; // Borrow flag
            end

            OP_AND: begin
                result       = A & B;
                carry_borrow = 1'b0;
            end

            OP_OR: begin
                result       = A | B;
                carry_borrow = 1'b0;
            end

            default: begin
                result       = 4'b0000;
                carry_borrow = 1'b0;
            end
        endcase
    end

    // Zero flag asserted when all bits of result are 0
    assign zero = ~(|result);

endmodule
