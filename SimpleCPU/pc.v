/*
This is a model of 'The Progrme Counter'
Here is a design for 4-bit up-down synchronous counter.
*/

// It has 5 inputs: data[3:0], clk , reset, load, up_down
// one output as count [3:0]
// The counter is a digital sequential circuit and here it is a 4 bit counter, which simply means it can count from 0 to 15 and vice versa based upon the direction of counting (up/down). 

// The counter ("count") value will be evaluated at every positive (rising) edge of the clock ("clk") cycle.
// The Counter will be set to Zero when "reset" input is at logic high.
// The counter will be loaded with "data" input when the "load" signal is at logic high. Otherwise, it will count up or down.
// The counter will count up when the "up_down" signal is logic high, otherwise count down.

module counter #(parameter WIDTH = 4)(input clk,input reset, input load, input up_down, input [WIDTH-1:0] data, output reg [WIDTH-1:0] count);
	always@(posedge clk)
	begin
		if(reset)
			count <= 0;
		else if (load)
			count <= data;
		else if (up_down)
			count <= count + 1;
		else 
			count <= count - 1;
	end
endmodule

module test_counter;
	reg clk,reset,load,up_down;
	reg [7:0] data;
	wire [7:0] count;

	counter #(.WIDTH(8))ct (.clk(clk),.reset(reset),.load(load),.up_down(up_down),.data(data),.count(count));
	initial begin clk = 1'b0; repeat(30) #3 clk = ~clk; end
	initial begin reset = 1'b1; #7 reset = 1'b0; #35 reset = 1'b1; end
	initial begin #12 load=1'b1; #5 load=1'b0;end
	initial begin #5 up_down=1'b1;#24 up_down=1'b0;end
 	initial begin data=4'b1000;#14 data=4'b1101;#2 data=4'b1111;end
  	//monitor all the input and output ports at times when any inputs changes its state
  	initial begin $monitor("time=%0d,reset=%b,load=%b,up_down=%b,data=%d,count=%d",
                               $time,reset,load,up_down,data,count);end
endmodule