module vedic32x32(
    input [31:0] a, b,
    output [63:0] product
);

wire [31:0] m1, m2, m3, m4; //  from 16x16 multiplications
wire [32:0] s1, s2, s3;       // Intermediate sums 
wire c1, c2, half_sum, half_carry;

// 16x16 Vedic Multipliers 
vedic16x16 mult1(a[15:0], b[15:0], m1); // AL x BL
vedic16x16 mult2(a[15:0], b[31:16], m2); // AL x BH
vedic16x16 mult3(a[31:16], b[15:0], m3); // AH x BL
vedic16x16 mult4(a[31:16], b[31:16], m4); // AH x BH

// Brent-Kung Adders 
brentkung32 add1(m2, m3, s1[31:0], c1);
brentkung32 add2(s1[31:0], {16'd0, m1[31:16]}, s2[31:0], c2);

// Half Adder
half_adder ha(c1, c2, half_sum, half_carry);

// Brent-Kung Adder 
brentkung32 add3(m4, {14'd0, half_carry, half_sum, s2[31:16]}, s3[31:0], );

// Assigning the final product
assign product[63:32] = s3[31:0];
assign product[31:16] = s2[15:0];
assign product[15:0] = m1[15:0];

endmodule
/*module vedic32x32(
	input [31:0]a,b,
	output [63:0]product);
wire [31:0]m1,m2,m3,m4;
wire [31:0]m5,m6,m7;
wire c1,c2,c3;
wire halfaddsum,halfaddcarry;

vedic8x8 multiplier1(a[15:0],b[15:0],m1);
vedic8x8 multiplier2(a[15:0],b[31:16],m2);
vedic8x8 multiplier3(a[31:16],b[15:0],m3);
vedic8x8 multiplier4(a[31:16],b[31:16],m4);

brentkung32 add1(m2,m3,m5,c1);
brentkung32 add2(m5,{16'd0,m1[31:16]},m6,c2);
half_adder ha(c1,c2,halfaddsum,halfaddcarry);	
brentkung32 add3(m4,{14'd0,halfaddcarry,halfaddsum,m6[31:16]},m7,c3);
assign product[63:32] = m7;
assign product[31:16] = m6[15:0];
assign product[15:0] = m1[15:0];

endmodule*/


module vedic16x16(
	input [15:0]a,b,
	output [31:0]product);
wire [15:0]m1,m2,m3,m4;
wire [15:0]m5,m6,m7;
wire c1,c2,c3;
wire halfaddsum,halfaddcarry;

vedic8x8 mult1(a[7:0],b[7:0],m1);
vedic8x8 mult2(a[7:0],b[15:8],m2);
vedic8x8 mult3(a[15:8],b[7:0],m3);
vedic8x8 mult4(a[15:8],b[15:8],m4);

brentkung16 add1(m2,m3,m5,c1);
brentkung16 add2(m5,{8'b00000000,m1[15:8]},m6,c2);
half_adder ha(c1,c2,halfaddsum,halfaddcarry);
//assign c3 = sum1[16] | sum2[16];	
brentkung16 add3(m4,{6'b000000,halfaddcarry,halfaddsum,m6[15:8]},m7,c3);
assign product[31:16] = m7;
assign product[15:8] = m6[7:0];
assign product[7:0] = m1[7:0];

endmodule

module vedic8x8(
input [7:0]a,b,
output [15:0]product
);

wire [7:0]m1,m2,m3,m4;//multiplier outputs for each 
wire [7:0]m5,m6,m7;//adder outputs
wire ca1,ca2,ca3;//carry outputs
wire hasum,hacarry;

vedic4x4 mult1(a[3:0],b[3:0],m1);
vedic4x4 mult2(a[3:0],b[7:4],m2);
vedic4x4 mult3(a[7:4],b[3:0],m3);
vedic4x4 mult4(a[7:4],b[7:4],m4);

//adding
brentkung8 adder1(m2,m3,m5,ca1);
brentkung8 adder2(m5,{4'b0000,m1[7:4]},m6,ca2);
half_adder halfadd(ca1,ca2,hasum,hacarry);
brentkung8 adder3(m4,{2'b00,hacarry,hasum,m6[7:4]},m7,ca3);
assign product[3:0]=m1[3:0];
assign product[7:4]=m6[3:0];
assign product[15:8]=m7;

endmodule



module vedic4x4(a,b,p);
input[3:0]a,b;
output[7:0]p;
wire [3:0]p1,p2,p3,p4;
wire c1,c2;
wire [3:0]sum1,sum2,sum3;
wire s,c;
//output of vedic multplier 2x2
vedic_2x2 v1(a[1:0],b[1:0],p1);
vedic_2x2 v3(a[1:0],b[3:2],p3);
vedic_2x2 v2(a[3:2],b[1:0],p2);
vedic_2x2 v4(a[3:2],b[3:2],p4);
//
ripplecarry_4bit rca1(p3,p2,1'b0,sum1,c1);
ripplecarry_4bit rca2(sum1,{2'b00,p1[3:2]},1'b0,sum2,c2);
half_adder ha(c1,c2,s,c);
ripplecarry_4bit rca3(p4,{c,s,sum2[3:2]},1'b0,p[7:4],c3);
assign p[3:2]=sum2[1:0];
assign p[1:0]=p1[1:0];
endmodule


module vedic_2x2 (
    input [1:0] A, // 2-bit multiplicand
    input [1:0] B, // 2-bit multiplier
    output [3:0] p // 4-bit product
);
    //wire p0, p1, p2, p3; // Partial product terms
    wire carry1,carry2,carry3; // Crosswise terms and carry
    // Step 1: Vertical Multiplication (LSBs)
    assign {carry1,p[0]} = A[0] & B[0];
    // Step 2: Crosswise Multiplication and Summation
    assign w1 = (A[0]&B[1]);
    assign w2 = (A[1]&B[0]);
    full_adder f1(w1,w2,carry1,p[1],carry2);
    // Step 3: Vertical Multiplication (MSBs)
    assign w3 = (A[1]&B[1]);
    half_adder h1(w3,carry2,p[2],p[3]);
endmodule


module ripplecarry_4bit(A, B, Cin, sum, cout);
input [3:0] A, B;
input Cin;
output [3:0] sum;
output cout;
wire w1, w2, w3;
full_adder fa0(A[0], B[0], Cin, sum[0], w1);
full_adder fa1(A[1], B[1], w1, sum[1], w2);
full_adder fa2(A[2], B[2], w2, sum[2], w3);
full_adder fa3(A[3], B[3], w3, sum[3], cout);
endmodule
 

module full_adder(a,b,cin,sum,carry);
input a,b,cin;
output sum,carry;
wire w1,w2,w3;
half_adder h1(a,b,w1,w2);
half_adder h2(w1,cin,sum,w3);
assign carry=w2|w3;
endmodule

module half_adder(a,b,s,c);
input a,b;
output s,c;
xor g0(s,a,b);
and g1(c,a,b);
endmodule

module brentkung16(
    input [15:0] a,
    input [15:0] b,
    output [16:0] sum,
    output carry_out
);
wire [15:0] p;
wire [15:0] g;
wire [15:0] cp1;
wire [15:0] cg1;
wire cp22;
wire cg22;
wire cp23;
wire cg23;
wire cp27;
wire cg27;
wire cp34;
wire cg34;
wire cp35;
wire cg35;
wire cp36;
wire cg36;
wire cp37;
wire cg37;
wire cp211;
wire cg211;
wire cp215;
wire cg215;
wire cp315;
wire cg315;
wire cp411;
wire cg411;
wire cp415;
wire cg415;
wire cp59;
wire cg59;
wire cp513;
wire cg513;
wire cp68;
wire cg68;
wire cp610;
wire cg610;
wire cp612;
wire cg612;
wire cp614;
wire cg614;

wire [15:0] s;

// First Level
assign p[0] = a[0] ^ b[0];
assign g[0] = a[0] & b[0];
assign cp1[0] = p[0];
assign cg1[0] = g[0];

assign p[1] = a[1] ^ b[1];
assign g[1] = a[1] & b[1];
assign cg1[1] = (p[1] & g[0]) | g[1];
assign cp1[1] = p[1] & p[0];

assign p[2] = a[2] ^ b[2];
assign g[2] = a[2] & b[2];
assign cp1[2] = p[2];
assign cg1[2] = g[2];

assign p[3] = a[3] ^ b[3];
assign g[3] = a[3] & b[3];
assign cg1[3] = (p[3] & g[2]) | g[3];
assign cp1[3] = p[3] & p[2];

assign p[4] = a[4] ^ b[4];
assign g[4] = a[4] & b[4];
assign cg1[4] = g[4];
assign cp1[4] = p[4];

assign p[5] = a[5] ^ b[5];
assign g[5] = a[5] & b[5];
assign cg1[5] = (p[5] & g[4]) | g[5];
assign cp1[5] = p[5] & p[4];

assign p[6] = a[6] ^ b[6];
assign g[6] = a[6] & b[6];
assign cg1[6] = g[6];
assign cp1[6] = p[6];

assign p[7] = a[7] ^ b[7];
assign g[7] = a[7] & b[7];
assign cg1[7] = (p[7] & g[6]) | g[7];
assign cp1[7] = p[7] & p[6];

assign p[8] = a[8] ^ b[8];
assign g[8] = a[8] & b[8];
assign cg1[8] = g[8];
assign cp1[8] = p[8];

assign p[9] = a[9] ^ b[9];
assign g[9] = a[9] & b[9];
assign cg1[9] = (p[9] & g[8]) | g[9];
assign cp1[9] = p[9] & p[8];

assign p[10] = a[10] ^ b[10];
assign g[10] = a[10] & b[10];
assign cg1[10] = g[10];
assign cp1[10] = p[10];

assign p[11] = a[11] ^ b[11];
assign g[11] = a[11] & b[11];
assign cg1[11] = g[11];
assign cp1[11] = p[11];

assign p[12] = a[12] ^ b[12];
assign g[12] = a[12] & b[12];
assign cg1[12] = g[12];
assign cp1[12] = p[12];

assign p[13] = a[13] ^ b[13];
assign g[13] = a[13] & b[13];
assign cg1[13] = (p[13] & g[12]) | g[13];
assign cp1[13] = p[13] & p[12];

assign p[14] = a[14] ^ b[14];
assign g[14] = a[14] & b[14];
assign cg1[14] = g[14];
assign cp1[14] = p[14];

assign p[15] = a[15] ^ b[15];
assign g[15] = a[15] & b[15];
assign cg1[15] = (p[15] & g[14]) | g[15];
assign cp1[15] = p[15] & p[14];

// Carry Propagation
assign cp22 = cp1[2] & cp1[1];
assign cg22 = (cp1[2] & cg1[1]) | cg1[2];
assign cg23 = (cp1[3] & cg1[1]) | cg1[3];
assign cp23 = cp1[3] & cp1[1];

assign cg27 = (cp1[7] & cg1[5]) | cg1[7];
assign cp27 = cp1[7] & cp1[5];

assign cg34 = (cp1[4] & cg23) | cg1[4];
assign cp34 = cp1[4] & cp23;

assign cg35 = (cp1[5] & cg23) | cg1[5];
assign cp35 = cp1[5] & cp23;

assign cg36 = (cp1[6] & cg35) | cg1[6];
assign cp36 = cp1[6] & cp35;
assign cg37 = (cp27 & cg23) | cg27;
assign cp37 = cp27 & cp23;

assign cg211 = (cp1[11] & cg1[9]) | cg1[11];
assign cp211 = cp1[11] & cp1[9];

assign cg215 = (cp1[15] & cg1[11]) | cg1[15];
assign cp215 = cp1[15] & cp1[11];

assign cg315 = (cp215 & cg211) | cg215;
assign cp315 = cp215 & cp211;

assign cg411 = (cp211 & cg37) | cg211;
assign cp411 = cp211 & cp37;

assign cg415 = (cp315 & cg37) | cg315;
assign cp415 = cp315 & cp37;

assign cg59 = (cp1[9] & cg37) | cg1[9];
assign cp59 = cp1[9] & cp37;

assign cg513 = (cp1[13] & cg411) | cg1[13];
assign cp513 = cp1[13] & cp411;

assign cg68 = (cp1[8] & cg37) | cg1[8];
assign cp68 = cp1[8] & cp37;

assign cg610 = (cp1[10] & cg59) | cg1[10];
assign cp610 = cp1[10] & cp59;

assign cg612 = (cp1[12] & cg411) | cg1[12];
assign cp612 = cp1[12] & cp411;

assign cg614 = (cp1[14] & cg513) | cg1[14];
assign cp614 = cp1[14] & cp513;

// Sum Calculation
assign s = {(p ^ {cg614, cg513, cg612, cg411, cg610, cg59, cg68, cg37, cg36, cg35, cg34, cg23, cg22, cg1[1:0], 1'b0})};
assign sum = s;
assign carry_out = cg415;

endmodule

module brentkung8(
    input [7:0] a,
    input [7:0] b,
    output [7:0] sum,
    output carry_out
);
wire [7:0] p;
wire [7:0] g;
wire [7:0] cp1;
wire [7:0] cg1;
wire cp22;
wire cg22;
wire cp23;
wire cg23;
wire cp27;
wire cg27;
wire cp34;
wire cg34;
wire cp35;
wire cg35;
wire cp36;
wire cg36;
wire cp37;
wire cg37;
wire [7:0] s;
// First Level
assign p[0] = a[0] ^ b[0];
assign g[0] = a[0] & b[0];
assign cp1[0] = p[0];
assign cg1[0] = g[0];
assign p[1] = a[1] ^ b[1];
assign g[1] = a[1] & b[1];
assign cg1[1] = (p[1] & g[0]) | g[1];
assign cp1[1] = p[1] & p[0];
assign p[2] = a[2] ^ b[2];
assign g[2] = a[2] & b[2];
assign cp1[2] = p[2];
assign cg1[2] = g[2];
assign p[3] = a[3] ^ b[3];
assign g[3] = a[3] & b[3];
assign cg1[3] = (p[3] & g[2]) | g[3];
assign cp1[3] = p[3] & p[2];
assign p[4] = a[4] ^ b[4];
assign g[4] = a[4] & b[4];
assign cg1[4] = g[4];
assign cp1[4] = p[4];
assign p[5] = a[5] ^ b[5];
assign g[5] = a[5] & b[5];
assign cg1[5] = (p[5] & g[4]) | g[5];
assign cp1[5] = p[5] & p[4];
assign p[6] = a[6] ^ b[6];
assign g[6] = a[6] & b[6];
assign cg1[6] = g[6];
assign cp1[6] = p[6];
assign p[7] = a[7] ^ b[7];
assign g[7] = a[7] & b[7];
assign cg1[7] = (p[7] & g[6]) | g[7];
assign cp1[7] = p[7] & p[6];
// Carry Propagation
assign cp22 = cp1[2] & cp1[1];
assign cg22 = (cp1[2] & cg1[1]) | cg1[2];
assign cg23 = (cp1[3] & cg1[1]) | cg1[3];
assign cp23 = cp1[3] & cp1[1];
assign cg27 = (cp1[7] & cg1[5]) | cg1[7];
assign cp27 = cp1[7] & cp1[5];
assign cg34 = (cp1[4] & cg23) | cg1[4];
assign cp34 = cp1[4] & cp23;
assign cg35 = (cp1[5] & cg23) | cg1[5];
assign cp35 = cp1[5] & cp23;
assign cg36 = (cp1[6] & cg35) | cg1[6];
assign cp36 = cp1[6] & cp35;
assign cg37 = (cp27 & cg23) | cg27;
assign cp37 = cp27 & cp23;
// Sum Calculation
assign s = {(p ^ {cg36, cg35, cg34, cg23, cg22, cg1[1:0], 1'b0})};
assign sum = s;
assign carry_out = cg37;
endmodule

////////////
module brentkung32(
    input [31:0] a,
    input [31:0] b,
    output [31:0] sum,
    output carry_out
);
wire [31:0] p;
wire [31:0] g;
wire [31:0] cp1;
wire [31:0] cg1;
wire cp22;
wire cg22;
wire cp23;
wire cg23;
wire cp27;
wire cg27;
wire cp34;
wire cg34;
wire cp35;
wire cg35;
wire cp36;
wire cg36;
wire cp37;
wire cg37;
wire cp211;
wire cg211;
wire cp215;
wire cg215;
wire cp219;
wire cg219;
wire cp223;
wire cg223;
wire cp227;
wire cg227;
wire cp231;
wire cg231;
wire cp315;
wire cg315;
wire cp319;
wire cg319;
wire cp323;
wire cg323;
wire cp327;
wire cg327;
wire cp331;
wire cg331;
wire cp411;
wire cg411;
wire cp415;
wire cg415;
wire cp419;
wire cg419;
wire cp423;
wire cg423;
wire cp427;
wire cg427;
wire cp431;
wire cg431;
wire cp59;
wire cg59;
wire cp513;
wire cg513;
wire cp517;
wire cg517;
wire cp521;
wire cg521;
wire cp525;
wire cg525;
wire cp529;
wire cg529;
wire cp68;
wire cg68;
wire cp610;
wire cg610;
wire cp612;
wire cg612;
wire cp614;
wire cg614;
wire cp616;
wire cg616;
wire cp618;
wire cg618;
wire cp620;
wire cg620;
wire cp622;
wire cg622;
wire cp624;
wire cg624;
wire cp626;
wire cg626;
wire cp628;
wire cg628;
wire cp630;
wire cg630;
wire [31:0] s;
// First Level
assign p[0] = a[0] ^ b[0];
assign g[0] = a[0] & b[0];
assign cp1[0] = p[0];
assign cg1[0] = g[0];
assign p[1] = a[1] ^ b[1];
assign g[1] = a[1] & b[1];
assign cg1[1] = (p[1] & g[0]) | g[1];
assign cp1[1] = p[1] & p[0];
assign p[2] = a[2] ^ b[2];
assign g[2] = a[2] & b[2];
assign cp1[2] = p[2];
assign cg1[2] = g[2];
assign p[3] = a[3] ^ b[3];
assign g[3] = a[3] & b[3];
assign cg1[3] = (p[3] & g[2]) | g[3];
assign cp1[3] = p[3] & p[2];
assign p[4] = a[4] ^ b[4];
assign g[4] = a[4] & b[4];
assign cg1[4] = g[4];
assign cp1[4] = p[4];
assign p[5] = a[5] ^ b[5];
assign g[5] = a[5] & b[5];
assign cg1[5] = (p[5] & g[4]) | g[5];
assign cp1[5] = p[5] & p[4];
assign p[6] = a[6] ^ b[6];
assign g[6] = a[6] & b[6];
assign cg1[6] = g[6];
assign cp1[6] = p[6];
assign p[7] = a[7] ^ b[7];
assign g[7] = a[7] & b[7];
assign cg1[7] = (p[7] & g[6]) | g[7];
assign cp1[7] = p[7] & p[6];
assign p[8] = a[8] ^ b[8];
assign g[8] = a[8] & b[8];
assign cg1[8] = g[8];
assign cp1[8] = p[8];
assign p[9] = a[9] ^ b[9];
assign g[9] = a[9] & b[9];
assign cg1[9] = (p[9] & g[8]) | g[9];
assign cp1[9] = p[9] & p[8];
assign p[10] = a[10] ^ b[10];
assign g[10] = a[10] & b[10];
assign cg1[10] = g[10];
assign cp1[10] = p[10];
assign p[11] = a[11] ^ b[11];
assign g[11] = a[11] & b[11];
assign cg1[11] = g[11];
assign cp1[11] = p[11];
assign p[12] = a[12] ^ b[12];
assign g[12] = a[12] & b[12];
assign cg1[12] = g[12];
assign cp1[12] = p[12];
assign p[13] = a[13] ^ b[13];
assign g[13] = a[13] & b[13];
assign cg1[13] = (p[13] & g[12]) | g[13];
assign cp1[13] = p[13] & p[12];
assign p[14] = a[14] ^ b[14];
assign g[14] = a[14] & b[14];
assign cg1[14] = g[14];
assign cp1[14] = p[14];
assign p[15] = a[15] ^ b[15];
assign g[15] = a[15] & b[15];
assign cg1[15] = (p[15] & g[14]) | g[15];
assign cp1[15] = p[15] & p[14];
assign p[16] = a[16] ^ b[16];
assign g[16] = a[16] & b[16];
assign cg1[16] = g[16];
assign cp1[16] = p[16];
assign p[17] = a[17] ^ b[17];
assign g[17] = a[17] & b[17];
assign cg1[17] = (p[17] & g[16]) | g[17];
assign cp1[17] = p[17] & p[16];
assign p[18] = a[18] ^ b[18];
assign g[18] = a[18] & b[18];
assign cg1[18] = g[18];
assign cp1[18] = p[18];
assign p[19] = a[19] ^ b[19];
assign g[19] = a[19] & b[19];
assign cg1[19] = (p[19] & g[18]) | g[19];
assign cp1[19] = p[19] & p[18];
assign p[20] = a[20] ^ b[20];
assign g[20] = a[20] & b[20];
assign cg1[20] = g[20];
assign cp1[20] = p[20];
assign p[21] = a[21] ^ b[21];
assign g[21] = a[21] & b[21];
assign cg1[21] = (p[21] & g[20]) | g[21];
assign cp1[21] = p[21] & p[20];
assign p[22] = a[22] ^ b[22];
assign g[22] = a[22] & b[22];
assign cg1[22] = g[22];
assign cp1[22] = p[22];
assign p[23] = a[23] ^ b[23];
assign g[23] = a[23] & b[23];
assign cg1[23] = (p[23] & g[22]) | g[23];
assign cp1[23] = p[23] & p[22];
assign p[24] = a[24] ^ b[24];
assign g[24] = a[24] & b[24];
assign cg1[24] = g[24];
assign cp1[24] = p[24];
assign p[25] = a[25] ^ b[25];
assign g[25] = a[25] & b[25];
assign cg1[25] = (p[25] & g[24]) | g[25];
assign cp1[25] = p[25] & p[24];
assign p[26] = a[26] ^ b[26];
assign g[26] = a[26] & b[26];
assign cg1[26] = g[26];
assign cp1[26] = p[26];
assign p[27] = a[27] ^ b[27];
assign g[27] = a[27] & b[27];
assign cg1[27] = (p[27] & g[26]) | g[27];
assign cp1[27] = p[27] & p[26];
assign p[28] = a[28] ^ b[28];
assign g[28] = a[28] & b[28];
assign cg1[28] = g[28];
assign cp1[28] = p[28];
assign p[29] = a[29] ^ b[29];
assign g[29] = a[29] & b[29];
assign cg1[29] = (p[29] & g[28]) | g[29];
assign cp1[29] = p[29] & p[28];
assign p[30] = a[30] ^ b[30];
assign g[30] = a[30] & b[30];
assign cg1[30] = g[30];
assign cp1[30] = p[30];
assign p[31] = a[31] ^ b[31];
assign g[31] = a[31] & b[31];
assign cg1[31] = (p[31] & g[30]) | g[31];
assign cp1[31] = p[31] & p[30];
// Carry Propagation
assign cp22 = cp1[2] & cp1[1];
assign cg22 = (cp1[2] & cg1[1]) | cg1[2];
assign cg23 = (cp1[3] & cg1[1]) | cg1[3];
assign cp23 = cp1[3] & cp1[1];
assign cg27 = (cp1[7] & cg1[5]) | cg1[7];
assign cp27 = cp1[7] & cp1[5];
assign cg34 = (cp1[4] & cg23) | cg1[4];
assign cp34 = cp1[4] & cp23;
assign cg35 = (cp1[5] & cg23) | cg1[5];
assign cp35 = cp1[5] & cp23;
assign cg36 = (cp1[6] & cg35) | cg1[6];
assign cp36 = cp1[6] & cp35;
assign cg37 = (cp27 & cg23) | cg27;
assign cp37 = cp27 & cp23;
assign cg211 = (cp1[11] & cg1[9]) | cg1[11];
assign cp211 = cp1[11] & cp1[9];
assign cg215 = (cp1[15] & cg1[11]) | cg1[15];
assign cp215 = cp1[15] & cp1[11];
assign cg219 = (cp1[19] & cg1[15]) | cg1[19];
assign cp219 = cp1[19] & cp1[15];
assign cg223 = (cp1[23] & cg1[19]) | cg1[23];
assign cp223 = cp1[23] & cp1[19];
assign cg227 = (cp1[27] & cg1[23]) | cg1[27];
assign cp227 = cp1[27] & cp1[23];
assign cg231 = (cp1[31] & cg1[27]) | cg1[31];
assign cp231 = cp1[31] & cp1[27];
assign cg315 = (cp215 & cg211) | cg215;
assign cp315 = cp215 & cp211;
assign cg319 = (cp219 & cg215) | cg219;
assign cp319 = cp219 & cp215;
assign cg323 = (cp223 & cg219) | cg223;
assign cp323 = cp223 & cp219;
assign cg327 = (cp227 & cg223) | cg227;
assign cp327 = cp227 & cp223;
assign cg331 = (cp231 & cg227) | cg231;
assign cp331 = cp231 & cp227;
assign cg411 = (cp211 & cg37) | cg211;
assign cp411 = cp211 & cp37;
assign cg415 = (cp315 & cg37) | cg315;
assign cp415 = cp315 & cp37;
assign cg419 = (cp319 & cg415) | cg319;
assign cp419 = cp319 & cp415;
assign cg423 = (cp323 & cg419) | cg323;
assign cp423 = cp323 & cp419;
assign cg427 = (cp327 & cg423) | cg327;
assign cp427 = cp327 & cp423;
assign cg431 = (cp331 & cg427) | cg331;
assign cp431 = cp331 & cp427;
assign cg59 = (cp1[9] & cg37) | cg1[9];
assign cp59 = cp1[9] & cp37;
assign cg513 = (cp1[13] & cg411) | cg1[13];
assign cp513 = cp1[13] & cp411;
assign cg517 = (cp1[17] & cg415) | cg1[17];
assign cp517 = cp1[17] & cp415;
assign cg521 = (cp1[21] & cg419) | cg1[21];
assign cp521 = cp1[21] & cp419;
assign cg525 = (cp1[25] & cg423) | cg1[25];
assign cp525 = cp1[25] & cp423;
assign cg529 = (cp1[29] & cg427) | cg1[29];
assign cp529 = cp1[29] & cp427;
assign cg68 = (cp1[8] & cg37) | cg1[8];
assign cp68 = cp1[8] & cp37;
assign cg610 = (cp1[10] & cg59) | cg1[10];
assign cp610 = cp1[10] & cp59;
assign cg612 = (cp1[12] & cg411) | cg1[12];
assign cp612 = cp1[12] & cp411;
assign cg614 = (cp1[14] & cg513) | cg1[14];
assign cp614 = cp1[14] & cp513;
assign cg616 = (cp1[16] & cg415) | cg1[16];
assign cp616 = cp1[16] & cp415;
assign cg618 = (cp1[18] & cg517) | cg1[18];
assign cp618 = cp1[18] & cp517;
assign cg620 = (cp1[20] & cg419) | cg1[20];
assign cp620 = cp1[20] & cp419;
assign cg622 = (cp1[22] & cg521) | cg1[22];
assign cp622 = cp1[22] & cp521;
assign cg624 = (cp1[24] & cg423) | cg1[24];
assign cp624 = cp1[24] & cp423;
assign cg626 = (cp1[26] & cg525) | cg1[26];
assign cp626 = cp1[26] & cp525;
assign cg628 = (cp1[28] & cg427) | cg1[28];
assign cp628 = cp1[28] & cp427;
assign cg630 = (cp1[30] & cg529) | cg1[30];
assign cp630 = cp1[30] & cp529;
// Sum Calculation
assign s = {(p ^ {cg630, cg529, cg628, cg427, cg626, cg525, cg624, cg423, cg622, cg521, cg620, cg419, cg618, cg517, cg616, cg415, cg614, cg513, cg612, cg411, cg610, cg59, cg68, cg37, cg36, cg35, cg34, cg23, cg22, cg1[1:0], 1'b0})};
assign sum = s;
assign carry_out = cg431;
endmodule
