module SignExtend (
    input logic [24:0] instruction_imm, //instruction[31:7]
    input logic [1:0] ImmSrc,
    output logic [31:0] imm_extended
);

/* ImmSrc
00/01 (Itype/Stype 12-bit signed imm)
10 (B-type 13-bit signed imm)
11 (J-type 21-bit signed imm)
*/

logic [31:0] Itype_imm, Stype_imm, Btype_imm, Jtype_imm;

assign Itype_imm = { {20{instruction_imm[24]}}, instruction_imm[24:13]};
assign Stype_imm = { {20{instruction_imm[24]}}, {instruction_imm[24:18], instruction_imm[4:0]}};
assign Btype_imm = { {20{instruction_imm[24]}}, {{instruction_imm[0], instruction_imm[23:18]}, {instruction_imm[4:1], 1'b0}}};
assign Jtype_imm = { {12{instruction_imm[24]}}, {{instruction_imm[12:5], instruction_imm[13]} , {instruction_imm[23:14], 1'b0}}};

assign imm_extended = (ImmSrc == 2'b00) ? Itype_imm :
    ( (ImmSrc == 2'b01) ? Stype_imm : ( (ImmSrc == 2'b10) ? Btype_imm : Jtype_imm));

endmodule: SignExtend