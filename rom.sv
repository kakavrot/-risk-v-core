module rom
(
    input logic clk,
    input logic [31:0] addr_command,
    output logic [31:0] command
);

logic [31:0] rom_0 [0:2047];
logic [10:0] need_addr;

always_ff @(posedge clk)
begin
    need_addr <= addr_command[12:2];
end
assign command = rom_0[need_addr];

initial begin
    for (int i = 0; i < 128; i++) rom_0[i] = 32'h00000013; // NOP
    $readmemh("program.mem", rom_0);
end


endmodule