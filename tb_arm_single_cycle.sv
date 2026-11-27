module tb_arm_single_cycle;
    logic clk=0, reset=1;
    logic [31:0] pc, instruction, alu_result, write_data, read_data;
    logic mem_write;
    logic [3:0] flags;
    arm_single_cycle dut(
	     .clk(clk),
		  .reset(reset),
		  .pc(pc),
		  .instruction(instruction),
		  .alu_result(alu_result),
        .mem_write(mem_write),
		  .write_data(write_data),
		  .read_data(read_data),
		  .flags(flags)
	 );
    always #5 clk=~clk;
    initial begin
        // Test program: MOV R0,#4; ADD R1,R0,#8; SUB R2,R1,R0;
        // MOV R3,R2,LSL #1; STR R3,[R0,#80]; LDR R4,[R0,#80]; CMP R4,R3; BEQ loop
        dut.imem_unit.rom[0]=32'hE3A00004;
        dut.imem_unit.rom[1]=32'hE2801008;
        dut.imem_unit.rom[2]=32'hE0412000;
        dut.imem_unit.rom[3]=32'hE1A03082;
        dut.imem_unit.rom[4]=32'hE5803050;
        dut.imem_unit.rom[5]=32'hE5904050;
        dut.imem_unit.rom[6]=32'hE1540003;
        dut.imem_unit.rom[7]=32'h0AFFFFFE;
        $display("time   PC   instruction  ALU  memwrite  flags");
        repeat(2) @(posedge clk);
        reset=0;
        repeat(10) begin
            @(negedge clk);
            $display("%0t  %h  %h  %0d  %b  %b",$time,pc,instruction,alu_result,mem_write,flags);
        end
        $display("R0=%0d R1=%0d R2=%0d R3=%0d R4=%0d",dut.rf.regs[0],dut.rf.regs[1],dut.rf.regs[2],dut.rf.regs[3],dut.rf.regs[4]);
        $finish;
    end
endmodule
