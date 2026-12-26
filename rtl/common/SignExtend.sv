module SignExtend (
    input logic [24:0] instruction_imm, //instruction[31:7]
    input logic [1:0] ImmSrc, // 00/01 (Itype/Stype 12-bit signed imm), 10 (B-type 13-bit signed imm)
    output logic [31:0] imm_extended
);

logic [11:0] Itype_imm, Stype_imm, Btype_imm, imm;
assign Itype_imm = instruction_imm[24:13];
assign Stype_imm = {instruction_imm[24:18], instruction_imm[4:0]};
assign Btype_imm = {{instruction_imm[0], instruction_imm[23:18]}, {instruction_imm[4:1], 1'b0}};
assign imm = (ImmSrc == 00) ? Itype_imm : ( (ImmSrc == 01) ? Stype_imm : Btype_imm);

localparam BITS_TO_FILL = 20; // 32 - IMM_SIZE
assign imm_extended = {{BITS_TO_FILL{instruction_imm[24]}}, imm};

endmodule: SignExtend