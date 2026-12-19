// Osaid Zyoud
// Sequential 4xN Multiplier Design
`timescale 1ns/1ps

module INV_G(input a,output y);
	not #(3) (y,a);
endmodule

module NAND_G(input a,b,output y);
	nand #(5) (y,a,b);
endmodule

module NOR_G(input a,b,output y);
	nor #(5) (y,a,b);
endmodule

module AND_G(input a,b,output y);
	and #(7) (y,a,b);
endmodule

module OR_G(input a,b,output y);
	or #(6) (y,a,b);
endmodule

module XNOR_G(input a,b,output y);
	xnor #(11) (y,a,b);
endmodule

module XOR_G(input a,b,output y);
	xor #(8)(y,a,b);
endmodule

module FA(input a,b,cin,output sum,cout);	
	wire w1,w2,w3;
	
	XOR_G xor1(a,b,w1);
	XOR_G xor2(w1,cin,sum);
	AND_G and1 (a,b,w2);
	AND_G and2 (w1,cin,w3);
	OR_G  or1 (w3,w2,cout);
endmodule

module _4RCA(a,b,cin,sum,cout);	  
	
	input [3:0] a,b;
	input cin;
	output [3:0] sum;
	output cout;
	
	wire [4:0] c;
	
	assign c[0]=cin;
	assign cout=c[4];
	genvar i;
	generate
	for (i=0;i<4; i=i+1)begin: rca
		FA fa(.a(a[i]),.b(b[i]),.cin(c[i]),.sum(sum[i]),.cout(c[i+1]));	
		end
	endgenerate
endmodule

module Ripple_Adder_Gen(a,b,cin,sum,cout); 
	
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
			_4RCA r1(.a(a[(4*i)+3:4*i]) , .b(b[(4*i)+3:4*i]) , .cin(c[i]) , .sum(sum[(4*i)+3:4*i]), .cout(c[i+1]));
	endgenerate

endmodule

module MULT_CORE(x,y,res);	
		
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
	// Generate partial products for 4-bit x multiplied by n-bit y 
	genvar i;
	generate 
		for(i=0;i<n;i=i+1)begin
			AND_G a0(x[0],y[i],p0[i]);
			AND_G a1(x[1],y[i],p1[i]);
			AND_G a2(x[2],y[i],p2[i]);
			AND_G a3(x[3],y[i],p3[i]);
		end
	endgenerate
	
	
	// Shift partial products according to bit positon of x
	assign pp0={{(pw-n){1'b0}}, p0};	
	assign pp1={{(pw-n-1){1'b0}}, p1, 1'b0};
	assign pp2={{(pw-n-2){1'b0}}, p2, 2'b00};
	assign pp3={{(pw-n-3){1'b0}}, p3, 3'b000};
	
    // add shifted partial products to produce final multiplication result
	Ripple_Adder_Gen #(pw) add1(pp0,pp1,1'b0,s1,c[0]);
	Ripple_Adder_Gen #(pw) add2(s1,pp2,1'b0,s2,c[1]); 
	Ripple_Adder_Gen #(pw) add3(s2,pp3,1'b0,s3,c[2]);
	
	assign res=s3[m-1:0];

endmodule

module DFF(clk,rst, d,q);
	input clk,rst,d;
	output reg q;
	always @(posedge clk or posedge rst )begin 
		if (rst)
			q<=1'b0;
		else 
			q<=d;
	end 
endmodule

module REG_n(clk,rst,x,y); 
	parameter n=8;
	
	input clk, rst ;
	input [n-1:0] x;
	output [n-1:0] y; 
	
	genvar i;
	generate 
	 for(i=0;i<n;i=i+1)
		DFF dff(.clk(clk),.rst(rst),.d(x[i]),.q(y[i]));
	endgenerate
	
	
endmodule

module MULT_STG1(clk,rst,x,y,res);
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
	
	MULT_CORE #(n) m1(.x(x_reg),.y(y_reg),.res(res_wire));
	
	REG_n #(m) res_reg(.clk(clk),.rst(rst),.x(res_wire),.y(res));
endmodule

module MULT_CORE_Error(x,y,res);	
		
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
			
			// intentional error: p2 uses x[1] instead of x[2]
			//-------------------------
			AND_G a2(x[1],y[i],p2[i]);
			//-------------------------
			AND_G a3(x[3],y[i],p3[i]);
		end
	endgenerate
	
	

	assign pp0={{(pw-n){1'b0}}, p0};	
	assign pp1={{(pw-n-1){1'b0}}, p1, 1'b0};
	assign pp2={{(pw-n-2){1'b0}}, p2, 2'b00};
	assign pp3={{(pw-n-3){1'b0}}, p3, 3'b000};
	

	Ripple_Adder_Gen #(pw) add1(pp0,pp1,1'b0,s1,c[0]);
	Ripple_Adder_Gen #(pw) add2(s1,pp2,1'b0,s2,c[1]); 
	Ripple_Adder_Gen #(pw) add3(s2,pp3,1'b0,s3,c[2]);
	
	assign res=s3[m-1:0];

endmodule

module MULT_STG1_Error(clk,rst,x,y,res);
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
	
	MULT_CORE_Error #(n) m1(.x(x_reg),.y(y_reg),.res(res_wire));
	
	REG_n #(m) res_reg(.clk(clk),.rst(rst),.x(res_wire),.y(res));
endmodule
