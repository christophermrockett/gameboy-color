module ie_register (
	input clk, resetn, ie_we,
	input [7:0] ie_data_in,

	output reg [7:0] ie_data_out);

	reg [7:0] ie_reg;

	always @(posedge clk) begin
		if (!resetn)
			ie_reg <= 8'h00;
		else if (ie_we)
			ie_reg <= ie_data_in;
	end

	assign ie_data_out = ie_reg;

endmodule
