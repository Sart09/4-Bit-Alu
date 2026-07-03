`timescale 1ns/1ps

module accumulator_alu_tb;

    // Testbench parameters
    parameter WIDTH = 8;
    parameter OP_WIDTH = 4;

    // Signals
    reg clk;
    reg rst_n;
    reg [WIDTH-1:0] in_data;
    reg [OP_WIDTH-1:0] opcode;
    reg [$clog2(WIDTH)-1:0] shamt;
    wire [WIDTH-1:0] acc_out;
    wire Z, C, N, V;
    // no extra diagnostics

    // Local opcode map (must match the DUT)
    localparam [OP_WIDTH-1:0] OP_ADD  = 4'd0;
    localparam [OP_WIDTH-1:0] OP_SUB  = 4'd1;
    localparam [OP_WIDTH-1:0] OP_AND  = 4'd2;
    localparam [OP_WIDTH-1:0] OP_OR   = 4'd3;
    localparam [OP_WIDTH-1:0] OP_XOR  = 4'd4;
    localparam [OP_WIDTH-1:0] OP_LSL  = 4'd5;
    localparam [OP_WIDTH-1:0] OP_LSR  = 4'd6;
    localparam [OP_WIDTH-1:0] OP_ASR  = 4'd7;
    localparam [OP_WIDTH-1:0] OP_MOV  = 4'd8;

    // Instantiate DUT
    accumulator_alu #(.WIDTH(WIDTH), .OP_WIDTH(OP_WIDTH)) dut (
        .clk(clk),
        .rst_n(rst_n),
        .in_data(in_data),
        .opcode(opcode),
        .shamt(shamt),
        .acc_out(acc_out),
        .Z(Z), .C(C), .N(N), .V(V)
    );

    // Clock generator
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // 100MHz-ish (10ns period)
    end

    // Test procedure
    initial begin
        // Initialize
        rst_n = 0;
        in_data = 0;
        opcode = 0;
        shamt = 0;
        #12;
        rst_n = 1; // release reset
        #10;

        $display("\nStarting tests for accumulator_alu (WIDTH=%0d)\n", WIDTH);

        // 1) Load accumulator with 70 using MOV
        @(posedge clk);
        in_data = 8'd70;
        opcode = OP_MOV;
        shamt = 0;
        @(posedge clk); #1;
        $display("After MOV 70: ACC=0x%0h (%0d), Z=%b, N=%b, V=%b, C=%b", acc_out, $signed(acc_out), Z, N, V, C);

        // 2) Add 70 -> expect signed overflow (V) for two's complement 8-bit
        @(posedge clk);
        in_data = 8'd70;
        opcode = OP_ADD;
        shamt = 0;
        @(posedge clk); #1;
        $display("After ADD 70: ACC=0x%0h (%0d), Z=%b, N=%b, V=%b, C=%b", acc_out, $signed(acc_out), Z, N, V, C);
        if (V !== 1'b1) $display("ERROR: Expected signed overflow V=1 for 70+70 -> 140 (0x8C)");

        // 3) Subtract 5 -> expect 135 (unsigned) or signed behavior check
        @(posedge clk);
        in_data = 8'd5;
        opcode = OP_SUB;
        shamt = 0;
        @(posedge clk); #1;
        $display("After SUB 5: ACC=0x%0h (%0d), Z=%b, N=%b, V=%b, C=%b", acc_out, $signed(acc_out), Z, N, V, C);

        // 4) Test ASR: load negative value (-8 = 0xF8), then ASR by 1 => -4 (0xFC)
        @(posedge clk);
        in_data = 8'hF8; // -8 in two's complement
        opcode = OP_MOV;
        shamt = 0;
        @(posedge clk); #1;
        $display("Loaded negative value: ACC=0x%0h (%0d)", acc_out, $signed(acc_out));

        @(posedge clk);
        in_data = 0; // input ignored for ASR
        opcode = OP_ASR;
        shamt = 1; // shift right by 1
        @(posedge clk); #1;
        $display("After ASR by 1: ACC=0x%0h (%0d), Z=%b, N=%b", acc_out, $signed(acc_out), Z, N);
        if (acc_out !== 8'hFC) $display("ERROR: Expected arithmetic shift result 0xFC, got 0x%0h", acc_out);

        $display("\nAll tests finished.\n");
        $finish;
    end

endmodule
