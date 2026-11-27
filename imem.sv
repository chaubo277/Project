module imem(
    input logic [31:0] address,
    output logic [31:0] instruction
);
    logic [31:0] rom [0:63];
    integer i;
    initial begin
        for (i=0;i<64;i=i+1) rom[i]=32'hE1A00000; // MOV R0,R0 (NOP-like)
        // Program is loaded by the testbench or user.
    end
    always_comb instruction = rom[address[7:2]];
endmodule
