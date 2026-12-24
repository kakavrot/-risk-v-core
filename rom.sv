module rom
(
    input logic clk,
    input logic [31:0] addr_command,
    output logic [31:0] command
);

logic [31:0] rom_0 [0:2047];
logic [10:0] need_addr;
logic [31:0] command_raw;

always_ff @(posedge  clk)
begin
        need_addr <= addr_command[12:2];
        command_raw <= rom_0[need_addr];
end

assign command = command_raw;

initial begin
    for (int i = 0; i < 2048; i++) rom_0[i] = 32'h00000013;
    $readmemh("program.mem", rom_0);
end


endmodule