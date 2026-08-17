module mbc1 (
    input clk, mbc_we, resetn
    input [7:0] mbc_data_in,
    input [15:0] mbc_addr_in,

    output reg mbc_bank_mode, mbc_ram_enable,
    output reg [1:0] mbc_rombankhigh_out,
    output reg [4:0] mbc_rombanklow_out,);

    always @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            mbc_bank_mode <= 1'b0;
            mbc_ram_enable <= 1'b0;
            mbc_rombankhigh_out <= 2'b0;
            mbc_rombanklow_out <= 5'b1;
        end else if (mbc_we) begin
            // Write 4'hA to lower 4 bits to enable RAM
            if (mbc_addr_in < 16'h2000)
                mbc_ram_enable <= (mbc_data_in[3:0] == 4'hA);
            // Set ROM bank number
            else if (mbc_addr_in < 16'h4000) begin
                // Bank 1 if 0 value in address range
                if (mbc_data_in[4:0] == 5'd0)
                    mbc_rombanklow_out <= 5'd1;
                else
                    mbc_rombanklow_out <= mbc_data_in[4:0];
            // Set RAM bank number
            end else if (mbc_addr_in < 16'h6000) begin
                if (mbc_data_in[1:0] <= 2'd3)
                    mbc_rombankhigh_out <= mbc_data_in[1:0];
            // Bank mode select, 0 = simple (default), 1 = advanced
            end else if (mbc_addr_in < 16'h8000) begin
                if (mbc_data_in[0] == 1'b0)
                    mbc_bank_mode <= 1'b0;
                else
                    mbc_bank_mode <= 1'b1;
            end
        end
    end

endmodule