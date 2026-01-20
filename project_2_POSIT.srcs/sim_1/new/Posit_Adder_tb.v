`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////

module Posit_Adder_tb();
// Inputs
    reg clk;
    reg rst;
    reg start;
    reg [7:0] X;
    reg [7:0] Y;

    // Outputs
    wire signX, eX, infX, signY, eY, infY, OP, inf;
    wire [4:0] kX, kY;
    wire [4:0] fX, fY;
    wire [7:0] absX, absY;
    wire [5:0] sfX, sfY;
    wire signL;
    wire [5:0] sfL, fL, sfS, fS;
    wire [5:0] offset;
    wire [11:0] fS_shifted;
    wire [11:0] fadd;
    wire [11:0] normf;
    wire [7:0] R;

    // DUT instantiation
    POSIT_ADDER dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .X(X),
        .Y(Y),
        .signX(signX),
        .eX(eX),
        .infX(infX),
        .signY(signY),
        .eY(eY),
        .infY(infY),
        .OP(OP),
        .inf(inf),
        .kX(kX),
        .kY(kY),
        .fX(fX),
        .fY(fY),
        .absX(absX),
        .absY(absY),
        .sfX(sfX),
        .sfY(sfY),
        .signL(signL),
        .sfL(sfL),
        .fL(fL),
        .sfS(sfS),
        .fS(fS),
        .offset(offset),
        .fS_shifted(fS_shifted),
        .fadd(fadd),
        .normf(normf),
        .R(R)
    );

    // Clock generation (10ns period)
    always #5 clk = ~clk;
  initial begin
    clk = 0;
    rst = 1;
    start = 0;
    X = 0;
    Y = 0;

    #20 rst = 0;

    // Test case 1: 6 + 4
    X = 8'b01100100; Y = 8'b01100000; start = 1;
    #40;

    // Test case 2: 2 + 2
    X = 8'b01010000; Y = 8'b01010000;
    #40;

    // Test case 3: 4 + 1
    X = 8'b01100000; Y = 8'b01000000;
    #40;

    // Test case 4: 1 + 1
    X = 8'b01000000; Y = 8'b01000000;
    #40;

    // Test case 5: small + small
    X = 8'b00110000; Y = 8'b00110000;
    #40;

    // Test case 6: large + medium
    X = 8'b01110000; Y = 8'b01100000;
    #40;

    // Test case 7: -6 + 4
    X = 8'b11100100; Y = 8'b01100000;
    #40;

    // Test case 8: -6 + -4
    X = 8'b11100100; Y = 8'b11100000;
    #40;

    // Test case 9: 0 + 4
    X = 8'b00000000; Y = 8'b01100000;
    #40;

    // Test case 10: inf + 4
    X = 8'b10000000; Y = 8'b01100000;
    #40;

    $stop;
end
endmodule
