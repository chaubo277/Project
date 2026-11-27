module extend(
    input logic [23:0] imm24,
    input logic [1:0]  mode, // 00 imm8, 01 imm12, 10 branch offset
    output logic [31:0] extended
);
    always_comb begin
        case (mode)
            2'b00: extended = {24'b0, imm24[7:0]};
            2'b01: extended = {20'b0, imm24[11:0]};
            2'b10: extended = {{6{imm24[23]}},imm24,2'b00};
            default: extended = 32'b0;
        endcase
    end
endmodule
