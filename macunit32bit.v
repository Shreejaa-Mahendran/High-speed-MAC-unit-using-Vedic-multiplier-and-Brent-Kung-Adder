module macunit32bit(
	input clk,rst,
	input [31:0]a,b,
	output [63:0]acc_out,
	output wire [63:0]mult_out,
	output wire [63:0]add_out);
	
	
	multiplier mul(a,b,mult_out);
	adder add(mult_out,acc_out,add_out);
	accum pipo(add_out,clk,rst,acc_out);
endmodule
	
	
	module adder(
		input [63:0]a,b,
		output [63:0]sum
		);
		//assign sum = a+b;
		brentkung64 bkadd(a,b,sum);
	endmodule
	
	 module multiplier(
		input [31:0]a,b,
		output[63:0]product);
		//assign product=a*b;
		vedic32x32 vedicmul(a,b,product);
	endmodule
	
	module accum(
		 input [63:0] RIN,
		 input clk,
		 input rst,
		 output reg [63:0] ROUT
	);

	always @(posedge clk) begin
		 if (rst)
			  ROUT <= 64'd0;
		 else
			  ROUT <= RIN;
	end

	endmodule
	//////////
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
//////////////
module brentkung64(
    input [63:0] a,
    input [63:0] b,
    output [63:0] sum,
    output carry_out
);
    wire [63:0] p;
    wire [63:0] g;
    wire [63:0] cp1;
    wire [63:0] cg1;
    
    // Level 2 wires
    wire cp21, cg21;
    wire cp22, cg22;
    wire cp23, cg23;
    wire cp24, cg24;
    wire cp25, cg25;
    wire cp26, cg26;
    wire cp27, cg27;
    wire cp28, cg28;
    wire cp29, cg29;
    wire cp210, cg210;
    wire cp211, cg211;
    wire cp212, cg212;
    wire cp213, cg213;
    wire cp214, cg214;
    wire cp215, cg215;
    wire cp216, cg216;
    wire cp217, cg217;
    wire cp218, cg218;
    wire cp219, cg219;
    wire cp220, cg220;
    wire cp221, cg221;
    wire cp222, cg222;
    wire cp223, cg223;
    wire cp224, cg224;
    wire cp225, cg225;
    wire cp226, cg226;
    wire cp227, cg227;
    wire cp228, cg228;
    wire cp229, cg229;
    wire cp230, cg230;
    wire cp231, cg231;
    wire cp232, cg232;
    wire cp233, cg233;
    wire cp234, cg234;
    wire cp235, cg235;
    wire cp236, cg236;
    wire cp237, cg237;
    wire cp238, cg238;
    wire cp239, cg239;
    wire cp240, cg240;
    wire cp241, cg241;
    wire cp242, cg242;
    wire cp243, cg243;
    wire cp244, cg244;
    wire cp245, cg245;
    wire cp246, cg246;
    wire cp247, cg247;
    wire cp248, cg248;
    wire cp249, cg249;
    wire cp250, cg250;
    wire cp251, cg251;
    wire cp252, cg252;
    wire cp253, cg253;
    wire cp254, cg254;
    wire cp255, cg255;
    wire cp256, cg256;
    wire cp257, cg257;
    wire cp258, cg258;
    wire cp259, cg259;
    wire cp260, cg260;
    wire cp261, cg261;
    wire cp262, cg262;
    wire cp263, cg263;
    
    // Level 3 wires
    wire cp31, cg31;
    wire cp33, cg33;
    wire cp35, cg35;
    wire cp37, cg37;
    wire cp39, cg39;
    wire cp311, cg311;
    wire cp313, cg313;
    wire cp315, cg315;
    wire cp317, cg317;
    wire cp319, cg319;
    wire cp321, cg321;
    wire cp323, cg323;
    wire cp325, cg325;
    wire cp327, cg327;
    wire cp329, cg329;
    wire cp331, cg331;
    wire cp333, cg333;
    wire cp335, cg335;
    wire cp337, cg337;
    wire cp339, cg339;
    wire cp341, cg341;
    wire cp343, cg343;
    wire cp345, cg345;
    wire cp347, cg347;
    wire cp349, cg349;
    wire cp351, cg351;
    wire cp353, cg353;
    wire cp355, cg355;
    wire cp357, cg357;
    wire cp359, cg359;
    wire cp361, cg361;
    wire cp363, cg363;
    
    // Level 4 wires
    wire cp47, cg47;
    wire cp415, cg415;
    wire cp423, cg423;
    wire cp431, cg431;
    wire cp439, cg439;
    wire cp447, cg447;
    wire cp455, cg455;
    wire cp463, cg463;
    
    // Level 5 wires
    wire cp515, cg515;
    wire cp531, cg531;
    wire cp547, cg547;
    wire cp563, cg563;
    
    // Level 6 wires
    wire cp631, cg631;
    wire cp663, cg663;
    
    // Additional carry propagation wires needed for 64-bit
    wire [63:1] c; // Carries for each bit position
    
    // First Level - Generate initial P and G
    
    // Bits 0-7 (same as original)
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
    
    // Bits 8-15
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
    assign cg1[11] = (p[11] & g[10]) | g[11];
    assign cp1[11] = p[11] & p[10];
    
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
    
    // Bits 16-23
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
    
    // Bits 24-31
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
    
    // Bits 32-39
    assign p[32] = a[32] ^ b[32];
    assign g[32] = a[32] & b[32];
    assign cg1[32] = g[32];
    assign cp1[32] = p[32];
    
    assign p[33] = a[33] ^ b[33];
    assign g[33] = a[33] & b[33];
    assign cg1[33] = (p[33] & g[32]) | g[33];
    assign cp1[33] = p[33] & p[32];
    
    assign p[34] = a[34] ^ b[34];
    assign g[34] = a[34] & b[34];
    assign cg1[34] = g[34];
    assign cp1[34] = p[34];
    
    assign p[35] = a[35] ^ b[35];
    assign g[35] = a[35] & b[35];
    assign cg1[35] = (p[35] & g[34]) | g[35];
    assign cp1[35] = p[35] & p[34];
    
    assign p[36] = a[36] ^ b[36];
    assign g[36] = a[36] & b[36];
    assign cg1[36] = g[36];
    assign cp1[36] = p[36];
    
    assign p[37] = a[37] ^ b[37];
    assign g[37] = a[37] & b[37];
    assign cg1[37] = (p[37] & g[36]) | g[37];
    assign cp1[37] = p[37] & p[36];
    
    assign p[38] = a[38] ^ b[38];
    assign g[38] = a[38] & b[38];
    assign cg1[38] = g[38];
    assign cp1[38] = p[38];
    
    assign p[39] = a[39] ^ b[39];
    assign g[39] = a[39] & b[39];
    assign cg1[39] = (p[39] & g[38]) | g[39];
    assign cp1[39] = p[39] & p[38];
    
    // Bits 40-47
    assign p[40] = a[40] ^ b[40];
    assign g[40] = a[40] & b[40];
    assign cg1[40] = g[40];
    assign cp1[40] = p[40];
    
    assign p[41] = a[41] ^ b[41];
    assign g[41] = a[41] & b[41];
    assign cg1[41] = (p[41] & g[40]) | g[41];
    assign cp1[41] = p[41] & p[40];
    
    assign p[42] = a[42] ^ b[42];
    assign g[42] = a[42] & b[42];
    assign cg1[42] = g[42];
    assign cp1[42] = p[42];
    
    assign p[43] = a[43] ^ b[43];
    assign g[43] = a[43] & b[43];
    assign cg1[43] = (p[43] & g[42]) | g[43];
    assign cp1[43] = p[43] & p[42];
    
    assign p[44] = a[44] ^ b[44];
    assign g[44] = a[44] & b[44];
    assign cg1[44] = g[44];
    assign cp1[44] = p[44];
    
    assign p[45] = a[45] ^ b[45];
    assign g[45] = a[45] & b[45];
    assign cg1[45] = (p[45] & g[44]) | g[45];
    assign cp1[45] = p[45] & p[44];
    
    assign p[46] = a[46] ^ b[46];
    assign g[46] = a[46] & b[46];
    assign cg1[46] = g[46];
    assign cp1[46] = p[46];
    
    assign p[47] = a[47] ^ b[47];
    assign g[47] = a[47] & b[47];
    assign cg1[47] = (p[47] & g[46]) | g[47];
    assign cp1[47] = p[47] & p[46];
    
    // Bits 48-55
    assign p[48] = a[48] ^ b[48];
    assign g[48] = a[48] & b[48];
    assign cg1[48] = g[48];
    assign cp1[48] = p[48];
    
    assign p[49] = a[49] ^ b[49];
    assign g[49] = a[49] & b[49];
    assign cg1[49] = (p[49] & g[48]) | g[49];
    assign cp1[49] = p[49] & p[48];
    
    assign p[50] = a[50] ^ b[50];
    assign g[50] = a[50] & b[50];
    assign cg1[50] = g[50];
    assign cp1[50] = p[50];
    
    assign p[51] = a[51] ^ b[51];
    assign g[51] = a[51] & b[51];
    assign cg1[51] = (p[51] & g[50]) | g[51];
    assign cp1[51] = p[51] & p[50];
    
    assign p[52] = a[52] ^ b[52];
    assign g[52] = a[52] & b[52];
    assign cg1[52] = g[52];
    assign cp1[52] = p[52];
    
    assign p[53] = a[53] ^ b[53];
    assign g[53] = a[53] & b[53];
    assign cg1[53] = (p[53] & g[52]) | g[53];
    assign cp1[53] = p[53] & p[52];
    
    assign p[54] = a[54] ^ b[54];
    assign g[54] = a[54] & b[54];
    assign cg1[54] = g[54];
    assign cp1[54] = p[54];
    
    assign p[55] = a[55] ^ b[55];
    assign g[55] = a[55] & b[55];
    assign cg1[55] = (p[55] & g[54]) | g[55];
    assign cp1[55] = p[55] & p[54];
    
    // Bits 56-63
    assign p[56] = a[56] ^ b[56];
    assign g[56] = a[56] & b[56];
    assign cg1[56] = g[56];
    assign cp1[56] = p[56];
    
    assign p[57] = a[57] ^ b[57];
    assign g[57] = a[57] & b[57];
    assign cg1[57] = (p[57] & g[56]) | g[57];
    assign cp1[57] = p[57] & p[56];
    
    assign p[58] = a[58] ^ b[58];
    assign g[58] = a[58] & b[58];
    assign cg1[58] = g[58];
    assign cp1[58] = p[58];
    
    assign p[59] = a[59] ^ b[59];
    assign g[59] = a[59] & b[59];
    assign cg1[59] = (p[59] & g[58]) | g[59];
    assign cp1[59] = p[59] & p[58];
    
    assign p[60] = a[60] ^ b[60];
    assign g[60] = a[60] & b[60];
    assign cg1[60] = g[60];
    assign cp1[60] = p[60];
    
    assign p[61] = a[61] ^ b[61];
    assign g[61] = a[61] & b[61];
    assign cg1[61] = (p[61] & g[60]) | g[61];
    assign cp1[61] = p[61] & p[60];
    
    assign p[62] = a[62] ^ b[62];
    assign g[62] = a[62] & b[62];
    assign cg1[62] = g[62];
    assign cp1[62] = p[62];
    
    assign p[63] = a[63] ^ b[63];
    assign g[63] = a[63] & b[63];
    assign cg1[63] = (p[63] & g[62]) | g[63];
    assign cp1[63] = p[63] & p[62];
    
    // Level 2 Carry Propagation
    // Original level 2 wires
    assign cp21 = cp1[1]; // Not used but keeping to preserve pattern
    assign cg21 = cg1[1]; // Not used but keeping to preserve pattern
    
    assign cp22 = cp1[2] & cp1[1];
    assign cg22 = (cp1[2] & cg1[1]) | cg1[2];
    
    assign cp23 = cp1[3] & cp1[1];
    assign cg23 = (cp1[3] & cg1[1]) | cg1[3];
    
    // Additional level 2 wires for 64-bit
    assign cp24 = cp1[4] & cp1[3];
    assign cg24 = (cp1[4] & cg1[3]) | cg1[4];
    
    assign cp25 = cp1[5] & cp1[3];
    assign cg25 = (cp1[5] & cg1[3]) | cg1[5];
    
    assign cp26 = cp1[6] & cp1[5];
    assign cg26 = (cp1[6] & cg1[5]) | cg1[6];
    
    assign cp27 = cp1[7] & cp1[5];
    assign cg27 = (cp1[7] & cg1[5]) | cg1[7];
    
    assign cp28 = cp1[8] & cp1[7];
    assign cg28 = (cp1[8] & cg1[7]) | cg1[8];
    
    assign cp29 = cp1[9] & cp1[7];
    assign cg29 = (cp1[9] & cg1[7]) | cg1[9];
    
    assign cp210 = cp1[10] & cp1[9];
    assign cg210 = (cp1[10] & cg1[9]) | cg1[10];
    
    assign cp211 = cp1[11] & cp1[9];
    assign cg211 = (cp1[11] & cg1[9]) | cg1[11];
    
    assign cp212 = cp1[12] & cp1[11];
    assign cg212 = (cp1[12] & cg1[11]) | cg1[12];
    
    assign cp213 = cp1[13] & cp1[11];
    assign cg213 = (cp1[13] & cg1[11]) | cg1[13];
    
    assign cp214 = cp1[14] & cp1[13];
    assign cg214 = (cp1[14] & cg1[13]) | cg1[14];
    
    assign cp215 = cp1[15] & cp1[13];
    assign cg215 = (cp1[15] & cg1[13]) | cg1[15];
    
    assign cp216 = cp1[16] & cp1[15];
    assign cg216 = (cp1[16] & cg1[15]) | cg1[16];
    
    assign cp217 = cp1[17] & cp1[15];
    assign cg217 = (cp1[17] & cg1[15]) | cg1[17];
    
    assign cp218 = cp1[18] & cp1[17];
    assign cg218 = (cp1[18] & cg1[17]) | cg1[18];
    
    assign cp219 = cp1[19] & cp1[17];
    assign cg219 = (cp1[19] & cg1[17]) | cg1[19];
    
    assign cp220 = cp1[20] & cp1[19];
    assign cg220 = (cp1[20] & cg1[19]) | cg1[20];
    
    assign cp221 = cp1[21] & cp1[19];
    assign cg221 = (cp1[21] & cg1[19]) | cg1[21];
    
    assign cp222 = cp1[22] & cp1[21];
    assign cg222 = (cp1[22] & cg1[21]) | cg1[22];
    
    assign cp223 = cp1[23] & cp1[21];
    assign cg223 = (cp1[23] & cg1[21]) | cg1[23];
    
    assign cp224 = cp1[24] & cp1[23];
    assign cg224 = (cp1[24] & cg1[23]) | cg1[24];
    
    assign cp225 = cp1[25] & cp1[23];
    assign cg225 = (cp1[25] & cg1[23]) | cg1[25];
    
    assign cp226 = cp1[26] & cp1[25];
    assign cg226 = (cp1[26] & cg1[25]) | cg1[26];
    
    assign cp227 = cp1[27] & cp1[25];
    assign cg227 = (cp1[27] & cg1[25]) | cg1[27];
    
    assign cp228 = cp1[28] & cp1[27];
    assign cg228 = (cp1[28] & cg1[27]) | cg1[28];
    
    assign cp229 = cp1[29] & cp1[27];
    assign cg229 = (cp1[29] & cg1[27]) | cg1[29];
    
    assign cp230 = cp1[30] & cp1[29];
    assign cg230 = (cp1[30] & cg1[29]) | cg1[30];
    
    assign cp231 = cp1[31] & cp1[29];
    assign cg231 = (cp1[31] & cg1[29]) | cg1[31];
    
    // Level 2 wires for bits 32-63
    assign cp232 = cp1[32] & cp1[31];
    assign cg232 = (cp1[32] & cg1[31]) | cg1[32];
    
    assign cp233 = cp1[33] & cp1[31];
    assign cg233 = (cp1[33] & cg1[31]) | cg1[33];
    
    assign cp234 = cp1[34] & cp1[33];
    assign cg234 = (cp1[34] & cg1[33]) | cg1[34];
    
    assign cp235 = cp1[35] & cp1[33];
    assign cg235 = (cp1[35] & cg1[33]) | cg1[35];
    
    assign cp236 = cp1[36] & cp1[35];
    assign cg236 = (cp1[36] & cg1[35]) | cg1[36];
    
    assign cp237 = cp1[37] & cp1[35];
    assign cg237 = (cp1[37] & cg1[35]) | cg1[37];
    
    assign cp238 = cp1[38] & cp1[37];
    assign cg238 = (cp1[38] & cg1[37]) | cg1[38];
    
    assign cp239 = cp1[39] & cp1[37];
    assign cg239 = (cp1[39] & cg1[37]) | cg1[39];
    
    assign cp240 = cp1[40] & cp1[39];
    assign cg240 = (cp1[40] & cg1[39]) | cg1[40];
    
    assign cp241 = cp1[41] & cp1[39];
    assign cg241 = (cp1[41] & cg1[39]) | cg1[41];
    
    assign cp242 = cp1[42] & cp1[41];
    assign cg242 = (cp1[42] & cg1[41]) | cg1[42];
    
    assign cp243 = cp1[43] & cp1[41];
    assign cg243 = (cp1[43] & cg1[41]) | cg1[43];
    
    assign cp244 = cp1[44] & cp1[43];
    assign cg244 = (cp1[44] & cg1[43]) | cg1[44];
    
    
	assign cp245 = cp1[45] & cp1[43];
	assign cg245 = (cp1[45] & cg1[43]) | cg1[45];

	assign cp246 = cp1[46] & cp1[45];
	assign cg246 = (cp1[46] & cg1[45]) | cg1[46];

	assign cp247 = cp1[47] & cp1[45];
	assign cg247 = (cp1[47] & cg1[45]) | cg1[47];

	assign cp248 = cp1[48] & cp1[47];
	assign cg248 = (cp1[48] & cg1[47]) | cg1[48];

	assign cp249 = cp1[49] & cp1[47];
	assign cg249 = (cp1[49] & cg1[47]) | cg1[49];

	assign cp250 = cp1[50] & cp1[49];
	assign cg250 = (cp1[50] & cg1[49]) | cg1[50];

	assign cp251 = cp1[51] & cp1[49];
	assign cg251 = (cp1[51] & cg1[49]) | cg1[51];

	assign cp252 = cp1[52] & cp1[51];
	assign cg252 = (cp1[52] & cg1[51]) | cg1[52];

	assign cp253 = cp1[53] & cp1[51];
	assign cg253 = (cp1[53] & cg1[51]) | cg1[53];

	assign cp254 = cp1[54] & cp1[53];
	assign cg254 = (cp1[54] & cg1[53]) | cg1[54];

	assign cp255 = cp1[55] & cp1[53];
	assign cg255 = (cp1[55] & cg1[53]) | cg1[55];

	assign cp256 = cp1[56] & cp1[55];
	assign cg256 = (cp1[56] & cg1[55]) | cg1[56];

	assign cp257 = cp1[57] & cp1[55];
	assign cg257 = (cp1[57] & cg1[55]) | cg1[57];

	assign cp258 = cp1[58] & cp1[57];
	assign cg258 = (cp1[58] & cg1[57]) | cg1[58];

	assign cp259 = cp1[59] & cp1[57];
	assign cg259 = (cp1[59] & cg1[57]) | cg1[59];

	assign cp260 = cp1[60] & cp1[59];
	assign cg260 = (cp1[60] & cg1[59]) | cg1[60];

	assign cp261 = cp1[61] & cp1[59];
	assign cg261 = (cp1[61] & cg1[59]) | cg1[61];

	assign cp262 = cp1[62] & cp1[61];
	assign cg262 = (cp1[62] & cg1[61]) | cg1[62];

	assign cp263 = cp1[63] & cp1[61];
	assign cg263 = (cp1[63] & cg1[61]) | cg1[63];

	// Level 3 Carry Propagation
	assign cp31 = cp22;
	assign cg31 = cg22;

	assign cp33 = cp23 & cp22;
	assign cg33 = (cp23 & cg22) | cg23;

	assign cp35 = cp25 & cp24;
	assign cg35 = (cp25 & cg24) | cg25;

	assign cp37 = cp27 & cp26;
	assign cg37 = (cp27 & cg26) | cg27;

	assign cp39 = cp29 & cp28;
	assign cg39 = (cp29 & cg28) | cg29;

	assign cp311 = cp211 & cp210;
	assign cg311 = (cp211 & cg210) | cg211;

	assign cp313 = cp213 & cp212;
	assign cg313 = (cp213 & cg212) | cg213;

	assign cp315 = cp215 & cp214;
	assign cg315 = (cp215 & cg214) | cg215;

	assign cp317 = cp217 & cp216;
	assign cg317 = (cp217 & cg216) | cg217;

	assign cp319 = cp219 & cp218;
	assign cg319 = (cp219 & cg218) | cg219;

	assign cp321 = cp221 & cp220;
	assign cg321 = (cp221 & cg220) | cg221;

	assign cp323 = cp223 & cp222;
	assign cg323 = (cp223 & cg222) | cg223;

	assign cp325 = cp225 & cp224;
	assign cg325 = (cp225 & cg224) | cg225;

	assign cp327 = cp227 & cp226;
	assign cg327 = (cp227 & cg226) | cg227;

	assign cp329 = cp229 & cp228;
	assign cg329 = (cp229 & cg228) | cg229;

	assign cp331 = cp231 & cp230;
	assign cg331 = (cp231 & cg230) | cg231;

	assign cp333 = cp233 & cp232;
	assign cg333 = (cp233 & cg232) | cg233;

	assign cp335 = cp235 & cp234;
	assign cg335 = (cp235 & cg234) | cg235;

	assign cp337 = cp237 & cp236;
	assign cg337 = (cp237 & cg236) | cg237;

	assign cp339 = cp239 & cp238;
	assign cg339 = (cp239 & cg238) | cg239;

	assign cp341 = cp241 & cp240;
	assign cg341 = (cp241 & cg240) | cg241;

	assign cp343 = cp243 & cp242;
	assign cg343 = (cp243 & cg242) | cg243;

	assign cp345 = cp245 & cp244;
	assign cg345 = (cp245 & cg244) | cg245;

	assign cp347 = cp247 & cp246;
	assign cg347 = (cp247 & cg246) | cg247;

	assign cp349 = cp249 & cp248;
	assign cg349 = (cp249 & cg248) | cg249;

	assign cp351 = cp251 & cp250;
	assign cg351 = (cp251 & cg250) | cg251;

	assign cp353 = cp253 & cp252;
	assign cg353 = (cp253 & cg252) | cg253;

	assign cp355 = cp255 & cp254;
	assign cg355 = (cp255 & cg254) | cg255;

	assign cp357 = cp257 & cp256;
	assign cg357 = (cp257 & cg256) | cg257;

	assign cp359 = cp259 & cp258;
	assign cg359 = (cp259 & cg258) | cg259;

	assign cp361 = cp261 & cp260;
	assign cg361 = (cp261 & cg260) | cg261;

	assign cp363 = cp263 & cp262;
	assign cg363 = (cp263 & cg262) | cg263;

	// Level 4 Carry Propagation
	assign cp47 = cp37 & cp33;
	assign cg47 = (cp37 & cg33) | cg37;

	assign cp415 = cp315 & cp311;
	assign cg415 = (cp315 & cg311) | cg315;

	assign cp423 = cp323 & cp319;
	assign cg423 = (cp323 & cg319) | cg323;

	assign cp431 = cp331 & cp327;
	assign cg431 = (cp331 & cg327) | cg331;

	assign cp439 = cp339 & cp335;
	assign cg439 = (cp339 & cg335) | cg339;

	assign cp447 = cp347 & cp343;
	assign cg447 = (cp347 & cg343) | cg347;

	assign cp455 = cp355 & cp351;
	assign cg455 = (cp355 & cg351) | cg355;

	assign cp463 = cp363 & cp359;
	assign cg463 = (cp363 & cg359) | cg363;

	// Level 5 Carry Propagation
	assign cp515 = cp415 & cp47;
	assign cg515 = (cp415 & cg47) | cg415;

	assign cp531 = cp431 & cp423;
	assign cg531 = (cp431 & cg423) | cg431;

	assign cp547 = cp447 & cp439;
	assign cg547 = (cp447 & cg439) | cg447;

	assign cp563 = cp463 & cp455;
	assign cg563 = (cp463 & cg455) | cg463;

	// Level 6 Carry Propagation
	assign cp631 = cp531 & cp515;
	assign cg631 = (cp531 & cg515) | cg531;

	assign cp663 = cp563 & cp547;
	assign cg663 = (cp563 & cg547) | cg563;

	// Generate carries for each bit position
	assign c[1] = cg1[0];
	assign c[2] = cg21;
	assign c[3] = cg22;
	assign c[4] = cg33;
	assign c[5] = cg24;
	assign c[6] = cg35;
	assign c[7] = cg26;
	assign c[8] = cg47;
	assign c[9] = cg28;
	assign c[10] = cg39;
	assign c[11] = cg210;
	assign c[12] = cg311;
	assign c[13] = cg212;
	assign c[14] = cg313;
	assign c[15] = cg214;
	assign c[16] = cg515;
	assign c[17] = cg216;
	assign c[18] = cg317;
	assign c[19] = cg218;
	assign c[20] = cg319;
	assign c[21] = cg220;
	assign c[22] = cg321;
	assign c[23] = cg222;
	assign c[24] = cg423;
	assign c[25] = cg224;
	assign c[26] = cg325;
	assign c[27] = cg226;
	assign c[28] = cg327;
	assign c[29] = cg228;
	assign c[30] = cg329;
	assign c[31] = cg230;
	assign c[32] = cg631;
	assign c[33] = cg232;
	assign c[34] = cg333;
	assign c[35] = cg234;
	assign c[36] = cg335;
	assign c[37] = cg236;
	assign c[38] = cg337;
	assign c[39] = cg238;
	assign c[40] = cg439;
	assign c[41] = cg240;
	assign c[42] = cg341;
	assign c[43] = cg242;
	assign c[44] = cg343;
	assign c[45] = cg244;
	assign c[46] = cg345;
	assign c[47] = cg246;
	assign c[48] = cg547;
	assign c[49] = cg248;
	assign c[50] = cg349;
	assign c[51] = cg250;
	assign c[52] = cg351;
	assign c[53] = cg252;
	assign c[54] = cg353;
	assign c[55] = cg254;
	assign c[56] = cg455;
	assign c[57] = cg256;
	assign c[58] = cg357;
	assign c[59] = cg258;
	assign c[60] = cg359;
	assign c[61] = cg260;
	assign c[62] = cg361;
	assign c[63] = cg262;

	// Calculate final sum and carry out
	// Calculate final sum and carry out
	assign sum[0] = p[0];
	assign sum[1] = p[1] ^ c[1];
	assign sum[2] = p[2] ^ c[2];
	assign sum[3] = p[3] ^ c[3];
	assign sum[4] = p[4] ^ c[4];
	assign sum[5] = p[5] ^ c[5];
	assign sum[6] = p[6] ^ c[6];
	assign sum[7] = p[7] ^ c[7];
	assign sum[8] = p[8] ^ c[8];
	assign sum[9] = p[9] ^ c[9];
	assign sum[10] = p[10] ^ c[10];
	assign sum[11] = p[11] ^ c[11];
	assign sum[12] = p[12] ^ c[12];
	assign sum[13] = p[13] ^ c[13];
	assign sum[14] = p[14] ^ c[14];
	assign sum[15] = p[15] ^ c[15];
	assign sum[16] = p[16] ^ c[16];
	assign sum[17] = p[17] ^ c[17];
	assign sum[18] = p[18] ^ c[18];
	assign sum[19] = p[19] ^ c[19];
	assign sum[20] = p[20] ^ c[20];
	assign sum[21] = p[21] ^ c[21];
	assign sum[22] = p[22] ^ c[22];
	assign sum[23] = p[23] ^ c[23];
	assign sum[24] = p[24] ^ c[24];
	assign sum[25] = p[25] ^ c[25];
	assign sum[26] = p[26] ^ c[26];
	assign sum[27] = p[27] ^ c[27];
	assign sum[28] = p[28] ^ c[28];
	assign sum[29] = p[29] ^ c[29];
	assign sum[30] = p[30] ^ c[30];
	assign sum[31] = p[31] ^ c[31];
	assign sum[32] = p[32] ^ c[32];
	assign sum[33] = p[33] ^ c[33];
	assign sum[34] = p[34] ^ c[34];
	assign sum[35] = p[35] ^ c[35];
	assign sum[36] = p[36] ^ c[36];
	assign sum[37] = p[37] ^ c[37];
	assign sum[38] = p[38] ^ c[38];
	assign sum[39] = p[39] ^ c[39];
	assign sum[40] = p[40] ^ c[40];
	assign sum[41] = p[41] ^ c[41];
	assign sum[42] = p[42] ^ c[42];
	assign sum[43] = p[43] ^ c[43];
	assign sum[44] = p[44] ^ c[44];
	assign sum[45] = p[45] ^ c[45];
	assign sum[46] = p[46] ^ c[46];
	assign sum[47] = p[47] ^ c[47];
	assign sum[48] = p[48] ^ c[48];
	assign sum[49] = p[49] ^ c[49];
	assign sum[50] = p[50] ^ c[50];
	assign sum[51] = p[51] ^ c[51];
	assign sum[52] = p[52] ^ c[52];
	assign sum[53] = p[53] ^ c[53];
	assign sum[54] = p[54] ^ c[54];
	assign sum[55] = p[55] ^ c[55];
	assign sum[56] = p[56] ^ c[56];
	assign sum[57] = p[57] ^ c[57];
	assign sum[58] = p[58] ^ c[58];
	assign sum[59] = p[59] ^ c[59];
	assign sum[60] = p[60] ^ c[60];
	assign sum[61] = p[61] ^ c[61];
	assign sum[62] = p[62] ^ c[62];
	assign sum[63] = p[63] ^ c[63];

	assign carry_out = (cp263 & c[63]) | cg263;

	endmodule
	//////////

	