module alu(
    input  logic [31:0] a, b,
    input  logic [3:0]  alu_ctrl,
    input  logic        flag_write,
    output logic [31:0] result,
    output logic [3:0]  flags // {N,Z,C,V}
);
    logic [32:0] tmp;
    logic signed [32:0] stmp;
    logic n, z, c, v;
    always_comb begin
        tmp = 33'b0; stmp = 33'b0; result = 32'b0;
        n = 0; z = 0; c = 0; v = 0;
        case (alu_ctrl)
            4'h0: result = a & b; // AND
            4'h1: result = a | b; // ORR
            4'h2: begin // ADD
                tmp = {1'b0,a} + {1'b0,b}; result = tmp[31:0]; c=tmp[32];
                stmp = {a[31],a} + {b[31],b}; v = stmp[32] ^ stmp[31];
            end
            4'h3: begin // SUB / CMP
                tmp = {1'b0,a} - {1'b0,b}; result = tmp[31:0]; c = ~tmp[32];
                stmp = {a[31],a} - {b[31],b}; v = stmp[32] ^ stmp[31];
            end
            4'h4: result = b; // MOV
            4'h5: result = a ^ b // XOR
            default: result = 32'b0;
        endcase
        n = result[31]; z = (result == 0);
        flags = {n,z,c,v};
    end
endmodule
