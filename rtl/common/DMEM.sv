module DMEM #(parameter SIZE = 128) (
    input logic clk, write_enable,
    input logic [31:0] rw_address, write_data,
    output logic [31:0] read_data
);

logic [31:0] dmem_ram [0:SIZE-1];

always_ff @(posedge clk) begin
    if(write_enable)
        dmem_ram[rw_address] <= write_data;
    read_data <= dmem_ram[rw_address];
end

endmodule: DMEM