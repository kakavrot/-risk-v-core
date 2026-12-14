package riscv_pkg;

    typedef struct packed {
        logic [31:0] counter;
        logic [31:0] counter_plus_4;
    } IF_ID_t;

    typedef struct packed {
        logic [31:0] counter_plus_4;
        logic D_decoder_mem_we;
        logic [2:0] D_decoder_mem_funct3;
        logic D_decoder_cond_jump;
        logic D_decoder_ucond_jump;
        logic [3:0] D_decoder_ALU_OP;
        logic [1:0] D_decoder_data_mux_OP;
        logic D_decoder_reg_we;
        logic D_decoder_mux_A;
        logic D_decoder_mux_B;
        logic [2:0] IS_is_ALU_BRANCH_funct3;
        logic [4:0] IS_is_reg_wr_addr;
        logic [31:0] IS_is_data_mux_imm;
        logic [31:0] REG_reg_ALU_BRANCH_rd0;
        logic [31:0] REG_reg_rd1;
        logic [31:0] MUX_ALU_A;
        logic [31:0] MUX_ALU_B;
	    logic [4:0] IS_is_reg_rd_0;
	    logic [4:0] IS_is_reg_rd_1;
    } ID_EX_t;

    typedef struct packed {
        logic [31:0] counter_plus_4;
        logic D_decoder_mem_we;
        logic [2:0] D_decoder_mem_funct3;
        logic [1:0] D_decoder_data_mux_OP;
        logic D_decoder_reg_we;
        logic [4:0] IS_is_reg_wr_addr;
        logic [31:0] IS_is_data_mux_imm;
        logic [31:0] REG_reg_rd1;
        logic [31:0] ALU_ALU_data;
    } EX_MEM_t;

    typedef struct packed {
        logic [31:0] counter_plus_4;
        logic [1:0] D_decoder_data_mux_OP;
        logic D_decoder_reg_we;
        logic [4:0] IS_is_reg_wr_addr;
        logic [31:0] IS_is_data_mux_imm;
        logic [31:0] ALU_ALU_data;
    } MEM_WB_t;


endpackage