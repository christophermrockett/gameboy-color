module io_controller (
	input clk, io_we,
	input [7:0] io_data_in,
	input [15:0] io_addr_in,
	
	output [7:0] io_data_out)