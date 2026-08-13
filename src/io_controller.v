module io_controller (
	input clk, io_we,
	input [7:0] io_data_in,
	input [15:0] io_addr_in,
	
	output [7:0] io_data_out)

	localparam JOYPAD = 4'h0;
	localparam SERIAL = 4'h1;
	localparam TIMER = 4'h2;
	localparam INTERRUPT = 4'h3;
	localparam AUDIO = 4'h4;
	localparam WAVE = 4'h5;
	localparam LCD = 4'h6;
	localparam OAM_DMA_TRANSFER = 4'h7;
	localparam KEY = 4'h8;
	localparam VRAM_BANK_SELECT = 4'h9;
	localparam BOOT_ROM_CONTROL = 4'hA;
	localparam VRAM_DMA = 4'hB;
	localparam IR_PORT = 4'hC;
	localparam BG_OBJ_PALETTE = 4'hD;
	localparam OBJ_PR_MODE = 4'hE;
	localparam WRAM_BANK_SELECT = 4'hF;

	reg [3:0] io;
	// Needs output based on IO
	always @(*) begin
		if (io_addr_in[1:0] == 8'h00) io = JOYPAD;
		else if (io_addr_in[1:0] <= 8'h02) io = SERIAL;
		else if (io_addr_in[1:0] >= 8'h04 && io_addr_in[1:0] <= 8'h07) io = TIMER;
		else if (io_addr_in[1:0] == 8'h0F) io = INTERRUPT;
		else if (io_addr_in[1:0] >= 8'h10 && io_addr_in[1:0] <= 8'h26) io = AUDIO;
		else if (io_addr_in[1:0] >= 8'h30 && io_addr_in[1:0] <= 8'h3F) io = WAVE;
		else if (io_addr_in[1:0] == 8'h46) io = OAM_DMA_TRANSFER;
		else if (io_addr_in[1:0] <= 8'h4B) io = LCD;
		else if (io_addr_in[1:0] <= 8'h4D) io = KEY;
		else if (io_addr_in[1:0] == 8'h4F) io = VRAM_BANK_SELECT;
		else if (io_addr_in[1:0] == 8'h50) io = BOOT_ROM_CONTROL;
		else if (io_addr_in[1:0] <= 8'h55) io = VRAM_DMA;
		else if (io_addr_in[1:0] == 8'h56) io = IR_PORT;
		else if (io_addr_in[1:0] >= 8'h68 && io_addr_in[1:0] <= 8'h6B) io = BG_OBJ_PALETTE;
		else if (io_addr_in[1:0] == 8'h6C) io = OBJ_PR_MODE;
		else (io_addr_in[1:0] <= 8'h70) io = WRAM_BANK_SELECT;
	end

	// Instantiate modules

	// Combinational output based on IO modules data
endmodule