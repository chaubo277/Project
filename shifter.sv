module shifter(
    input logic [31:0] data_in,
    input logic [4:0] amount,
    input logic [1:0] shift_type, // 00 LSL, 01 LSR, 10 ASR
    output logic [31:0] data_out
);
    always_comb begin
        case (shift_type)
            2'b00: data_out = data_in << amount;
            2'b01: data_out = data_in >> amount;
            2'b10: data_out = $signed(data_in) >>> amount;
            default: data_out = data_in;
        endcase
    end
endmodule
