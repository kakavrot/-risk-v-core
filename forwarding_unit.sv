
module forwarding_unit
(
    input logic [4:0] id_ex_reg_IS_is_reg_rd_0,
    input logic [4:0] id_ex_reg_IS_is_reg_rd_1,
    input logic id_ex_reg_D_decoder_mux_A,
    input logic id_ex_reg_D_decoder_mux_B,
    input logic [4:0] ex_mem_reg_IS_is_reg_wr_addr,
    input logic [4:0] mem_wb_reg_IS_is_reg_wr_addr,
    input logic mem_wb_reg_D_decoder_reg_we,
    input logic ex_mem_reg_D_decoder_reg_we,
    input logic [1:0] ex_mem_reg_D_decoder_data_mux_OP,
    output logic [1:0] FAA_OP,
    output logic [1:0] FAB_OP,
    output logic [1:0] FABA_OP,
    output logic [1:0] FABB_OP
);

logic FAA_mem_imm;
logic FAA_mem_ALU;
logic FAA_wb_data_mux;

logic FAB_mem_imm;
logic FAB_mem_ALU;
logic FAB_wb_data_mux;

logic FABA_mem_imm;
logic FABA_mem_ALU;
logic FABA_wb_data_mux;

logic FABB_mem_imm;
logic FABB_mem_ALU;
logic FABB_wb_data_mux;

assign FAA_mem_imm = (ex_mem_reg_D_decoder_data_mux_OP == 2'b11) && (ex_mem_reg_IS_is_reg_wr_addr == id_ex_reg_IS_is_reg_rd_0) && (ex_mem_reg_D_decoder_reg_we) && (ex_mem_reg_IS_is_reg_wr_addr != 5'd0) && (!id_ex_reg_D_decoder_mux_A);
assign FAA_mem_ALU = (ex_mem_reg_D_decoder_data_mux_OP == 2'b00) && (ex_mem_reg_IS_is_reg_wr_addr == id_ex_reg_IS_is_reg_rd_0) && (ex_mem_reg_D_decoder_reg_we) && (ex_mem_reg_IS_is_reg_wr_addr != 5'd0) && (!id_ex_reg_D_decoder_mux_A);
assign FAA_wb_data_mux = (mem_wb_reg_IS_is_reg_wr_addr == id_ex_reg_IS_is_reg_rd_0) && (mem_wb_reg_D_decoder_reg_we) && (mem_wb_reg_IS_is_reg_wr_addr != 5'd0) && (!id_ex_reg_D_decoder_mux_A);

assign FAB_mem_imm = (ex_mem_reg_D_decoder_data_mux_OP == 2'b11) && (ex_mem_reg_IS_is_reg_wr_addr == id_ex_reg_IS_is_reg_rd_1) && (ex_mem_reg_D_decoder_reg_we) && (ex_mem_reg_IS_is_reg_wr_addr != 5'd0) && (!id_ex_reg_D_decoder_mux_B);
assign FAB_mem_ALU = (ex_mem_reg_D_decoder_data_mux_OP == 2'b00) && (ex_mem_reg_IS_is_reg_wr_addr == id_ex_reg_IS_is_reg_rd_1) && (ex_mem_reg_D_decoder_reg_we) && (ex_mem_reg_IS_is_reg_wr_addr != 5'd0) && (!id_ex_reg_D_decoder_mux_B);
assign FAB_wb_data_mux = (mem_wb_reg_IS_is_reg_wr_addr == id_ex_reg_IS_is_reg_rd_1) && (mem_wb_reg_D_decoder_reg_we) && (mem_wb_reg_IS_is_reg_wr_addr != 5'd0) && (!id_ex_reg_D_decoder_mux_B);

assign FABA_mem_imm = (ex_mem_reg_D_decoder_data_mux_OP == 2'b11) && (ex_mem_reg_IS_is_reg_wr_addr == id_ex_reg_IS_is_reg_rd_0) && (ex_mem_reg_D_decoder_reg_we) && (ex_mem_reg_IS_is_reg_wr_addr != 5'd0);
assign FABA_mem_ALU = (ex_mem_reg_D_decoder_data_mux_OP == 2'b00) && (ex_mem_reg_IS_is_reg_wr_addr == id_ex_reg_IS_is_reg_rd_0) && (ex_mem_reg_D_decoder_reg_we) && (ex_mem_reg_IS_is_reg_wr_addr != 5'd0);
assign FABA_wb_data_mux = (mem_wb_reg_IS_is_reg_wr_addr == id_ex_reg_IS_is_reg_rd_0) && (mem_wb_reg_D_decoder_reg_we) && (mem_wb_reg_IS_is_reg_wr_addr != 5'd0);

assign FABB_mem_imm = (ex_mem_reg_D_decoder_data_mux_OP == 2'b11) && (ex_mem_reg_IS_is_reg_wr_addr == id_ex_reg_IS_is_reg_rd_1) && (ex_mem_reg_D_decoder_reg_we) && (ex_mem_reg_IS_is_reg_wr_addr != 5'd0);
assign FABB_mem_ALU = (ex_mem_reg_D_decoder_data_mux_OP == 2'b00) && (ex_mem_reg_IS_is_reg_wr_addr == id_ex_reg_IS_is_reg_rd_1) && (ex_mem_reg_D_decoder_reg_we) && (ex_mem_reg_IS_is_reg_wr_addr != 5'd0);
assign FABB_wb_data_mux = (mem_wb_reg_IS_is_reg_wr_addr == id_ex_reg_IS_is_reg_rd_1) && (mem_wb_reg_D_decoder_reg_we) && (mem_wb_reg_IS_is_reg_wr_addr != 5'd0);

always_comb
begin

if(FAA_mem_imm) begin
    FAA_OP = 2'b11; 
end else if(FAA_mem_ALU) begin 
    FAA_OP = 2'b01;
end else if(FAA_wb_data_mux)begin 
    FAA_OP = 2'b10; 
end else begin
    FAA_OP = 2'b00;
end

if(FAB_mem_imm) begin
    FAB_OP = 2'b11; 
end else if(FAB_mem_ALU) begin 
    FAB_OP = 2'b01;
end else if(FAB_wb_data_mux)begin 
    FAB_OP = 2'b10; 
end else begin
    FAB_OP = 2'b00;
end

if(FABA_mem_imm) begin
    FABA_OP = 2'b11; 
end else if(FABA_mem_ALU) begin 
    FABA_OP = 2'b01;
end else if(FABA_wb_data_mux)begin 
    FABA_OP = 2'b10; 
end else begin
    FABA_OP = 2'b00;
end

if(FABB_mem_imm) begin
    FABB_OP = 2'b11; 
end else if(FABB_mem_ALU) begin 
    FABB_OP = 2'b01;
end else if(FABB_wb_data_mux)begin 
    FABB_OP = 2'b10; 
end else begin
    FABB_OP = 2'b00;
end
end
endmodule

