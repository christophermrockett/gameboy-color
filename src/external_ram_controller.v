module external_ram_controller (
	input clk, exram_we,
	input [7:0] exram_data_in,
	input [15:0] exram_addr_in,
	
	output [7:0] exram_data_out);
	
	reg [7:0] exram[0:16'h1FFF];
	// Can have switchable banks
	always @(posedge clk) begin
		if (exram_we)
			// Subtract to line up CPU address with exram range
			exram[exram_addr_in - 16'hA000] <= exram_data_in;
		else
			exram_data_out <= exram[exram_addr_in - 16'hA000];
	end

endmodule