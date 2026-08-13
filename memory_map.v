module memory_map #(
	parameter GAME = "NONE")
(
	input clk, resetn, load, store
	input [7:0] mem_data_in,
	input [15:0] mem_addr_in,
	
	output reg [7:0] mem_data_out);
	
	localparam ROM = 4'd0;
	localparam VRAM = 4'd1;
	localparam EXRAM = 4'd2;
	localparam WRAM = 4'd3;
	localparam ECHO = 4'd4;
	localparam OAM = 4'd5;
	localparam UNUSABLE = 4'd6;
	localparam IO_REG = 4'd7;
	localparam HRAM = 4'd8;
	localparam IE = 4'd9;
	
	reg [3:0] zone;
	
	// Memory map table https://gbdev.io/pandocs/Memory_Map.html
	always @(*) begin
		if (mem_addr_in <= 16'h7FFF) zone = ROM;
		else if (mem_addr_in <= 16'h9FFF) zone = VRAM;
		else if (mem_addr_in <= 16'hBFFF) zone = EXRAM;
		else if (mem_addr_in <= 16'hDFFF) zone = WRAM;
		else if (mem_addr_in <= 16'hFDFF) zone = ECHO;
		else if (mem_addr_in <= 16'hFE9F) zone = OAM;
		else if (mem_addr_in <= 16'hFEFF) zone = UNUSABLE;
		else if (mem_addr_in <= 16'hFF7F) zone = IO_REG;
		else if (mem_addr_in <= 16'hFFFE) zone = HRAM;
		else zone = IE;
	end
	
	// Copies WRAM, h'E000 (start of ECHO) - h'2000 = C000 (start of WRAM)
	wire [15:0] echo_map = (zone == ECHO) ? (mem_addr_in - 16'h2000) : mem_addr_in
	
	// Enable write bit logic for each module
	wire vram_we = store && (zone == VRAM);
	wire exram_we = store && (zone == EXRAM);
	wire wram_we = store && (zone == WRAM || zone == ECHO);
	wire oam_we = store && (zone == OAM);
	wire io_we = store && (zone == IO_REG);
	wire hram_we = store && (zone == HRAM);
	wire ie_we = store && (zone == IE);
	
	wire [7:0] d_rom_data_out, d_vram_data_out, d_exram_data_out, d_wram_data_out, d_oam_data_out, d_io_data_out, d_hram_data_out, d_ie_data_out;
	
	// Set module input and outputs
	rom_controller #(.ROM_FILE(GAME)) rom (.clk(clk), .rom_addr_in(mem_addr_in), .rom_data_out(d_rom_data_out));
	vram_controller vram (.clk(clk), .vram_addr_in(mem_addr_in), .vram_data_in(mem_data_in), .vram_data_out(d_vram_data_out), .vram_we(vram_we));
	external_ram_controller exram (.clk(clk), .exram_addr_in(mem_addr_in), .exram_data_in(mem_data_in), .exram_data_out(d_exram_data_out), .exram_we(exram_we));
	wram_controller wram (.clk(clk), .wram_addr_in(echo_map), .wram_data_in(mem_data_in), .wram_data_out(d_wram_data_out), .wram_we(wram_we));
	oam_controller oam (.clk(clk), .oam_addr_in(mem_addr_in), .oam_data_in(mem_data_in), .oam_data_out(d_oam_data_out), .oam_we(oam_we));
	io_controller io (.clk(clk), .io_addr_in(mem_addr_in), .io_data_in(mem_data_in), .io_data_out(d_io_data_out), .io_we(io_we));
	hram_controller hram (.clk(clk), .hram_addr_in(mem_addr_in), .hram_data_in(mem_data_in), .hram_data_out(d_hram_data_out), .hram_we(hram_we));
	ie_register ie (.clk(clk), .ie_addr_in(mem_addr_in), .ie_data_in(mem_data_in), .ie_data_out(d_ie_data_out), .ie_we(ie_we));
	
	reg [3:0] d_zone;
	reg d_load;
	
	// Clocked to match external modules IO
	always @(posedge clk) begin
		d_zone <= zone;
		d_load <= load;
	end
	
	// Give data to external modules based on load instruction and memory-mapped outputs
	always @(*) begin
		if (d_load) begin
			case (d_zone)
				ROM: mem_data_out = d_rom_data_out;
				VRAM: mem_data_out = d_vram_data_out;
				EXRAM: mem_data_out = d_exram_data_out;
				WRAM: mem_data_out = d_wram_data_out;
				OAM: mem_data_out = d_oam_data_out;
				IO_REG: mem_data_out = d_io_data_out;
				HRAM: mem_data_out = d_hram_data_out;
				IE: mem_data_out = d_ie_data_out;
				default: mem_data_out = 8'h00;
			endcase
		end else begin
			mem_data_out = 8'h00;
		end
	end
	
endmodule