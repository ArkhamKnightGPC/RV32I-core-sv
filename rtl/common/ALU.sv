module ALU (
    input logic [31:0] SrcA, SrcB,
    input logic [2:0] ALUControl,
    output logic Zero,
    output logic [31:0] ALUResult
);

/*
000 Add
001 Subtract
010 AND
011 OR
101 SLT
*/

assign Zero = (SrcA == SrcB) ? 1'b1 : 1'b0;

always_comb begin
    case (ALUControl)
        3'b000: ALUResult = SrcA + SrcB;
        3'b001: ALUResult = SrcA - SrcB;
        3'b010: ALUResult = SrcA & SrcB;
        3'b011: ALUResult = SrcA | SrcB;
        3'b101: ALUResult = {31'b0, $signed(SrcA) < $signed(SrcB)};
        default: ALUResult = 32'b0;
    endcase
end

endmodule: ALU