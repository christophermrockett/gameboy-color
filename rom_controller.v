module rom_controller #(
	parameter ROM_GAME = "NONE" )
(
	input clk,
	input [15:0] rom_addr_in,
	
	output reg [7:0] rom_data_out);
	
	// Need MBC for 4000 to 7FFF
	
	reg [7:0] rom[0:16'h7FFF];
	
	// ROM instantiation need ROM_GAME to be selected based on game
	initial begin
		if (ROM_GAME != "NONE")
		$readmemh(ROM_GAME + ".hex", rom);
	end
	
	// Takes data from address and clocks it to output
	always @(posedge clk) begin
		rom_data_out <= rom[rom_addr_in];
	end
	
endmodule