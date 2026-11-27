module regfile(
    input logic clk, reset,
    input logic [3:0] ra1, ra2, wa,
    input logic [31:0] wd,
    input logic we,
    output logic [31:0] rd1, rd2
);
    logic [31:0] regs [0:15];
    integer i;
    always_ff @(posedge clk) begin
        if (reset) begin
            for (i=0;i<16;i=i+1) regs[i] <= 32'b0;
        end else if (we && wa != 4'd15) begin
            regs[wa] <= wd;
        end
    end
    always_comb begin
        rd1 = (ra1 == 4'd15) ? 32'b0 : regs[ra1];
        rd2 = (ra2 == 4'd15) ? 32'b0 : regs[ra2];
    end
endmodule
