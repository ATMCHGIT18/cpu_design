// Here is a scalable decoder
// 2 inputs and 4 outpus

module decoder #(parameter WIDTH=4)(
	input wire en,
	input wire ins [0:1],
	output wire outs [0:3]);
	always@(*) begin
		if (en == 0) begin
				if (ins[0] == 1'b0 & ins[1] == 1'b0)
					outs = 4'b1110;
				else if (ins[0] == 1'b0 & ins[1] == 1'b1)
					outs = 4'b1101;
				else if (ins[0] == 1'b1 & ins[1] == 1'b0)
					outs = 4'b1011;
				else if (ins[0] == 1'b1 & ins[1] == 1'b1)
					outs = 4'b0111;
			end
		else
			y = 4'b1111;
	end
endmodule