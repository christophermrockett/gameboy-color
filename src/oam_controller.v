module oam_controller (
	input clk, oam_we,
	input [7:0] oam_data_in,
	input [15:0] oam_addr_in,
	
	output [7:0] oam_data_out);
	
	// Read into more
	reg [7:0] oam[0:8'h9F];
	
	always @(posedge clk) begin
		if (oam_we)
			oam[oam_addr_in - 16'hFE00] <= oam_data_in;
		else
			oam_data_out <= oam[oam_addr_in - 16'hFE00];
	end
	
endmodule
	