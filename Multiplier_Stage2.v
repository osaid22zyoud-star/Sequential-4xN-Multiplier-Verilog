// Osaid Zyoud
// Sequential 4xN Multiplier Design
`timescale 1ns/1ps

module Carry_Look_Ahead_4bit(a,b,cin,sum,cout);
	input [3:0] a,b;
	input cin;
	output [3:0] sum;
	output cout;
	
	wire [3:0] p,g;
	wire [4:0] c;
	
	assign c[0]= cin;
	assign cout=c[4];
	
	genvar i;
	
	
	// Generate 
	generate
		for(i=0;i<4;i=i+1)
			XOR_G p(a[i],b[i],p[i]);
	endgenerate
	
	// Propagate 
	generate
		for(i=0;i<4;i=i+1)
			AND_G g(a[i],b[i],g[i]);
	endgenerate
	 
	// C1 = G0 + P0.C0
	wire t10;
	AND_G c1_and0(p[0],c[0],t10);
	OR_G c1_or0(g[0],t10,c[1]);
	
	
	// C2 = G1 + P1.G0 + P1.P0.C0
	wire t20,t21,t22,t23;
	AND_G c2_and0(p[1],g[0],t20);
	
	AND_G c2_and1(p[1],p[0],t21);
	AND_G c2_and2(t21,c[0],t22);
	
	OR_G c2_or0(g[1],t20,t23);
	
	OR_G c2_or1(t23,t22,c[2]);
	
	// C3 = G2+ P2.G1 + P2.P1.G0 + P2.P1.P0.C0
	wire t30,t31,t32,t33,t34,t35,t36;
	AND_G c2_and3(p[2],g[1],t30); 
	
	AND_G c2_and4(p[2],p[1],t31);
	AND_G c2_and5(t31,g[0],t32);
	
	AND_G c2_and6(t31,p[0],t33);
	AND_G c2_and7(t33,c[0],t34);
	
	OR_G c2_or2(g[2],t30,t35); 
	
	OR_G c2_or3(t35,t32,t36); 
	
	OR_G c2_or4(t36,t34,c[3]);
	
	// C4 = G3 + P3.G2+ P3.P2.G1 + P3.P2.P1.G0 + P3.P2.P1.P0.C0
	wire t40,t41,t42,t43,t44,t45,t46,t47,t48,t49;
	AND_G c2_and8(p[3],g[2],t40);
	
	AND_G c2_and9(p[3],p[2],t41);
	AND_G c2_and10(t41,g[1],t42);
	
	AND_G c2_and11(t41,p[1],t43);
	AND_G c2_and12(t43,g[0],t44);
	
	AND_G c2_and13(t43,p[0],t45);
	AND_G c2_and14(t45,c[0],t46); 
	
	OR_G c2_or5(g[3],t40,t47);	
	
	OR_G c2_or6(t47,t42,t48);
	
	OR_G c2_or7(t48,t44,t49);
	
	OR_G c2_or8(t49,t46,c[4]);
	
	generate
		for(i=0;i<4;i=i+1)
		   XOR_G s(p[i],c[i],sum[i]);
	endgenerate	 
endmodule

module Ripple_Adder_Gen_CLA(a,b,cin,sum,cout); 
	
	parameter n=32;
	input [n-1:0] a,b;
	input cin;
	output [n-1:0] sum;
	output cout;
	
	parameter m = n / 4;
	
	wire [m:0] c; 	 
	
	assign c[0]=cin;
	assign cout=c[m];
	
	genvar i;
	
	generate 
		for(i=0;i<m;i=i+1)
			Carry_Look_Ahead_4bit r1(.a(a[(4*i)+3:4*i]) , .b(b[(4*i)+3:4*i]) , .cin(c[i]) , .sum(sum[(4*i)+3:4*i]), .cout(c[i+1]));
	endgenerate

endmodule

module MULT_CORE_CLA(x,y,res);	
		
	parameter n =8;
	parameter m=n+4;
	parameter pw= ((m+3)/4)*4;
	

	input [3:0] x;
	input [n-1:0] y;
	output [m-1:0] res;
	
	wire [n-1:0] p0; 
	wire [n-1:0] p1;
	wire [n-1:0] p2;
	wire [n-1:0] p3;	
	
	wire [pw-1:0] pp0;
	wire [pw-1:0] pp1;
	wire [pw-1:0] pp2;
	wire [pw-1:0] pp3;
	
	wire [pw-1:0] s1;
	wire [pw-1:0] s2;
	wire [pw-1:0] s3;
	
	wire [3:0] c;
	genvar i;
	generate 
		for(i=0;i<n;i=i+1)begin
			AND_G a0(x[0],y[i],p0[i]);
			AND_G a1(x[1],y[i],p1[i]);
			AND_G a2(x[2],y[i],p2[i]);
			AND_G a3(x[3],y[i],p3[i]);
		end
	endgenerate
	
	

	assign pp0={{(pw-n){1'b0}}, p0};	
	assign pp1={{(pw-n-1){1'b0}}, p1, 1'b0};
	assign pp2={{(pw-n-2){1'b0}}, p2, 2'b00};
	assign pp3={{(pw-n-3){1'b0}}, p3, 3'b000};
	

	Ripple_Adder_Gen_CLA #(pw) add1(pp0,pp1,1'b0,s1,c[0]);
	Ripple_Adder_Gen_CLA #(pw) add2(s1,pp2,1'b0,s2,c[1]); 
	Ripple_Adder_Gen_CLA #(pw) add3(s2,pp3,1'b0,s3,c[2]);
	
	assign res=s3[m-1:0];

endmodule

module MULT_STG2(clk,rst,x,y,res);
 	parameter n=32;
	parameter m= n+4;
	
	input clk,rst;
	input [3:0] x;
	input [n-1:0] y;
	output [m-1:0] res;
	
	
	wire [3:0] x_reg;
	wire [n-1:0] y_reg;
	wire [m-1:0] res_wire;
	
	REG_n #(4) x_rege(.clk(clk),.rst(rst),.x(x),.y(x_reg));
	
	REG_n #(n) y_rege(.clk(clk),.rst(rst),.x(y),.y(y_reg));
	
	MULT_CORE_CLA #(n) m1(.x(x_reg),.y(y_reg),.res(res_wire));
	
	REG_n #(m) res_reg(.clk(clk),.rst(rst),.x(res_wire),.y(res));
endmodule

module MULT_CORE_CLA_Error(x,y,res);	
		
	parameter n =8;
	parameter m=n+4;
	parameter pw= ((m+3)/4)*4;
	

	input [3:0] x;
	input [n-1:0] y;
	output [m-1:0] res;
	
	wire [n-1:0] p0; 
	wire [n-1:0] p1;
	wire [n-1:0] p2;
	wire [n-1:0] p3;	
	
	wire [pw-1:0] pp0;
	wire [pw-1:0] pp1;
	wire [pw-1:0] pp2;
	wire [pw-1:0] pp3;
	
	wire [pw-1:0] s1;
	wire [pw-1:0] s2;
	wire [pw-1:0] s3;
	
	wire [3:0] c;
	genvar i;
	generate 
		for(i=0;i<n;i=i+1)begin
			AND_G a0(x[0],y[i],p0[i]);
			AND_G a1(x[1],y[i],p1[i]);
			AND_G a2(x[1],y[i],p2[i]);
			AND_G a3(x[3],y[i],p3[i]);
		end
	endgenerate
	
	

	assign pp0={{(pw-n){1'b0}}, p0};	
	assign pp1={{(pw-n-1){1'b0}}, p1, 1'b0};
	assign pp2={{(pw-n-2){1'b0}}, p2, 2'b00};
	assign pp3={{(pw-n-3){1'b0}}, p3, 3'b000};
	

	Ripple_Adder_Gen_CLA #(pw) add1(pp0,pp1,1'b0,s1,c[0]);
	Ripple_Adder_Gen_CLA #(pw) add2(s1,pp2,1'b0,s2,c[1]); 
	Ripple_Adder_Gen_CLA #(pw) add3(s2,pp3,1'b0,s3,c[2]);
	
	assign res=s3[m-1:0];

endmodule

module MULT_STG2_Error(clk,rst,x,y,res);
 	parameter n=32;
	parameter m= n+4;
	
	input clk,rst;
	input [3:0] x;
	input [n-1:0] y;
	output [m-1:0] res;
	
	
	wire [3:0] x_reg;
	wire [n-1:0] y_reg;
	wire [m-1:0] res_wire;
	
	REG_n #(4) x_rege(.clk(clk),.rst(rst),.x(x),.y(x_reg));
	
	REG_n #(n) y_rege(.clk(clk),.rst(rst),.x(y),.y(y_reg));
	
	MULT_CORE_CLA_Error #(n) m1(.x(x_reg),.y(y_reg),.res(res_wire));
	
	REG_n #(m) res_reg(.clk(clk),.rst(rst),.x(res_wire),.y(res));
endmodule
