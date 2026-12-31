module control_unit(
    input logic clk, rst_n, ALU_Zero,
    input logic [6:0] opcode,
    input logic [2:0] funct3,
    input logic [6:0] funct7,
    output logic PCSrc, ALUSrc, DMEM_write_enable, RegFile_write_enable3,
    output logic [1:0] ResultSrc,
    output logic [2:0] ALUControl, ImmSrc
);

logic Itype,    // 001 0011
    Stype,      // 010 0011
    Rtype,      // 011 0011
    Btype,      // 110 0011
    Jtype,      // 110 1111
    Utype;      // 011 0111
assign Itype = ~opcode[5];
assign Stype = (~opcode[6]) & opcode[5] & (~opcode[4]);
assign Rtype = (~opcode[6]) & opcode[5] & opcode[4] & (~opcode[2]);
assign Btype = opcode[6] & (~opcode[3]);
assign Jtype = opcode[6] & opcode[3];
assign Utype = (~opcode[6]) & opcode[5] & opcode[4] & opcode[2];
logic [1:0] ALUOp;

//Main Decoder
assign RegFile_write_enable3 = Itype | Rtype | Jtype | Utype;
assign ImmSrc = {Utype, Btype | Jtype, Stype | Jtype};
assign ALUSrc = Itype | Stype | Jtype | Utype;
assign DMEM_write_enable = Stype;
assign ResultSrc = { Jtype , (Itype & (~opcode[4])) }; //01 for lw, 00 for addi
assign PCSrc = (Btype & ALU_Zero) | Jtype;

//ALU Decoder
logic arith, op_sub, op_slt, op_or, op_and;
assign ALUOp = {Rtype, Btype};
assign op_sub = (~ALUOp[1] & ALUOp[0]) | (ALUOp[1] & ~ALUOp[0] & ~funct3[2] & ~funct3[1] & ~funct3[0] & opcode[5] & funct7[5]);
assign op_slt = ALUOp[1] & ~ALUOp[0] & ~funct3[2] & funct3[1] & ~funct3[0];
assign op_or = ALUOp[1] & ~ALUOp[0] & funct3[2] & funct3[1] & ~funct3[0];
assign op_and = ALUOp[1] & ~ALUOp[0] & funct3[2] & funct3[1] & funct3[0];

logic ALUControl_0, ALUControl_1, ALUControl_2;
assign ALUControl_0 = op_sub | op_slt | op_or;
assign ALUControl_1 = op_or | op_and;
assign ALUControl_2 = op_slt;
assign ALUControl = {{ALUControl_2, ALUControl_1}, ALUControl_0};

endmodule: control_unit