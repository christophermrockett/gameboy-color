module rom_controller #(
	parameter ROM_GAME = "NONE" )
(
	input clk, rom_we, resetn,
	input [7:0] rom_data_in,
	input [15:0] rom_addr_in,
	
	output reg [7:0] rom_data_out);
	
	// ROM 17 bits for banking 128 KiB	
	reg [7:0] rom[0:17'h1FFFF];
	
	wire mbc_bank_mode, mbc_ram_enable;
	wire [1:0] mbc_rombankhigh_out;
	wire [4:0] mbc_rombanklow_out;

	mbc1 mbc (.clk(clk), .resetn(resetn), .mbc_we(rom_we), .mbc_data_in(rom_data_in), .mbc_addr_in(rom_addr_in), 
		.mbc_bank_mode(mbc_bank_mode), .mbc_ram_enable(mbc_ram_enable), .mbc_rombankhigh_out(mbc_rombankhigh_out), .mbc_rombanklow_out(mbc_rombanklow_out));

	// ROM instantiation need ROM_GAME to be selected based on game
	initial begin
		if (ROM_GAME != "NONE")
		$readmemh(ROM_GAME + ".hex", rom);
	end
	
	// Takes data from address and clocks it to output
	always @(posedge clk) begin
		if (!rom_we) begin
			if (rom_addr_in < 16'h4000) 
				rom_data_out <= rom[rom_addr_in];
			// Each bank 16KiB = 16'h4000, so you have to multiply by 16'h4000 first to get correct bank
			// -h'4000 for address offset into bank from cpu address
			else 
				rom_data_out <= rom[({mbc_rombankhigh_out, mbc_rombanklow_out} * 16'h4000) + (rom_addr_in - 16'h4000)];
		end
	end
	
endmodule