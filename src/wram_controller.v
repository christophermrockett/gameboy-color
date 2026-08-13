module wram_controller (
	input clk, wram_we,
	input [7:0] wram_data_in,
	input [15:0] wram_addr_in,
	
	output [7:0] wram_data_out);
	
	// Have to add D000 - DFFF is switchable banks 1-7
	reg [7:0] wram[0:16'h1FFF];
	
	always @(posedge clk) begin
		if (wram_we)
			wram[wram_addr_in - 16'hC000] <= wram_data_in;
		else
			wram_data_out <= wram[wram_addr_in - 16'hC000];
	end
	
endmodule