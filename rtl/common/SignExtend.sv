module SignExtend (
    input logic [24:0] instruction_imm, //instruction[31:7]
    input logic [2:0] ImmSrc,
    output logic [31:0] imm_extended
);

/* ImmSrc
000/001 (Itype/Stype 12-bit signed imm)
010 (B-type 13-bit signed imm)
011 (J-type 21-bit signed imm)
100 (U-type 20-bit upper imm)
*/

logic [31:0] Itype_imm, Stype_imm, Btype_imm, Jtype_imm, Utype_imm;

assign Itype_imm = { {20{instruction_imm[24]}}, instruction_imm[24:13]};
assign Stype_imm = { {20{instruction_imm[24]}}, {instruction_imm[24:18], instruction_imm[4:0]}};
assign Btype_imm = { {20{instruction_imm[24]}}, {{instruction_imm[0], instruction_imm[23:18]}, {instruction_imm[4:1], 1'b0}}};
assign Jtype_imm = { {12{instruction_imm[24]}}, {{instruction_imm[12:5], instruction_imm[13]} , {instruction_imm[23:14], 1'b0}}};
assign Utype_imm = { instruction_imm[24:5], 12'b000000000000 };

assign imm_extended = (ImmSrc == 3'b000) ? Itype_imm :
    ( (ImmSrc == 3'b001) ? Stype_imm : ( (ImmSrc == 3'b010) ? Btype_imm : ( (ImmSrc == 3'b011) ? Jtype_imm : Utype_imm)));

endmodule: SignExtend