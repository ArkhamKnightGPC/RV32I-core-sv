module core(
    input logic clk, rst_n
);

logic ALU_Zero;
logic [6:0] opcode;
logic [2:0] funct3;
logic [6:0] funct7;
logic PCSrc, ALUSrc, DMEM_write_enable, RegFile_write_enable3;
logic [1:0] ImmSrc, ResultSrc;
logic [2:0] ALUControl;

datapath core_datapath(
    .clk(clk),
    .rst_n(rst_n),
    .PCSrc(PCSrc),
    .ALUSrc(ALUSrc),
    .ALUControl(ALUControl),
    .DMEM_write_enable(DMEM_write_enable),
    .ResultSrc(ResultSrc),
    .RegFile_write_enable3(RegFile_write_enable3),
    .ImmSrc(ImmSrc),
    .ALU_Zero(ALU_Zero),
    .opcode(opcode),
    .funct3(funct3),
    .funct7(funct7)
);

control_unit core_control_unit(
    .clk(clk),
    .rst_n(rst_n),
    .ALU_Zero(ALU_Zero),
    .opcode(opcode),
    .funct3(funct3),
    .funct7(funct7),
    .PCSrc(PCSrc),
    .ALUSrc(ALUSrc),
    .ALUControl(ALUControl),
    .DMEM_write_enable(DMEM_write_enable),
    .ResultSrc(ResultSrc),
    .RegFile_write_enable3(RegFile_write_enable3),
    .ImmSrc(ImmSrc)
);

endmodule: core