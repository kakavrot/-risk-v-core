module mem
(   
    input logic clk,
    input logic [31:0] addr,
    input logic [31:0] write_data,
    input logic [2:0] funct3,
    input logic write_enable,
    output logic [31:0] read_data
);

localparam logic [2:0] B = 3'b000;
localparam logic [2:0] H = 3'b001;
localparam logic [2:0] W = 3'b010;
localparam logic [2:0] LBU = 3'b100;
localparam logic [2:0] LHU = 3'b101;

logic [31:0] mem [0:2047];
logic [10:0] local_addr;
logic [1:0] byte_pointer;
logic [3:0] we_w;
logic [31:0] shift_data_w;
logic [31:0] shift_data_r;
logic [31:0] intermediate_read_data;
logic [2:0] funct3_m;
logic [1:0] byte_pointer_m;

assign local_addr = addr[12:2];
assign byte_pointer = addr[1:0];

always_comb 
begin
        we_w = 4'd0;
        shift_data_w = 32'd0;
        unique0 case(funct3)
        B : begin
            we_w = 4'b0001 << byte_pointer;
            shift_data_w = write_data << {byte_pointer, 3'd0};
        end
        H : begin
            we_w = 4'b0011 << byte_pointer;
            shift_data_w = write_data << {byte_pointer, 3'd0};
        end
        W : begin
            we_w = 4'b1111;
            shift_data_w = write_data;
        end

        default : ;
        
        endcase
end

always_ff @(posedge clk)
begin
    if(write_enable)
    begin
        if(we_w[0] == 1'b1) begin mem[local_addr][7:0] <= shift_data_w[7:0]; end
        if(we_w[1] == 1'b1) begin mem[local_addr][15:8] <= shift_data_w[15:8]; end
        if(we_w[2] == 1'b1) begin mem[local_addr][23:16] <= shift_data_w[23:16]; end
        if(we_w[3] == 1'b1) begin mem[local_addr][31:24] <= shift_data_w[31:24]; end
    end
end

always_comb
begin
    shift_data_r = intermediate_read_data >> {byte_pointer_m, 3'd0};
    read_data = 32'd0;

        unique0 case(funct3_m)
        B : begin
            read_data = {{24{shift_data_r[7]}}, shift_data_r[7:0]};
        end
        H : begin
            read_data = {{16{shift_data_r[15]}}, shift_data_r[15:0]};
        end
        W : begin
            read_data = shift_data_r;
        end

        LBU : read_data = {24'd0, shift_data_r[7:0]};

        LHU : read_data = {16'd0, shift_data_r[15:0]};

        default : ;
        endcase
end




always_ff @(posedge clk)
begin
    intermediate_read_data <= mem[local_addr];
    funct3_m <= funct3;
    byte_pointer_m <= byte_pointer;
end





endmodule