module DMEM #(parameter SIZE = 128) (
    input logic clk, write_enable,
    input logic [31:0] rw_address, write_data,
    output logic [31:0] read_data
);

// 1) small SIZE chosen to reduce footprint in Verilator simulations
// 2) to keep the programs' address space disjoint from the Spike BOOTROM addresses, PC values are large
// SOLUTION: memory address space is circular!
logic [31:0] dmem_ram [0:SIZE-1];

logic [$clog2(SIZE)-1:0] word_addr;
assign word_addr = rw_address[$clog2(SIZE)-1:0];

always_ff @(posedge clk) begin
    if (write_enable)
        dmem_ram[word_addr] <= write_data;
    read_data <= dmem_ram[word_addr];
end

endmodule: DMEM