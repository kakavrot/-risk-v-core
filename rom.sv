module rom
(
    input logic [31:0] addr_command,
    output logic [31:0] command
);

logic [31:0] rom_0 [0:127];
logic [6:0] need_addr;

assign need_addr = addr_command[8:2];

assign command = rom_0[need_addr];

initial begin
for (int i = 0; i < 128; i++) rom_0[i] = 32'h00000013; // NOP (addi x0, x0, 0)
    rom_0[0] = 32'h00500093; // addi x1, x0, 5
    rom_0[1] = 32'h00700113; // addi x2, x0, 7
    rom_0[2] = 32'h002081b3; // add  x3, x1, x2
    rom_0[3] = 32'h00302023; // sw   x3, 0(x0)
    rom_0[4] = 32'h00002203; // lw   x4, 0(x0)
    rom_0[5] = 32'h00000063; // beq  x0, x0, 0
    //$readmemh("program.mem", rom_0);
end

endmodule