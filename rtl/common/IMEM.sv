module IMEM #(parameter SIZE = 128) (
    input  logic [31:0] read_address,
    output logic [31:0] read_data
);

logic [31:0] imem_rom [0:SIZE-1];

assign read_data = imem_rom[read_address[8:2]];

endmodule: IMEM