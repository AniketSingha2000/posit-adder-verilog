`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////

module POSIT_ADDER(
    input clk,rst,start,

    input  [7:0]X, Y,

    output signX, eX,infX, signY, eY, infY, OP, inf,
    output reg [4:0]kX, kY, 
    output reg [8-1-3:0]fX, fY,
    output [7:0]absX, absY,

    //output OP,inf,
    output [5:0]sfX,sfY,

    output reg signL,
    output reg [5:0] sfL, fL,sfS,fS,
    
    // SECTION-4: Alignment Outputs
    output [5:0] offset,
    output [11:0] fS_shifted,
    
    // SECTION-5: Add/Sub Result
    output [11:0] fadd,
    
    output [11:0] normf,
    
    output [7:0] R 
);

assign signX = X[8-1];
assign signY = Y[8-1];

assign infX  = (X == {1'b1,{(8-1){1'b0}}});
assign infY  = (Y == {1'b1,{(8-1){1'b0}}});

assign absX  = signX ? (~X + 1'b1) : X;
assign absY  = signY ? (~Y + 1'b1) : Y;
// REGIME COUNTERS

reg [3:0] idxX, idxY;
reg       activeX, activeY;

// REGIME DECODE FOR X

always @(posedge clk or posedge rst) begin
    if (rst) begin
        kX      <= 5'd0;
        idxX    <= 8-2;
        activeX <= 1'b1;
    end
    else if (start && activeX) begin
        if (X[idxX] == X[8-2]) begin
            kX   <= kX + 1'b1;
            idxX <= idxX - 1'b1;
        end
        else begin
            if (X[8-2])
                kX <= kX - 1'b1;
            else
                kX <= -kX;

            activeX <= 1'b0;
        end
    end
end

///////////////////////////////////////////////////////////////////////////
// REGIME DECODE FOR Y
///////////////////////////////////////////////////////////////////////////

always @(posedge clk or posedge rst) begin
    if (rst) begin
        kY      <= 5'd0;
        idxY    <= 8-2;
        activeY <= 1'b1;
    end
    else if (start && activeY) begin
        if (Y[idxY] == Y[8-2]) begin
            kY   <= kY + 1'b1;
            idxY <= idxY - 1'b1;
        end
        else begin
            if (Y[8-2])
                kY <= kY - 1'b1;
            else
                kY <= -kY;

            activeY <= 1'b0;
        end
    end
end
// EXTRACT EXPONENT BIT OF X
assign eX = X[8-2 - ((kX >= 0) ? (kX + 2) : (-kX + 1))];
assign eY = Y[8-2 - ((kY >= 0) ? (kY + 2) : (-kY + 1))];

// FRACTION EXTRACTION

integer r_len;
integer total_header;
integer frac_len;
integer i;

always @(*) begin
    if (kX >= 0)
        r_len = kX + 2;
    else
        r_len = -kX + 1;

    total_header = 1 + r_len + 1;
    frac_len     = 8 - total_header;

    fX = 0;
    if (frac_len > 0)
        for (i = 0; i < frac_len; i = i + 1)
            fX[i] = X[i];
end

always @(*) begin
    if (kY >= 0)
        r_len = kY + 2;
    else
        r_len = -kY + 1;

    total_header = 1 + r_len + 1;
    frac_len     = 8 - total_header;

    fY = 0;
    if (frac_len > 0)
        for (i = 0; i < frac_len; i = i + 1)
            fY[i] = Y[i];
end
// SECTION-2

assign OP  = signX ^ signY;
assign inf = infX | infY;

assign sfX = {kX, eX};
assign sfY = {kY, eY};
// SECTION-3
always @(*) begin
    if (absX > absY) begin
        signL = signX;
        sfL   = sfX;
        fL    = fX;

        sfS = sfY;
        fS  = fY;
    end
    else begin
        signL = signY;
        sfL   = sfY;
        fL    = fY;

        sfS = sfX;
        fS  = fX;
    end
end

assign offset = (sfL > sfS) ? (sfL - sfS) : (sfS - sfL);
assign fS_shifted = {fS, 6'b0} >> offset;
// SECTION-7: ADD / SUB FRACTIONS
reg [11:0] fadd_reg;

always @(*) begin
    if (OP)
        fadd_reg = {fL, 6'b0} - fS_shifted;
    else
        fadd_reg = {fL, 6'b0} + fS_shifted;
end

assign fadd = fadd_reg;
// SECTION-8 : NORMALIZATION  ✅ NEWLY ADDED
reg [3:0] lz;

always @(*) begin
    if      (fadd[11]) lz = 0;
    else if (fadd[10]) lz = 1;
    else if (fadd[9])  lz = 2;
    else if (fadd[8])  lz = 3;
    else if (fadd[7])  lz = 4;
    else               lz = 5;
end

assign normf = fadd << lz;
// SECTION-7 : UPDATE SCALE FACTOR
wire signed [6:0] sfR;
assign sfR = sfL - lz;
// SECTION-8 : ENCODER (basic educational version)
wire signed [4:0] kR;
wire eR;

assign kR = sfR >>> 1;
assign eR = sfR[0];

reg [7:0] R_reg;

always @(*) begin
    case (kR)
        0: R_reg = {1'b0, 2'b10, eR, normf[10:9]};
        1: R_reg = {1'b0, 3'b110, eR, normf[10:9]};
        2: R_reg = {1'b0, 4'b1110, eR, normf[10:9]};
       -1: R_reg = {1'b0, 2'b01, eR, normf[10:9]};
       -2: R_reg = {1'b0, 3'b001, eR, normf[10:9]};
        default: R_reg = 8'b0;
    endcase
end
assign R = R_reg;

endmodule
