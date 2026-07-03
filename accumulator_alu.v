// accumulator_alu.v
// Parameterized sequential accumulator ALU
// - WIDTH parameter (default 8)
// - Supports ADD, SUB, logical ops, barrel shifter (LSL, LSR, ASR)
// - Produces flags: Z (zero), C (carry/unsigned overflow), N (negative/MSB), V (signed overflow)
// - Sequential accumulator updated on rising edge of clk; active-low async reset rst_n

`timescale 1ns/1ps

module accumulator_alu #(
    parameter integer WIDTH = 8,
    parameter integer OP_WIDTH = 4
)(
    input  wire                     clk,
    input  wire                     rst_n, // active-low async reset
    input  wire [WIDTH-1:0]         in_data, // external operand
    input  wire [OP_WIDTH-1:0]      opcode,
    input  wire [$clog2(WIDTH)-1:0] shamt, // shift amount (uses clog2)
    output reg  [WIDTH-1:0]         acc_out,
    output reg                      Z,
    output reg                      C,
    output reg                      N,
    output reg                      V
);

    // Opcode map
    localparam [OP_WIDTH-1:0] OP_ADD  = 4'd0;
    localparam [OP_WIDTH-1:0] OP_SUB  = 4'd1;
    localparam [OP_WIDTH-1:0] OP_AND  = 4'd2;
    localparam [OP_WIDTH-1:0] OP_OR   = 4'd3;
    localparam [OP_WIDTH-1:0] OP_XOR  = 4'd4;
    localparam [OP_WIDTH-1:0] OP_LSL  = 4'd5;
    localparam [OP_WIDTH-1:0] OP_LSR  = 4'd6;
    localparam [OP_WIDTH-1:0] OP_ASR  = 4'd7;
    localparam [OP_WIDTH-1:0] OP_MOV  = 4'd8; // load/move input into accumulator

    // Internal signals for combinational result and flags
    reg [WIDTH-1:0] result; // combinational result
    reg carry_out; // carry/unsigned overflow from add/sub

    // Intermediate for arithmetic operations (one extra bit)
    reg [WIDTH:0] add_ext;

    integer i;

    // Combinational block: compute result and flags based on opcode
    // Note: use blocking assignments (=) for purely combinational logic
    always @(*) begin
        // Default assignments to avoid inferred latches
        result    = {WIDTH{1'b0}};
        carry_out = 1'b0;
        Z = 1'b0;
        C = 1'b0;
        N = 1'b0;
        V = 1'b0;

        // No separate shifter source needed; shifts operate on accumulator directly

        case (opcode)
            OP_ADD: begin
                add_ext = {1'b0, acc_out} + {1'b0, in_data};
                result = add_ext[WIDTH-1:0];
                carry_out = add_ext[WIDTH];
                // signed overflow: detect via top-two bits of extended sum
                V = add_ext[WIDTH] ^ add_ext[WIDTH-1];
            end

            OP_SUB: begin
                // subtraction as addition of two's complement
                add_ext = {1'b0, acc_out} + {1'b0, ~in_data} + 1'b1;
                result = add_ext[WIDTH-1:0];
                carry_out = add_ext[WIDTH]; // carry_out==1 means no borrow for unsigned
                // signed overflow for subtraction via extended sum bits
                V = add_ext[WIDTH] ^ add_ext[WIDTH-1];
            end

            OP_AND: begin
                result = acc_out & in_data;
            end

            OP_OR: begin
                result = acc_out | in_data;
            end

            OP_XOR: begin
                result = acc_out ^ in_data;
            end

            OP_LSL: begin
                // Logical shift left by shamt (combinational)
                result = acc_out << shamt;
            end

            OP_LSR: begin
                // Logical shift right (combinational)
                result = acc_out >> shamt;
            end

            OP_ASR: begin
                // Arithmetic shift right: preserve sign
                result = $signed(acc_out) >>> shamt;
            end

            OP_MOV: begin
                result = in_data; // load immediate into accumulator
            end

            default: begin
                result = acc_out; // NOP: retain accumulator value
            end
        endcase

        // Set flags after computing result
        Z = (result == {WIDTH{1'b0}});
        N = result[WIDTH-1];
        C = carry_out;
        // V already set for ADD/SUB cases; ensure it's 0 elsewhere (was defaulted)
    end

    // Sequential accumulator register: update on rising edge of clk
    // Use non-blocking assignment for sequential logic
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            acc_out <= {WIDTH{1'b0}};
        end else begin
            acc_out <= result;
        end
    end

endmodule
