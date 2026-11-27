module dmem(
    input logic clk, reset,
    input logic mem_write,
    input logic [31:0] address, write_data,
    output logic [31:0] read_data
);
    logic [31:0] mem [0:63];
    integer i;
    always_ff @(posedge clk) begin
        if (reset) begin
            for (i=0;i<64;i=i+1) mem[i] <= 32'b0;
        end else if (mem_write) begin
            mem[address[7:2]] <= write_data;
        end
    end
    always_comb read_data = mem[address[7:2]];
endmodule
