module top
(
    input logic clk,
    input logic rst_n,
    output  logic [31:0] led_0   
);

logic alu_branch_pc_load_en;
logic alu_branch_pc_load_en_ff;
logic [31:0] pc_plus_4_mux_rf;
logic [31:0] pc_rom_addr;
logic [31:0] rom_instruction;
logic [4:0] is_rf_rd_addr_0;
logic [4:0] is_rf_rd_addr_1;
logic [4:0] is_rf_wr_addr;
logic [31:0] is_mux_imm;
logic [2:0] is_alu_branch_funct3;
logic decoder_rf_wr_en;
logic [31:0] mux_data_rf;
logic [31:0] rf_rd_0;
logic [31:0] rf_rd_1;
logic [31:0] mux_A_ALU_A;
logic [31:0] mux_B_ALU_B;
logic [3:0] decoder_ALU_op;
logic [31:0] ALU_data;
logic decoder_mux_A_select;
logic decoder_mux_B_select;
logic [2:0] decoder_mem_funct3;
logic decoder_mem_wr_en;
logic [31:0] mem_rd;
logic cond_jump;
logic ucond_jump;
logic [1:0] decoder_data_mux;
logic ALU_BRANCH_load_flag;
logic [31:0] flush_wire;

logic [2:0] is_alu_branch_funct3_ID_EX;

logic [31:0] is_mux_imm_ID_EX;
logic [31:0] is_mux_imm_EX_MEM;
logic [31:0] is_mux_imm_MEM_WB;

logic [4:0] is_rf_wr_addr_ID_EX;
logic [4:0] is_rf_wr_addr_EX_MEM;
logic [4:0] is_rf_wr_addr_MEM_WB;

logic [31:0] mux_A_ALU_A_ID_EX;
logic [31:0] mux_B_ALU_B_ID_EX;

logic [31:0] ALU_data_EX_MEM;
logic [31:0] ALU_data_MEM_WB;

logic [31:0] rf_rd_0_ID_EX;
logic [31:0] rf_rd_1_ID_EX;
logic [31:0] rf_rd_1_EX_MEM;

logic decoder_mem_wr_en_ID_EX;
logic decoder_mem_wr_en_EX_MEM;

logic [2:0] decoder_mem_funct3_ID_EX;
logic [2:0] decoder_mem_funct3_EX_MEM;

logic [3:0] decoder_ALU_op_ID_EX;

logic cond_jump_ID_EX;
logic ucond_jump_ID_EX;

logic [1:0] decoder_data_mux_ID_EX;
logic [1:0] decoder_data_mux_EX_MEM;
logic [1:0] decoder_data_mux_MEM_WB;

logic decoder_rf_wr_en_ID_EX;
logic decoder_rf_wr_en_EX_MEM;
logic decoder_rf_wr_en_MEM_WB;

logic [31:0] pc_rom_addr_IF_ID;

logic [31:0] pc_plus_4_mux_rf_IF_ID;
logic [31:0] pc_plus_4_mux_rf_ID_EX;
logic [31:0] pc_plus_4_mux_rf_EX_MEM;
logic [31:0] pc_plus_4_mux_rf_MEM_WB;





always_ff @(posedge clk or negedge rst_n)
begin
    if(!rst_n)
    begin
        decoder_mem_wr_en_ID_EX <= 1'b0;
        decoder_mem_wr_en_EX_MEM <= 1'b0;
        cond_jump_ID_EX <= 1'b0;
        ucond_jump_ID_EX <= 1'b0;
        decoder_rf_wr_en_ID_EX <= 1'b0;
        decoder_rf_wr_en_EX_MEM <= 1'b0;
        decoder_rf_wr_en_MEM_WB <= 1'b0;
        alu_branch_pc_load_en_ff <= 1'b0;
    end else begin

    alu_branch_pc_load_en_ff <= alu_branch_pc_load_en;

    is_alu_branch_funct3_ID_EX <= is_alu_branch_funct3;

    is_mux_imm_ID_EX <= is_mux_imm;
    is_mux_imm_EX_MEM <= is_mux_imm_ID_EX;
    is_mux_imm_MEM_WB <= is_mux_imm_EX_MEM;

    is_rf_wr_addr_ID_EX <= is_rf_wr_addr;
    is_rf_wr_addr_EX_MEM <= is_rf_wr_addr_ID_EX;
    is_rf_wr_addr_MEM_WB <= is_rf_wr_addr_EX_MEM;

    mux_A_ALU_A_ID_EX <= mux_A_ALU_A;
    mux_B_ALU_B_ID_EX <= mux_B_ALU_B;

    ALU_data_EX_MEM <= ALU_data;
    ALU_data_MEM_WB <= ALU_data_EX_MEM;

    rf_rd_0_ID_EX <= rf_rd_0;
    rf_rd_1_ID_EX <= rf_rd_1;
    rf_rd_1_EX_MEM <= rf_rd_1_ID_EX;

    decoder_mem_wr_en_ID_EX <= decoder_mem_wr_en;
    decoder_mem_wr_en_EX_MEM <= decoder_mem_wr_en_ID_EX;

    decoder_mem_funct3_ID_EX <= decoder_mem_funct3;
    decoder_mem_funct3_EX_MEM <= decoder_mem_funct3_ID_EX;

    decoder_ALU_op_ID_EX <=  decoder_ALU_op;

    cond_jump_ID_EX <= cond_jump;
    ucond_jump_ID_EX <= ucond_jump;

    decoder_data_mux_ID_EX <= decoder_data_mux;
    decoder_data_mux_EX_MEM <= decoder_data_mux_ID_EX;
    decoder_data_mux_MEM_WB <= decoder_data_mux_EX_MEM;

    decoder_rf_wr_en_ID_EX <= decoder_rf_wr_en;
    decoder_rf_wr_en_EX_MEM <= decoder_rf_wr_en_ID_EX;
    decoder_rf_wr_en_MEM_WB <= decoder_rf_wr_en_EX_MEM;

    pc_rom_addr_IF_ID <= pc_rom_addr;

    pc_plus_4_mux_rf_IF_ID <= pc_plus_4_mux_rf;
    pc_plus_4_mux_rf_ID_EX <= pc_plus_4_mux_rf_IF_ID;
    pc_plus_4_mux_rf_EX_MEM <= pc_plus_4_mux_rf_ID_EX;
    pc_plus_4_mux_rf_MEM_WB <= pc_plus_4_mux_rf_EX_MEM;

    end
end












program_counter program_counter_0
(
    .clk(clk),
    .rst_n(rst_n),
    .load_flag(alu_branch_pc_load_en),
    .counter_from_alu(ALU_data),
    .counter_plus_4(pc_plus_4_mux_rf),
    .counter_command(pc_rom_addr)
);

(* dont_touch = "yes" *) rom rom_0
(
    .clk(clk),
    .addr_command(pc_rom_addr),
    .command(rom_instruction)
);

assign flush_wire = (alu_branch_pc_load_en || alu_branch_pc_load_en_ff) ? 32'h00000013 : rom_instruction;

instruction_slicer instruction_slicer_0
(
    .instruction(flush_wire),
    .read_addr_0(is_rf_rd_addr_0),
    .read_addr_1(is_rf_rd_addr_1),
    .write_addr(is_rf_wr_addr),
    .imm(is_mux_imm),
    .funct3(is_alu_branch_funct3)
);

reg_file reg_file_0
(
    .clk(clk),
    .rst_n(rst_n),
    .write_enable(decoder_rf_wr_en_MEM_WB),
    .read_addr_0(is_rf_rd_addr_0),
    .read_addr_1(is_rf_rd_addr_1),
    .write_addr(is_rf_wr_addr_MEM_WB),
    .inp_data(mux_data_rf),
    .read_data_0(rf_rd_0),
    .read_data_1(rf_rd_1)
);

always_comb
begin
    case(decoder_mux_A_select)
    1'b0 : mux_A_ALU_A = rf_rd_0;
    1'b1 : mux_A_ALU_A = pc_rom_addr_IF_ID;
    default begin
        mux_A_ALU_A = 'x;
    end
    endcase

    case(decoder_mux_B_select)
    1'b0 : mux_B_ALU_B = rf_rd_1;
    1'b1 : mux_B_ALU_B = is_mux_imm;
    default begin
        mux_B_ALU_B = 'x;
    end
    endcase

    case(decoder_data_mux_MEM_WB)
    2'b00 : mux_data_rf = ALU_data_MEM_WB;
    2'b01 : mux_data_rf = mem_rd;
    2'b10 : mux_data_rf = pc_plus_4_mux_rf_MEM_WB;
    2'b11 : mux_data_rf = is_mux_imm_MEM_WB;
    default begin
        mux_data_rf = 'x;
    end
    endcase
end

ALU ALU_0
(
    .A_operand(mux_A_ALU_A_ID_EX),
    .B_operand(mux_B_ALU_B_ID_EX),
    .opcode_from_decoder(decoder_ALU_op_ID_EX),
    .ALU_result(ALU_data)
);

mem mem_0
(
    .clk(clk),
    .addr(ALU_data_EX_MEM),
    .write_data(rf_rd_1_EX_MEM),
    .funct3(decoder_mem_funct3_EX_MEM),
    .write_enable(decoder_mem_wr_en_EX_MEM),
    .read_data(mem_rd)
);

decoder decoder_0
(
    .command(flush_wire),
    .write_enable_mem(decoder_mem_wr_en),
    .funct3(decoder_mem_funct3),
    .cond_jump(cond_jump),
    .ucond_jump(ucond_jump),
    .mux_a(decoder_mux_A_select),
    .mux_b(decoder_mux_B_select),
    .data_mux(decoder_data_mux),
    .write_enable_reg(decoder_rf_wr_en),
    .opcode_from_decoder_for_ALU(decoder_ALU_op)
);

ALU_BRANCH ALU_BRANCH_0
(
    .A_operand(rf_rd_0_ID_EX),
    .B_operand(rf_rd_1_ID_EX),
    .funct3(is_alu_branch_funct3_ID_EX),
    .load_flag(ALU_BRANCH_load_flag)
);
assign alu_branch_pc_load_en = ucond_jump_ID_EX || (cond_jump_ID_EX && ALU_BRANCH_load_flag );
assign led_0 = mem_rd ^ ALU_data;






endmodule