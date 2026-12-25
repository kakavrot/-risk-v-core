module instruction_slicer
(
    input  logic [31:0] instruction,
    output logic [4:0]  read_addr_0,
    output logic [4:0]  read_addr_1,
    output logic [4:0]  write_addr,
    output logic [31:0] imm,
    output logic [2:0]  funct3 
);

localparam logic [6:0] B_type       = 7'b1100011;
localparam logic [6:0] I_type_ALU   = 7'b0010011;
localparam logic [6:0] I_type_LOAD  = 7'b0000011;
localparam logic [6:0] I_type_JALR  = 7'b1100111;
localparam logic [6:0] J_type       = 7'b1101111;
localparam logic [6:0] R_type       = 7'b0110011;
localparam logic [6:0] S_type       = 7'b0100011;
localparam logic [6:0] U_type_upper = 7'b0110111;
localparam logic [6:0] U_type_pc    = 7'b0010111;

logic [6:0] slice;

assign slice       = instruction[6:0];
assign write_addr  = instruction[11:7];
assign funct3      = instruction[14:12];
assign read_addr_0 = instruction[19:15];
assign read_addr_1 = instruction[24:20];

always_comb begin
    imm = 32'd0;

    unique0 case (slice)
        B_type : begin
            imm = {{20{instruction[31]}}, instruction[7], instruction[30:25], instruction[11:8], 1'b0};
        end

        I_type_ALU, I_type_JALR, I_type_LOAD : begin
            imm = {{20{instruction[31]}}, instruction[31:20]};
        end

        J_type : begin
            imm = {{12{instruction[31]}}, instruction[19:12], instruction[20], instruction[30:21], 1'b0};
        end

        S_type : begin
            imm = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]};
        end

        U_type_pc, U_type_upper : begin
            imm = {instruction[31:12], 12'b0};
        end

        default : begin
            imm = 32'd0;
        end
    endcase
end

endmodule
