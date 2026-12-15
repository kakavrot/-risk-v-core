module hazard_detection_unit
(
    input logic [31:0] rom_instruction_raw,
    input logic hazard_flush,
    input logic clk,
    input logic rst_n,
    output logic stall
);

logic [31:0] rom_instruction_raw_reg;
logic load;

always_ff @(posedge clk or negedge rst_n)
begin
    if(!rst_n)
    begin
        rom_instruction_raw_reg <= 32'h00000013;
    end else if(hazard_flush || stall)
    begin rom_instruction_raw_reg <= 32'h00000013;
    end else
        rom_instruction_raw_reg <= rom_instruction_raw;
end

always_comb 
begin
    stall = 1'b0;

    if(rom_instruction_raw_reg[6:0] == 7'b0000011)
    begin 
        load = 1'b1;
    end
    else begin 
        load = 1'b0; 
    end

    if(load && (rom_instruction_raw_reg[11:7]) != 5'd0)
    begin
       unique0 case(rom_instruction_raw[6:0])
       7'b0000011, 7'b0010011, 7'b1100111 : begin
        if(((rom_instruction_raw_reg[11:7]) == rom_instruction_raw[19:15]))
        begin stall = 1'b1; end
       end 

       7'b0100011, 7'b0110011, 7'b1100011 : begin
        if(((rom_instruction_raw_reg[11:7]) == rom_instruction_raw[19:15]) || (rom_instruction_raw_reg[11:7]) == rom_instruction_raw[24:20])
        begin stall = 1'b1; end
       end
       endcase
    end

end


endmodule