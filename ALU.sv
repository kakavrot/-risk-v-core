module ALU
import riscv_pkg::*;
(
    input  logic [31:0] A_operand,
    input  logic [31:0] A_operand_reg,
    input  logic [31:0] B_operand,
    input  logic [4:0]  B_shamt,
    input  alu_ctrl_t   opcode_from_decoder,
    output logic [31:0] ALU_result
);

logic [31:0] b_mod;
logic [31:0] sum;
logic        cout;
logic        slt_bit;
logic        sltu_bit;

assign b_mod = opcode_from_decoder.is_sub ? ~B_operand : B_operand;
assign {cout, sum} = {1'b0, A_operand} + {1'b0, b_mod} + {32'd0, opcode_from_decoder.is_sub};

assign sltu_bit = ~cout;
assign slt_bit  = (A_operand[31] != B_operand[31]) ? A_operand[31] : sum[31];

logic [4:0]  shamt;
logic [31:0] a_reversed;
logic [31:0] shift_in;
logic        sign_ext;
logic [32:0] shift_raw;
logic [31:0] shift_res;

assign shamt = B_shamt;

always_comb begin
    for (int i = 0; i < 32; i++) begin
        a_reversed[i] = A_operand_reg[31 - i];
    end
end

assign shift_in = opcode_from_decoder.is_sll ? a_reversed : A_operand_reg;
assign sign_ext = opcode_from_decoder.is_sra ? A_operand_reg[31] : 1'b0;

assign shift_raw = $signed({sign_ext, shift_in}) >>> shamt;

always_comb begin
    for (int i = 0; i < 32; i++) begin
        shift_res[i] = opcode_from_decoder.is_sll ? shift_raw[31 - i] : shift_raw[i];
    end
end

logic [31:0] sum_masked;
logic [31:0] alu_mux_out;

assign sum_masked = {sum[31:1], sum[0] & ~opcode_from_decoder.is_jalr};

assign alu_mux_out = ({32{opcode_from_decoder.sel_sum}} & sum_masked)              |
                     ({32{opcode_from_decoder.sel_shf}} & shift_res)               |
                     ({32{opcode_from_decoder.sel_xor}} & (A_operand ^ B_operand)) |
                     ({32{opcode_from_decoder.sel_or}}  & (A_operand | B_operand)) |
                     ({32{opcode_from_decoder.sel_and}} & (A_operand & B_operand));

assign ALU_result[31:1] = alu_mux_out[31:1];
assign ALU_result[0]    = alu_mux_out[0] | 
                          (opcode_from_decoder.is_slt  & slt_bit) | 
                          (opcode_from_decoder.is_sltu & sltu_bit);

endmodule
