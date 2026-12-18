module top_level

import riscv_pkg::*;

(
    input logic clk,
    input logic rst_n,
    output logic [31:0] led_0
);

riscv_pkg:: IF_ID_t if_id_reg;
riscv_pkg:: IF_ID_t if_id_next;
riscv_pkg:: ID_EX_t id_ex_reg;
riscv_pkg:: ID_EX_t id_ex_next;
riscv_pkg:: EX_MEM_t ex_mem_reg;
riscv_pkg:: EX_MEM_t ex_mem_next;
riscv_pkg:: MEM_WB_t mem_wb_reg;
riscv_pkg:: MEM_WB_t mem_wb_next;

logic [31:0] rom_instruction_raw;
logic [31:0] mem_data;
logic ALU_BRANCH_flag;
logic [31:0] data_mux_result;
logic counter_load_flag;
logic counter_load_flag_reg;
logic [1:0] FAA_OP_F;
logic [1:0] FAB_OP_F;
logic [1:0] FABA_OP_F;
logic [1:0] FABB_OP_F;
logic [31:0] F_ALU_A_operand;
logic [31:0] F_ALU_B_operand;
logic [31:0] F_ALU_BRANCH_A_operand;
logic [31:0] F_ALU_BRANCH_B_operand;
logic stall;

always_ff @(posedge clk or negedge rst_n)
begin
    if(!rst_n)
    begin
        if_id_reg <= '0;
        id_ex_reg <= '0;
        ex_mem_reg <= '0;
        mem_wb_reg <= '0;
        counter_load_flag_reg <= 1'b0;
    end else begin
        counter_load_flag_reg <= counter_load_flag;
        if_id_reg <= if_id_next;
        id_ex_reg <= id_ex_next;
        ex_mem_reg <= ex_mem_next;
        mem_wb_reg <= mem_wb_next;
        if(stall) 
        begin if_id_reg.counter <= if_id_reg.counter; end
        if(counter_load_flag || counter_load_flag_reg || stall)
        begin
            id_ex_reg.D_decoder_mem_we <= 1'b0;
            id_ex_reg.D_decoder_reg_we <= 1'b0;
            id_ex_reg.D_decoder_cond_jump <= 1'b0;
            id_ex_reg.D_decoder_ucond_jump <= 1'b0;
        end
    end
end


program_counter program_counter_0
(
    .clk(clk),
    .rst_n(rst_n),
    .load_flag(counter_load_flag),
    .counter_from_alu(ex_mem_next.ALU_ALU_data),
    .counter_plus_4(if_id_next.counter_plus_4),
    .stall(stall),
    .counter_command(if_id_next.counter)
);

(* dont_touch = "yes" *) rom rom_0
(
    .clk(clk),
    .addr_command(if_id_next.counter),
    .command(rom_instruction_raw),
    .stall(stall)
);

instruction_slicer instruction_slicer_0
(
    .instruction(rom_instruction_raw),
    .write_addr(id_ex_next.IS_is_reg_wr_addr),
    .read_addr_0(id_ex_next.IS_is_reg_rd_0),
    .read_addr_1(id_ex_next.IS_is_reg_rd_1),
    .funct3(id_ex_next.IS_is_ALU_BRANCH_funct3),
    .imm(id_ex_next.IS_is_data_mux_imm)
);

reg_file reg_file_0
(
    .clk(clk),
    .rst_n(rst_n),
    .read_addr_0(id_ex_next.IS_is_reg_rd_0),
    .read_addr_1(id_ex_next.IS_is_reg_rd_1),
    .write_addr(mem_wb_reg.IS_is_reg_wr_addr),
    .inp_data(data_mux_result),
    .write_enable(mem_wb_reg.D_decoder_reg_we),
    .read_data_0(id_ex_next.REG_reg_ALU_BRANCH_rd0),
    .read_data_1(id_ex_next.REG_reg_rd1)
);

ALU ALU_0
(
    .A_operand(F_ALU_A_operand),
    .B_operand(F_ALU_B_operand),
    .opcode_from_decoder(id_ex_reg.D_decoder_ALU_OP),
    .ALU_result(ex_mem_next.ALU_ALU_data)
);


mem mem_0
(
    .clk(clk),
    .addr(ex_mem_reg.ALU_ALU_data),
    .write_data(ex_mem_reg.REG_reg_rd1),
    .funct3(ex_mem_reg.D_decoder_mem_funct3),
    .write_enable(ex_mem_reg.D_decoder_mem_we),
    .read_data(mem_data)
);

decoder decoder_0
(
    .command(rom_instruction_raw),
    .write_enable_mem(id_ex_next.D_decoder_mem_we),
    .funct3(id_ex_next.D_decoder_mem_funct3),
    .cond_jump(id_ex_next.D_decoder_cond_jump),
    .ucond_jump(id_ex_next.D_decoder_ucond_jump),
    .opcode_from_decoder_for_ALU(id_ex_next.D_decoder_ALU_OP),
    .data_mux(id_ex_next.D_decoder_data_mux_OP),
    .write_enable_reg(id_ex_next.D_decoder_reg_we),
    .mux_a(id_ex_next.D_decoder_mux_A),
    .mux_b(id_ex_next.D_decoder_mux_B)
);

ALU_BRANCH ALU_BRANCH_0
(
    .A_operand(F_ALU_BRANCH_A_operand),
    .B_operand(F_ALU_BRANCH_B_operand),
    .funct3(id_ex_reg.IS_is_ALU_BRANCH_funct3),
    .load_flag(ALU_BRANCH_flag)
);

forwarding_unit forwarding_unit_0
(
    .id_ex_reg_IS_is_reg_rd_0(id_ex_reg.IS_is_reg_rd_0),
    .id_ex_reg_IS_is_reg_rd_1(id_ex_reg.IS_is_reg_rd_1),
    .id_ex_reg_D_decoder_mux_A(id_ex_reg.D_decoder_mux_A),
    .id_ex_reg_D_decoder_mux_B(id_ex_reg.D_decoder_mux_B),
    .ex_mem_reg_IS_is_reg_wr_addr(ex_mem_reg.IS_is_reg_wr_addr),
    .mem_wb_reg_IS_is_reg_wr_addr(mem_wb_reg.IS_is_reg_wr_addr),
    .mem_wb_reg_D_decoder_reg_we(mem_wb_reg.D_decoder_reg_we),
    .ex_mem_reg_D_decoder_reg_we(ex_mem_reg.D_decoder_reg_we),
    .ex_mem_reg_D_decoder_data_mux_OP(ex_mem_reg.D_decoder_data_mux_OP),
    .FAA_OP(FAA_OP_F),
    .FAB_OP(FAB_OP_F),
    .FABA_OP(FABA_OP_F),
    .FABB_OP(FABB_OP_F)

);

hazard_detection_unit hazard_detection_unit_0
(
    .rom_instruction_raw(rom_instruction_raw),
    .hazard_flush(counter_load_flag || counter_load_flag_reg),
    .clk(clk),
    .rst_n(rst_n),
    .stall(stall)
);

    assign id_ex_next.MUX_ALU_A = id_ex_next.D_decoder_mux_A ? if_id_reg.counter : id_ex_next.REG_reg_ALU_BRANCH_rd0;
    assign id_ex_next.MUX_ALU_B = id_ex_next.D_decoder_mux_B ? id_ex_next.IS_is_data_mux_imm : id_ex_next.REG_reg_rd1;




    assign counter_load_flag = (id_ex_reg.D_decoder_cond_jump && ALU_BRANCH_flag) || id_ex_reg.D_decoder_ucond_jump;
    assign ex_mem_next.D_decoder_mem_funct3 = id_ex_reg.D_decoder_mem_funct3;
    assign ex_mem_next.D_decoder_mem_we = id_ex_reg.D_decoder_mem_we;
    assign ex_mem_next.D_decoder_data_mux_OP = id_ex_reg.D_decoder_data_mux_OP;
    assign mem_wb_next.D_decoder_data_mux_OP = ex_mem_reg.D_decoder_data_mux_OP;
    assign ex_mem_next.D_decoder_reg_we = id_ex_reg.D_decoder_reg_we;
    assign mem_wb_next.D_decoder_reg_we = ex_mem_reg.D_decoder_reg_we;
    assign ex_mem_next.IS_is_reg_wr_addr = id_ex_reg.IS_is_reg_wr_addr;
    assign mem_wb_next.IS_is_reg_wr_addr = ex_mem_reg.IS_is_reg_wr_addr;
    assign ex_mem_next.REG_reg_rd1 = F_ALU_BRANCH_B_operand;
    assign mem_wb_next.ALU_ALU_data = ex_mem_reg.ALU_ALU_data;
    assign id_ex_next.counter_plus_4 = if_id_reg.counter_plus_4;
    assign ex_mem_next.counter_plus_4 = id_ex_reg.counter_plus_4;
    assign mem_wb_next.counter_plus_4 = ex_mem_reg.counter_plus_4;
    assign ex_mem_next.IS_is_data_mux_imm = id_ex_reg.IS_is_data_mux_imm;
    assign mem_wb_next.IS_is_data_mux_imm = ex_mem_reg.IS_is_data_mux_imm;
    assign led_0 = data_mux_result;
    
    always_comb
    begin
        case(mem_wb_reg.D_decoder_data_mux_OP)
        2'b00 : data_mux_result = mem_wb_reg.ALU_ALU_data;
        2'b01 : data_mux_result = mem_data;
        2'b10 : data_mux_result = mem_wb_reg.counter_plus_4;
        2'b11 : data_mux_result = mem_wb_reg.IS_is_data_mux_imm;
        default : data_mux_result = 'x;
        endcase



        case(FAA_OP_F)
        2'b00 : F_ALU_A_operand = id_ex_reg.MUX_ALU_A;
        2'b01 : F_ALU_A_operand = ex_mem_reg.ALU_ALU_data;
        2'b10 : F_ALU_A_operand = data_mux_result;
        2'b11 : F_ALU_A_operand = ex_mem_reg.IS_is_data_mux_imm;
        default :  F_ALU_A_operand = 'x;
        endcase

        case(FAB_OP_F)
        2'b00 : F_ALU_B_operand = id_ex_reg.MUX_ALU_B;
        2'b01 : F_ALU_B_operand = ex_mem_reg.ALU_ALU_data;
        2'b10 : F_ALU_B_operand = data_mux_result;
        2'b11 : F_ALU_B_operand = ex_mem_reg.IS_is_data_mux_imm;
        default : F_ALU_B_operand = 'x;
        endcase

        case(FABA_OP_F)
        2'b00 : F_ALU_BRANCH_A_operand = id_ex_reg.REG_reg_ALU_BRANCH_rd0;
        2'b01 : F_ALU_BRANCH_A_operand = ex_mem_reg.ALU_ALU_data;
        2'b10 : F_ALU_BRANCH_A_operand = data_mux_result;
        2'b11 : F_ALU_BRANCH_A_operand = ex_mem_reg.IS_is_data_mux_imm;
        default : F_ALU_BRANCH_A_operand = 'x;
        endcase

        case(FABB_OP_F)
        2'b00 : F_ALU_BRANCH_B_operand = id_ex_reg.REG_reg_rd1;
        2'b01 : F_ALU_BRANCH_B_operand = ex_mem_reg.ALU_ALU_data;
        2'b10 : F_ALU_BRANCH_B_operand = data_mux_result;
        2'b11 : F_ALU_BRANCH_B_operand = ex_mem_reg.IS_is_data_mux_imm;
        default : F_ALU_BRANCH_B_operand = 'x;
        endcase
    end 



endmodule