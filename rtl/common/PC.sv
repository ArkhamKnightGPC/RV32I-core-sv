module PC(
    input logic clk, rst_n, clk_en,
    input logic [31:0] PCNext,
    output logic [31:0] PC
);

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        PC <= 0;
    end else begin
        if (clk_en) begin
            PC <= PCNext;
        end
    end
end

endmodule: PC