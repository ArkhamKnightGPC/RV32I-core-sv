module SignExtend (
    input logic [24:0] instruction_imm, //instruction[31:7]
    input logic ImmSrc,
    output logic [31:0] imm_extended
);

logic [11:0] Itype_imm, Stype_imm, imm;
assign Itype_imm = instruction_imm[24:13];
assign Stype_imm = {instruction_imm[24:18], instruction_imm[4:0]};
assign imm = (ImmSrc == 0) ? Itype_imm : Stype_imm;

localparam BITS_TO_FILL = 20; // 32 - IMM_SIZE
assign imm_extended = {{BITS_TO_FILL{imm[IMM_SIZE-1]}}, imm};

endmodule: SignExtend