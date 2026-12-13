# 4-Bit Combinational ALU in Verilog HDL

A combinational 4-bit Arithmetic Logic Unit (ALU) implemented in Verilog HDL and verified with a self-checking directed testbench in Xilinx Vivado.

## Overview

This project implements a 4-bit ALU supporting two arithmetic operations (`ADD`, `SUB`) and two bitwise logical operations (`AND`, `OR`) selected via a 2-bit `opcode`. Arithmetic paths use a 5-bit intermediate bus (`ext_out`) so carry-out and unsigned borrow conditions are extracted cleanly without truncation ambiguity, and default assignments inside `always @(*)` prevent unintended latch inference.

## Features

* **4-Bit Operand Buses:** Inputs `A[3:0]` and `B[3:0]`, output `result[3:0]`
* **Opcode Selection (`opcode[1:0]`):**
  * `2'b00` (`OP_ADD`): Unsigned addition (`A + B`)
  * `2'b01` (`OP_SUB`): Unsigned subtraction (`A - B`)
  * `2'b10` (`OP_AND`): Bitwise AND (`A & B`)
  * `2'b11` (`OP_OR`): Bitwise OR (`A | B`)
* **Status Flags:**
  * `carry_borrow`: Carry-out during `ADD`, borrow indicator (`A < B`) during `SUB`, and `0` for logical operations
  * `zero`: Continuous reduction-NOR (`~(|result)`), asserted when `result == 4'b0000`
* **Self-Checking Verification:** Directed testbench (`tb_alu_4bit.v`) covering normal arithmetic, carry-out, borrow, zero-flag assertions, and logical operations with automatic `[PASS]` / `[FAIL]` reporting[cite: 3]

## Repository Structure

```text
├── alu_4bit.v       # Synthesizable 4-bit combinational ALU RTL module
├── tb_alu_4bit.v    # Self-contained directed testbench
└── README.md        # Project overview and simulation guide
