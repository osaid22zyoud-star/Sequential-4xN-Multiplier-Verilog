// Osaid Zyoud
// Sequential 4xN Multiplier Design
`timescale 1ns/1ps

module TB_MULT_STG1;   
	
	parameter n =8;
	parameter m=n+4;
	reg clk ;
	reg rst ;
	reg [3:0] x;
	reg [n-1:0] y;
	wire [m-1:0] res;	
	
	integer i,j,e;
	reg [m-1:0] expected; 
	
	MULT_STG1  #(n)t1(.clk(clk), .rst(rst), .x(x), .y(y), .res(res));
	
	always #500 clk =~clk;	 

	initial begin 
		clk=0;rst=1;x=0;y=0;e=0;		
		#1000;	
		rst =0;
		// test all possible value of x and y for n=8
		for (i=0;i<16;i=i+1)begin	 //0->15 becuse x 4_bit
			for(j=0;j<(1<<n);j=j+1)begin	// 0->(2^n)-1becuse x n_bit	 
				x=i;
				y=j;
				expected=i*j;
				#2000;
				if (res !=expected )begin  
	
				$display("Error: x=%d y=%d res=%d expected=%d time=%d",i,j,res,expected,$time);
				e=e+1;
			end					
					
			end			
		end
        if(e == 0)
			$display("All tests passed successfully.");
     	else 
			$display("Number of errors = %d",e);		
		$finish;
	end	 	
endmodule

module TB_MULT_STG1_Error;   
	
	parameter n =8;
	parameter m=n+4;
	reg clk ;
	reg rst ;
	reg [3:0] x;
	reg [n-1:0] y;
	wire [m-1:0] res;	
	
	integer i,j,e;
	reg [m-1:0] expected; 
	
	MULT_STG1_Error #(n)t1(.clk(clk), .rst(rst), .x(x), .y(y), .res(res));
	
	always #500 clk =~clk;	 

	initial begin 
		clk=0;rst=1;x=0;y=0;e=0;		
		#1000;	
		rst =0;
		for (i=0;i<16;i=i+1)begin	 //0->15 becuse x 4_bit
			for(j=0;j<(1<<n);j=j+1)begin	// 0->(2^n)-1becuse x n_bit	 
				x=i;
				y=j;
				expected=i*j;
				#2000;
				if (res !=expected )begin  
	
				$display("Error: x=%0d y=%0d res=%0d expected=%0d time=%0d",i,j,res,expected,$time);
				e=e+1;
			end					
					
			end			
		end
        if(e == 0)
			$display("All tests passed successfully.");
     	else 
			$display("Number of errors = %0d",e);		
		$finish;
	end	 	
endmodule

module TB_MULT_STG2;   
	
	parameter n =8;
	parameter m=n+4;
	reg clk ;
	reg rst ;
	reg [3:0] x;
	reg [n-1:0] y;
	wire [m-1:0] res;	
	
	integer i,j,e;
	reg [m-1:0] expected; 
	
	MULT_STG2  #(n)t1(.clk(clk), .rst(rst), .x(x), .y(y), .res(res));
	
	always #500 clk =~clk;	 

	initial begin 
		clk=0;rst=1;x=0;y=0;e=0;		
		#1000;	
		rst =0;
		for (i=0;i<16;i=i+1)begin	 //0->15 becuse x 4_bit
			for(j=0;j<(1<<n);j=j+1)begin	// 0->(2^n)-1becuse x n_bit	 
				x=i;
				y=j;
				expected=i*j;
				#2000;
				if (res !=expected )begin  
	
				$display("Error: x=%d y=%d res=%d expected=%d time=%d",i,j,res,expected,$time);
				e=e+1;
			end					
					
			end			
		end
        if(e == 0)
			$display("All tests passed successfully.");
     	else 
			$display("Number of errors = %d",e);		
		$finish;
	end	 	
endmodule

module TB_MULT_STG2_Error;   
	
	parameter n =8;
	parameter m=n+4;
	reg clk ;
	reg rst ;
	reg [3:0] x;
	reg [n-1:0] y;
	wire [m-1:0] res;	
	
	integer i,j,e;
	reg [m-1:0] expected; 
	
	MULT_STG2_Error  #(n)t1(.clk(clk), .rst(rst), .x(x), .y(y), .res(res));
	
	always #500 clk =~clk;	 

	initial begin 
		clk=0;rst=1;x=0;y=0;e=0;		
		#1000;	
		rst =0;
		for (i=0;i<16;i=i+1)begin	 //0->15 becuse x 4_bit
			for(j=0;j<(1<<n);j=j+1)begin	// 0->(2^n)-1becuse x n_bit	 
				x=i;
				y=j;
				expected=i*j;
				#2000;
				if (res !=expected )begin  
	
				$display("Error: x=%0d y=%0d res=%0d expected=%0d time=%0d",i,j,res,expected,$time);
				e=e+1;
			end					
					
			end			
		end
        if(e == 0)
			$display("All tests passed successfully.");
     	else 
			$display("Number of errors = %0d",e);		
		$finish;
	end	 	
endmodule
