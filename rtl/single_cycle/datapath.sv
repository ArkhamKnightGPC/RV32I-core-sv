module datapath(
    input logic clk, rst_n, PCSrc, ALUSrc, DMEM_write_enable, RegFile_write_enable3,
    input logic [1:0] ResultSrc,
    input logic [2:0] ALUControl, ImmSrc,
    output logic ALU_Zero,
    output logic [6:0] opcode,
    output logic [2:0] funct3,
    output logic [6:0] funct7
);

// State elements of RISC-V CPU

logic [31:0] PC, PCPlus4, PCNext, instruction, imm_extended, RegFile_read_data1,
    RegFile_read_data2, RegFile_write_data3, ALU_SrcB, ALUResult, DMEM_read_data,
    PCTarget;
logic [4:0] rs1, rs2, rd; // source (rs1 and rs2) and destination (rd) registers are at the same position in all instruction formats to simplify decoding

PC state_PC (
    .clk(clk),
    .rst_n(rst_n),
    .clk_en(1'b1),
    .PCNext(PCNext),
    .PC(PC)
);
assign PCPlus4 = PC + 32'd4;
assign PCTarget = PC + imm_extended; //target address for branch instructions (Btype)
assign PCNext = (PCSrc == 0) ? PCPlus4 : PCTarget;

IMEM state_IMEM (
    .read_address(PC),
    .read_data(instruction)
);

// decode instruction arguments
assign opcode = instruction[6:0];
assign rs1 = instruction[19:15];
assign rs2 = instruction[24:20];
assign rd = instruction[11:7];
assign funct3 = instruction[14:12];
assign funct7 = instruction[31:25];

// Itype uses DMEM_read_data, Rtype uses ALUResult, Jtype uses PCPlus4
assign RegFile_write_data3 = (ResultSrc == 2'b00) ? ALUResult :
 ( (ResultSrc == 2'b01) ? DMEM_read_data : PCPlus4);

RegFile state_RegFile(
    .clk(clk),
    .read_address1(rs1),
    .read_address2(rs2),
    .write_address3(rd),
    .write_enable3(RegFile_write_enable3),
    .write_data3(RegFile_write_data3),
    .read_data1(RegFile_read_data1),
    .read_data2(RegFile_read_data2)
);

DMEM state_DMEM(
    .clk(clk),
    .rw_address(ALUResult),
    .write_data(RegFile_read_data2),
    .write_enable(DMEM_write_enable),
    .read_data(DMEM_read_data)
);

// Non-state elements

SignExtend Imm_SignExtend(
    .instruction_imm(instruction[31:7]),
    .ImmSrc(ImmSrc),
    .imm_extended(imm_extended)
);

// Itype and Stype use imm_extended, Rtype uses RegFile_read_data2
assign ALU_SrcB = (ALUSrc == 0) ? RegFile_read_data2 : imm_extended;
ALU ALU(
    .SrcA(RegFile_read_data1),
    .SrcB(ALU_SrcB),
    .ALUControl(ALUControl),
    .Zero(ALU_Zero),
    .ALUResult(ALUResult)
);


endmodule: datapath