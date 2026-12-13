`timescale 1ns / 1ps

module tb_alu_4bit;

    reg  [3:0] A;
    reg  [3:0] B;
    reg  [1:0] opcode;
    wire [3:0] result;
    wire       carry_borrow;
    wire       zero;

    integer error_count;

    // Instantiate Unit Under Test (UUT)
    alu_4bit uut (
        .A(A),
        .B(B),
        .opcode(opcode),
        .result(result),
        .carry_borrow(carry_borrow),
        .zero(zero)
    );

    // Task to apply stimulus and verify expected outputs
    task apply_and_check;
        input [3:0] t_A;
        input [3:0] t_B;
        input [1:0] t_op;
        input [3:0] exp_res;
        input       exp_cb;
        input       exp_zero;
        begin
            A      = t_A;
            B      = t_B;
            opcode = t_op;
            #10; // Allow combinational logic to settle

            if ((result !== exp_res) || (carry_borrow !== exp_cb) || (zero !== exp_zero)) begin
                $display("[FAIL] t=%0t ns | op=%b | A=%b (%0d) B=%b (%0d) -> Got res=%b, cb=%b, z=%b | Exp res=%b, cb=%b, z=%b",
                         $time, opcode, A, A, B, B, result, carry_borrow, zero, exp_res, exp_cb, exp_zero);
                error_count = error_count + 1;
            end else begin
                $display("[PASS] t=%0t ns | op=%b | A=%b (%0d) B=%b (%0d) -> res=%b (%0d), cb=%b, z=%b",
                         $time, opcode, A, A, B, B, result, result, carry_borrow, zero);
            end
        end
    endtask

    initial begin
        error_count = 0;
        A           = 4'b0000;
        B           = 4'b0000;
        opcode      = 2'b00;
        #10;

        $display("---- Starting 4-Bit ALU Directed Verification ----");

        // 1. ADD tests (2'b00)
        apply_and_check(4'd3,  4'd4,  2'b00, 4'd7,  1'b0, 1'b0); // Normal add, no carry
        apply_and_check(4'd10, 4'd9,  2'b00, 4'd3,  1'b1, 1'b0); // 19 -> res=3 (4'b0011), carry=1
        apply_and_check(4'd8,  4'd8,  2'b00, 4'd0,  1'b1, 1'b1); // 16 -> res=0, carry=1, zero=1

        // 2. SUB tests (2'b01)
        apply_and_check(4'd9,  4'd4,  2'b01, 4'd5,  1'b0, 1'b0); // 9 - 4 = 5, no borrow
        apply_and_check(4'd6,  4'd6,  2'b01, 4'd0,  1'b0, 1'b1); // 6 - 6 = 0, zero=1
        apply_and_check(4'd3,  4'd7,  2'b01, 4'd12, 1'b1, 1'b0); // 3 - 7 = -4 (4'b1100 = 12), borrow=1

        // 3. AND tests (2'b10)
        apply_and_check(4'b1100, 4'b1010, 2'b10, 4'b1000, 1'b0, 1'b0);
        apply_and_check(4'b1100, 4'b0011, 2'b10, 4'b0000, 1'b0, 1'b1); // Zero result

        // 4. OR tests (2'b11)
        apply_and_check(4'b1100, 4'b0101, 2'b11, 4'b1101, 1'b0, 1'b0);
        apply_and_check(4'b0000, 4'b0000, 2'b11, 4'b0000, 1'b0, 1'b1); // Zero result

        $display("--------------------------------------------------");
        if (error_count == 0)
            $display("ALL TESTS PASSED SUCCESSFULLY (0 errors).");
        else
            $display("VERIFICATION FAILED with %0d error(s).", error_count);

        #10;
        $finish;
    end

endmodule
