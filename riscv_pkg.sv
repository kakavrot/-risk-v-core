package riscv_pkg;

    typedef struct packed {
        logic is_sub;  
        logic is_sll; 
        logic is_sra;  
        logic is_slt; 
        logic is_sltu; 
        logic is_jalr; 
        logic sel_sum;  
        logic sel_shf;  
        logic sel_xor;  
        logic sel_or;   
        logic sel_and;  
    } alu_ctrl_t;

    typedef struct packed {
        logic [31:0] counter;
        logic [31:0] counter_plus_4;
    } IF0_ID_t;

    typedef struct packed {
        logic [31:0] counter;
        logic [31:0] counter_plus_4;
    } IF1_ID_t;

    typedef struct packed {
       logic [31:0] counter_plus_4;
       logic [31:0] counter;
       logic [1:0] D_decoder_data_mux;
       logic D_decoder_we_reg;
       logic [3:0] D_decoder_mux_A;
       logic [3:0] D_decoder_mux_B;
       logic D_decoder_cond_jump;
       logic D_decoder_ucond_jump;
       alu_ctrl_t D_decoder_ALU_op;
       logic [2:0] D_decoder_mem_funct3;
       logic D_decoder_we_mem;
       logic [2:0] IS_is_comparator_funct3;
       logic [4:0] IS_is_regs_wr_addr;
       logic [31:0] IS_is_imm;
       logic [31:0] regs_rd_0;
       logic [31:0] regs_rd_1;
    } ID_EX_t;

    typedef struct packed {
        logic [31:0] counter_plus_4;
        logic [1:0] D_decoder_data_mux;
        logic D_decoder_we_reg;
        logic [2:0] D_decoder_mem_funct3;
        logic D_decoder_we_mem;
        logic [4:0] IS_is_regs_wr_addr;
        logic [31:0] IS_is_imm;
        logic [31:0] regs_rd_1;
        logic [31:0] ALU_result;
        logic load_flag;
        logic D_decoder_cond_jump;
        logic D_decoder_ucond_jump;
    } EX_MEM_t;

    typedef struct packed {
        logic [31:0] counter_plus_4;
        logic [1:0] D_decoder_data_mux;
        logic D_decoder_we_reg;
        logic [4:0] IS_is_regs_wr_addr;
        logic [31:0] IS_is_imm;
        logic [31:0] ALU_result;
    } MEM_WB_t;


endpackage