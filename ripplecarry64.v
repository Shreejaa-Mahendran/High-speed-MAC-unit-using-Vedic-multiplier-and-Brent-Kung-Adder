module ripplecarry64(a,b,sum);
input [63:0] a,b;
//input cin;
output [64:0] sum;
//output cout;
wire c1,c2,c3;
ripplecarryadder16 rca1 (a[15:0],b[15:0],1'b0,sum[15:0],c1);
ripplecarryadder16 rca2 (a[31:16],b[31:16],c1,sum[31:16],c2);
ripplecarryadder16 rca3 (a[47:32],b[47:32],c2,sum[47:32],c3);
ripplecarryadder16 rca4 (a[63:48],b[63:48],c3,sum[63:48],sum[64]);
endmodule


module ripplecarryadder16(a, b, cin,sum, cout);
input [15:0] a,b;
input cin;
output [15:0] sum;
output cout;
wire c1,c2,c3;
ripplecarryadder rca1 (a[3:0],b[3:0],cin,sum[3:0],c1);
ripplecarryadder rca2 (a[7:4],b[7:4],c1,sum[7:4],c2);
ripplecarryadder rca3 (a[11:8],b[11:8],c2,sum[11:8],c3);
ripplecarryadder rca4 (a[15:12],b[15:12],c3,sum[15:12],cout);
endmodule


module ripplecarryadder(A,B,Cin,sum,cout);
input [3:0]A,B;
input Cin;
output [3:0]sum;
output cout;
wire w1,w2,w3;
full_adder fa1(A[0],B[0],Cin,sum[0],w1);
full_adder fa2(A[1],B[1],w1,sum[1],w2);
full_adder fa3(A[2],B[2],w2,sum[2],w3);
full_adder fa4(A[3],B[3],w3,sum[3],cout);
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
