module RegFile #(parameter SIZE = 32)(
    input logic [4:0] read_address1, read_address2, write_address3,
    input logic clk, write_enable3,
    input logic [31:0] write_data3,
    output logic [31:0] read_data1, read_data2
);

logic [31:0] regs [0:SIZE-1];

always_ff @(posedge clk) begin
    if (write_enable3)
        regs[write_address3] <= write_data3;
end

assign read_data1 = regs[read_address1];
assign read_data2 = regs[read_address2];

endmodule: RegFile