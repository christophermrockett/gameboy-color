module hram_controller (
	input clk, hram_we,
	input [7:0] hram_data_in,
	input [15:0] hram_addr_in,

	output reg [7:0] hram_data_out);

	reg [7:0] hram[0:16'h7E];

	always @(posedge clk) begin
		if (hram_we)
			// Subtract to line up CPU address with hram range
			hram[hram_addr_in - 16'hFF80] <= hram_data_in;
		else
			hram_data_out <= hram[hram_addr_in - 16'hFF80];
	end

endmodule