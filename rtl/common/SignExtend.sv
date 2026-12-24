module SignExtend #(parameter IMM_SIZE = 12)(
    input logic [IMM_SIZE-1:0] imm,
    output logic [31:0] imm_extended
);

localparam BITS_TO_FILL = 32 - IMM_SIZE;
assign imm_extended = {{BITS_TO_FILL{imm[IMM_SIZE-1]}}, imm};

endmodule: SignExtend