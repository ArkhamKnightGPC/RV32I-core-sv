module datapath(
    input logic clk, rst_n, MEM_write_enable, RegFile_write_enable3,
        IRWrite, MEM_AdrSrc, PCWrite,
    input logic [1:0] ResultSrc, ALU_SrcA_select, ALU_SrcB_select,
    input logic [2:0] ALUControl, ImmSrc,
    output logic ALU_Zero,
    output logic [6:0] opcode,
    output logic [2:0] funct3,
    output logic [6:0] funct7
);

logic [31:0] PC, PCPlus4, PCNext, OldPC, instruction, imm_extended, RegFile_read_data1,
    RegFile_read_data2, RegFile_write_data3, ALUResult, MEM_read_data, PCTarget,
    MEM_rw_address, MEM_read_data_FF, RegFile_read_data1_FF, RegFile_read_data2_FF,
    ALUResult_FF, ALU_SrcA, ALU_SrcB, Result;
logic [4:0] rs1, rs2, rd; // source (rs1 and rs2) and destination (rd) registers are at the same position in all instruction formats to simplify decoding

// State elements of RISC-V CPU

PC state_PC (
    .clk(clk),
    .rst_n(rst_n),
    .clk_en(PCWrite),
    .PCNext(PCNext),
    .PC(PC)
);
assign PCPlus4 = PC + 32'd4;
assign PCTarget = PC + imm_extended; //target address for branch instructions (Btype)
assign PCNext = Result;

DMEM state_MEM(
    .clk(clk),
    .rw_address(MEM_rw_address),
    .write_data(RegFile_read_data2),
    .write_enable(MEM_write_enable),
    .read_data(MEM_read_data)
);
assign MEM_rw_address = (MEM_AdrSrc == 1'b0) ? PC : Result;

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
// Itype uses MEM_read_data, Rtype uses ALUResult, Jtype uses PCPlus4
assign RegFile_write_data3 = Result;

// Stage Registers

always_ff @(posedge clk) begin :
    //Instruction Register (Stage 1: Instruction Fetch)
    if (IRWrite == 1'b1) begin
        instruction <= MEM_read_data;
        OldPC <= PC;
    end
    // Stage 2: Instruction Decode
    RegFile_read_data1_FF <= RegFile_read_data1;
    RegFile_read_data2_FF <= RegFile_read_data2;
    // Stage 3: Execute
    ALUResult_FF <= ALUResult;
    //Stage 4 - 5: Memory Access - Write Back
    MEM_read_data_FF <= MEM_read_data;RegFile_read_data1_FF; //Write Data Register
end

assign Result = (ResultSrc == 2'b00) ? ALUResult_FF :
 ( (ResultSrc == 2'b01) ? MEM_read_data_FF : ALUResult);

// decode instruction arguments

assign opcode = instruction[6:0];
assign rs1 = instruction[19:15];
assign rs2 = instruction[24:20];
assign rd = instruction[11:7];
assign funct3 = instruction[14:12];
assign funct7 = instruction[31:25];

// Non-state elements

SignExtend Imm_SignExtend(
    .instruction_imm(instruction[31:7]),
    .ImmSrc(ImmSrc),
    .imm_extended(imm_extended)
);

ALU ALU(
    .SrcA(ALU_SrcA),
    .SrcB(ALU_SrcB),
    .ALUControl(ALUControl),
    .Zero(ALU_Zero),
    .ALUResult(ALUResult)
);
assign ALU_SrcA = (ALU_SrcA_select == 2'b00) ? PC :
    ( (ALU_SrcA_select == 2'b01) ? OldPC : RegFile_read_data1_FF );
// Itype and Stype use imm_extended, Rtype uses RegFile_read_data2
assign ALU_SrcB = (ALU_SrcB_select == 2'b00) ? RegFile_read_data2_FF :
    ( (ALU_SrcB_select == 2'b01) ? imm_extended : 32'h00000004 );


endmodule: datapath