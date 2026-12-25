module decoder
import riscv_pkg::*;
(
    input  logic [31:0] command,
    output logic        write_enable_mem,
    output logic [2:0]  funct3,
    output logic        cond_jump,
    output logic        ucond_jump,
    output logic        mux_a,
    output logic        mux_b,
    output logic [1:0]  data_mux,
    output logic        write_enable_reg,
    output alu_ctrl_t   opcode_from_decoder_for_ALU
);

logic [6:0] opcode;
logic [3:0] raw_alu_op; // Промежуточный 4-битный код внутри стадии ID

assign opcode = command[6:0];

localparam logic [6:0] B     = 7'b1100011;
localparam logic [6:0] I_A   = 7'b0010011;
localparam logic [6:0] I_L   = 7'b0000011;
localparam logic [6:0] I_J   = 7'b1100111;
localparam logic [6:0] J     = 7'b1101111;
localparam logic [6:0] R     = 7'b0110011;
localparam logic [6:0] S     = 7'b0100011;
localparam logic [6:0] U_I   = 7'b0110111;
localparam logic [6:0] U_IPC = 7'b0010111;

always_comb begin
    write_enable_mem = 1'b0;
    funct3           = 3'b000;
    cond_jump        = 1'b0;
    ucond_jump       = 1'b0;
    mux_a            = 1'b0;
    mux_b            = 1'b0;
    data_mux         = 2'b00;
    write_enable_reg = 1'b0;
    raw_alu_op       = 4'b0000;

    unique case (opcode)
        B : begin
            raw_alu_op = 4'b0000;
            mux_a      = 1'b1;
            mux_b      = 1'b1;
            cond_jump  = 1'b1;
            funct3     = command[14:12];
        end

        I_A : begin 
            raw_alu_op       = (command[14:12] == 3'b101) ? {command[14:12], command[30]} : {command[14:12], 1'b0};
            mux_a            = 1'b0;
            mux_b            = 1'b1;
            write_enable_reg = 1'b1;
            data_mux         = 2'b00;
        end

        I_L : begin
            raw_alu_op       = 4'b0000;
            mux_a            = 1'b0;
            mux_b            = 1'b1;
            write_enable_reg = 1'b1;
            data_mux         = 2'b01;
            funct3           = command[14:12];
        end

        I_J : begin
            raw_alu_op       = 4'b1111;
            mux_a            = 1'b0;
            mux_b            = 1'b1;
            write_enable_reg = 1'b1;
            data_mux         = 2'b10;
            ucond_jump       = 1'b1;
        end

        J : begin
            raw_alu_op       = 4'b0000;
            mux_a            = 1'b1;
            mux_b            = 1'b1;
            write_enable_reg = 1'b1;
            data_mux         = 2'b10;
            ucond_jump       = 1'b1;
        end

        R : begin
            raw_alu_op       = {command[14:12], command[30]};
            mux_a            = 1'b0;
            mux_b            = 1'b0;
            write_enable_reg = 1'b1;
            data_mux         = 2'b00;
        end

        S : begin
            raw_alu_op       = 4'b0000;
            mux_a            = 1'b0;
            mux_b            = 1'b1;
            write_enable_mem = 1'b1;
            funct3           = command[14:12];
        end

        U_I : begin
            raw_alu_op       = 4'b0000;
            write_enable_reg = 1'b1;
            data_mux         = 2'b11;
        end

        U_IPC : begin
            raw_alu_op       = 4'b0000;
            mux_a            = 1'b1;
            mux_b            = 1'b1;
            write_enable_reg = 1'b1;
            data_mux         = 2'b00;
        end

        default : ;
    endcase

    opcode_from_decoder_for_ALU = '0;
    unique case (raw_alu_op)
        4'b0000 : opcode_from_decoder_for_ALU.sel_sum = 1'b1; 
        4'b0001 : begin                                       
            opcode_from_decoder_for_ALU.is_sub  = 1'b1;
            opcode_from_decoder_for_ALU.sel_sum = 1'b1;
        end
        4'b0010 : begin                                      
            opcode_from_decoder_for_ALU.is_sll  = 1'b1;
            opcode_from_decoder_for_ALU.sel_shf = 1'b1;
        end
        4'b0100 : begin                                     
            opcode_from_decoder_for_ALU.is_sub  = 1'b1;
            opcode_from_decoder_for_ALU.is_slt  = 1'b1;
        end
        4'b0110 : begin                                       
            opcode_from_decoder_for_ALU.is_sub  = 1'b1;
            opcode_from_decoder_for_ALU.is_sltu = 1'b1;
        end
        4'b1000 : opcode_from_decoder_for_ALU.sel_xor = 1'b1; 
        4'b1010 : opcode_from_decoder_for_ALU.sel_shf = 1'b1; 
        4'b1011 : begin                                       
            opcode_from_decoder_for_ALU.is_sra  = 1'b1;
            opcode_from_decoder_for_ALU.sel_shf = 1'b1;
        end
        4'b1100 : opcode_from_decoder_for_ALU.sel_or  = 1'b1; 
        4'b1110 : opcode_from_decoder_for_ALU.sel_and = 1'b1; 
        4'b1111 : begin                                       
            opcode_from_decoder_for_ALU.sel_sum = 1'b1;
            opcode_from_decoder_for_ALU.is_jalr = 1'b1;
        end
        default : ;
    endcase
end

endmodule
