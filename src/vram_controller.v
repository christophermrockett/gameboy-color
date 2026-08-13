module vram_controller (
	input clk, vram_we,
	input [7:0] vram_data_in,
	input [15:0] vram_addr_in,
	
	output reg [7:0] vram_data_out);
	
	reg [7:0] vram[0:16'h1FFF];
	// TODO: switchable bank 0/1
	always @(posedge clk) begin
		if (vram_we)
			// Subtract to line up CPU address with vram range
			vram[vram_addr_in - 16'h8000] <= vram_data_in;
		else
			vram_data_out <= vram[vram_addr_in - 16'h8000];
	end
	
endmodule