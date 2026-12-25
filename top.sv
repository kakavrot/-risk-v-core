module top_level

import riscv_pkg::*;

(
    input logic clk,
    input logic rst_n,
    output logic [31:0] led_0
);

riscv_pkg:: IF0_ID_t if0_id_reg;
riscv_pkg:: IF0_ID_t if0_id_next;
riscv_pkg:: IF1_ID_t if1_id_reg;
riscv_pkg:: IF1_ID_t if1_id_next;
(* equivalent_register_removal = "no" *) riscv_pkg::ID_EX_t id_ex_reg;
riscv_pkg:: ID_EX_t id_ex_next;
riscv_pkg:: EX_MEM_t ex_mem_reg;
riscv_pkg:: EX_MEM_t ex_mem_next;
riscv_pkg:: MEM_WB_t mem_wb_reg;
riscv_pkg:: MEM_WB_t mem_wb_next;

logic load_flag;
logic [31:0] rom_instruction_raw;
logic [4:0] IS_is_reg_rd_0;
logic [4:0] IS_is_reg_rd_1;
logic [31:0] data_mux_result;
logic [31:0] mux_a_result;
logic [31:0] mux_b_result;
(* keep = "true" *) logic [4:0] mux_b_shamt;
logic load_flag_comparator;
logic [31:0] mem_read_data;
logic mux_a_op;
logic mux_b_op;


always_ff @(posedge clk or negedge rst_n)
begin
    if(!rst_n)
    begin
        if0_id_reg <= '0;
        if1_id_reg <= '0;
        id_ex_reg <= '0;
        ex_mem_reg <= '0;
        mem_wb_reg <= '0;
    end else begin
        if0_id_reg <= if0_id_next;
        if1_id_reg <= if1_id_next;
        id_ex_reg <= id_ex_next;
        ex_mem_reg <= ex_mem_next;
        mem_wb_reg <= mem_wb_next;
    end
end

program_counter program_counter_0
(
    .clk(clk),
    .rst_n(rst_n),
    .load_flag(load_flag),
    .counter_from_alu(ex_mem_reg.ALU_result),
    .counter_plus_4(if0_id_next.counter_plus_4),
    .counter_command(if0_id_next.counter)
);

(* dont_touch = "yes" *) rom rom_0
(
    .clk(clk),
    .addr_command(if0_id_next.counter),
    .command(rom_instruction_raw)
);

decoder decoder_0 
(
    .command(rom_instruction_raw),
    .write_enable_mem(id_ex_next.D_decoder_we_mem), 
    .funct3(id_ex_next.D_decoder_mem_funct3),
    .cond_jump(id_ex_next.D_decoder_cond_jump),
    .ucond_jump(id_ex_next.D_decoder_ucond_jump),
    .mux_a(mux_a_op),
    .mux_b(mux_b_op),
    .data_mux(id_ex_next.D_decoder_data_mux),
    .write_enable_reg(id_ex_next.D_decoder_we_reg),
    .opcode_from_decoder_for_ALU(id_ex_next.D_decoder_ALU_op)
);

instruction_slicer instruction_slicer_0
(
    .instruction(rom_instruction_raw),
    .read_addr_0(IS_is_reg_rd_0),
    .read_addr_1(IS_is_reg_rd_1),
    .write_addr(id_ex_next.IS_is_regs_wr_addr),
    .imm(id_ex_next.IS_is_imm),
    .funct3(id_ex_next.IS_is_comparator_funct3)
);

reg_file reg_file_0
(
    .clk(clk),
    .write_enable(mem_wb_reg.D_decoder_we_reg),
    .read_addr_0(IS_is_reg_rd_0),
    .read_addr_1(IS_is_reg_rd_1),
    .write_addr(mem_wb_reg.IS_is_regs_wr_addr),
    .inp_data(data_mux_result),
    .read_data_0(id_ex_next.regs_rd_0),
    .read_data_1(id_ex_next.regs_rd_1)
);

ALU ALU_0
(
    .A_operand(mux_a_result),
    .A_operand_reg(id_ex_reg.regs_rd_0),
    .B_operand(mux_b_result),
    .B_shamt(mux_b_shamt),
    .opcode_from_decoder(id_ex_reg.D_decoder_ALU_op),
    .ALU_result(ex_mem_next.ALU_result)
);

ALU_BRANCH ALU_BRANCH_0
(
    .A_operand(id_ex_reg.regs_rd_0),
    .B_operand(id_ex_reg.regs_rd_1),
    .funct3(id_ex_reg.IS_is_comparator_funct3),
    .load_flag(load_flag_comparator)
);

mem mem_0  
(
    .clk(clk),
    .addr(ex_mem_reg.ALU_result),
    .write_data(ex_mem_reg.regs_rd_1),
    .funct3(ex_mem_reg.D_decoder_mem_funct3),
    .write_enable(ex_mem_reg.D_decoder_we_mem),
    .read_data(mem_read_data)
);


assign load_flag = (ex_mem_reg.load_flag && ex_mem_reg.D_decoder_cond_jump) || ex_mem_reg.D_decoder_ucond_jump;

assign if1_id_next.counter_plus_4 = if0_id_reg.counter_plus_4;
assign id_ex_next.counter_plus_4 = if1_id_reg.counter_plus_4;
assign ex_mem_next.counter_plus_4 = id_ex_reg.counter_plus_4; 
assign mem_wb_next.counter_plus_4 = ex_mem_reg.counter_plus_4; 

assign if1_id_next.counter = if0_id_reg.counter;
assign id_ex_next.counter = if1_id_reg.counter;

assign ex_mem_next.IS_is_imm = id_ex_reg.IS_is_imm;
assign mem_wb_next.IS_is_imm = ex_mem_reg.IS_is_imm ; 

assign ex_mem_next.IS_is_regs_wr_addr = id_ex_reg.IS_is_regs_wr_addr;
assign mem_wb_next.IS_is_regs_wr_addr = ex_mem_reg.IS_is_regs_wr_addr; 

assign ex_mem_next.regs_rd_1 = id_ex_reg.regs_rd_1;

assign mem_wb_next.ALU_result = ex_mem_reg.ALU_result;

assign ex_mem_next.D_decoder_mem_funct3 = id_ex_reg.D_decoder_mem_funct3;
assign ex_mem_next.D_decoder_we_mem = id_ex_reg.D_decoder_we_mem;

assign ex_mem_next.D_decoder_data_mux = id_ex_reg.D_decoder_data_mux;
assign mem_wb_next.D_decoder_data_mux = ex_mem_reg.D_decoder_data_mux;

assign ex_mem_next.D_decoder_we_reg = id_ex_reg.D_decoder_we_reg;
assign mem_wb_next.D_decoder_we_reg = ex_mem_reg.D_decoder_we_reg;

assign ex_mem_next.D_decoder_cond_jump = id_ex_reg.D_decoder_cond_jump;
assign ex_mem_next.D_decoder_ucond_jump = id_ex_reg.D_decoder_ucond_jump;

assign ex_mem_next.load_flag = load_flag_comparator;

assign id_ex_next.D_decoder_mux_A = {4{mux_a_op}};
assign id_ex_next.D_decoder_mux_B = {4{mux_b_op}};

assign mux_a_result[7:0]   = id_ex_reg.D_decoder_mux_A[0] ? id_ex_reg.counter[7:0]   : id_ex_reg.regs_rd_0[7:0];
assign mux_a_result[15:8]  = id_ex_reg.D_decoder_mux_A[1] ? id_ex_reg.counter[15:8]  : id_ex_reg.regs_rd_0[15:8];
assign mux_a_result[23:16] = id_ex_reg.D_decoder_mux_A[2] ? id_ex_reg.counter[23:16] : id_ex_reg.regs_rd_0[23:16];
assign mux_a_result[31:24] = id_ex_reg.D_decoder_mux_A[3] ? id_ex_reg.counter[31:24] : id_ex_reg.regs_rd_0[31:24];
assign mux_b_result[7:0]   = id_ex_reg.D_decoder_mux_B[0] ? id_ex_reg.IS_is_imm[7:0]   : id_ex_reg.regs_rd_1[7:0];
assign mux_b_result[15:8]  = id_ex_reg.D_decoder_mux_B[1] ? id_ex_reg.IS_is_imm[15:8]  : id_ex_reg.regs_rd_1[15:8];
assign mux_b_result[23:16] = id_ex_reg.D_decoder_mux_B[2] ? id_ex_reg.IS_is_imm[23:16] : id_ex_reg.regs_rd_1[23:16];
assign mux_b_result[31:24] = id_ex_reg.D_decoder_mux_B[3] ? id_ex_reg.IS_is_imm[31:24] : id_ex_reg.regs_rd_1[31:24];
assign mux_b_shamt         = id_ex_reg.D_decoder_mux_B[0] ? id_ex_reg.IS_is_imm[4:0]   : id_ex_reg.regs_rd_1[4:0];


assign led_0 = ex_mem_reg.ALU_result;

always_comb begin
    case(mem_wb_reg.D_decoder_data_mux)
        2'b00 : data_mux_result = mem_wb_reg.ALU_result;
        2'b01 : data_mux_result = mem_read_data;
        2'b10 : data_mux_result = mem_wb_reg.counter_plus_4;
        2'b11 : data_mux_result = mem_wb_reg.IS_is_imm;
        default : data_mux_result = '0;
    endcase
end

endmodule
