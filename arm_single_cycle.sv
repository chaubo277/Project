module arm_single_cycle(
    input logic clk, reset,
    output logic [31:0] pc, instruction, alu_result,
    output logic mem_write,
    output logic [31:0] write_data, read_data,
    output logic [3:0] flags
);
    logic [31:0] pc_next, pc_plus4, rd1, rd2, operand2, shifted, extended, wb_data;
    logic reg_write, mem_to_reg, alu_src, use_shift, use_imm_dp, branch, branch_taken, cmp;
    logic [3:0] alu_ctrl;
    logic [1:0] extend_mode;
    logic [3:0] flags_next;
    logic [31:0] branch_target;

    pc_reg pcreg(
	     .clk(clk),
		  .reset(reset),
		  .pc_next(pc_next),
		  .pc(pc)
	 );
    imem imem_unit(
	     .address(pc),
		  .instruction(instruction)
	 );
    controller ctrl(
	     .instr(instruction),
		  .flags(flags),
		  .reg_write(reg_write),
		  .mem_write(mem_write),
        .mem_to_reg(mem_to_reg),
		  .alu_src(alu_src),
		  .alu_ctrl(alu_ctrl),
		  .use_shift(use_shift),
        .use_imm_dp(use_imm_dp),
		  .branch(branch),
		  .branch_taken(branch_taken),
		  .cmp(cmp),
		  .extend_mode(extend_mode)
	 );
    regfile rf(
	     .clk(clk),
		  .reset(reset),
		  .ra1(instruction[19:16]),
		  .ra2((instruction[27:26] == 2'b01) 
          ? instruction[15:12] 
          : instruction[3:0]),
        .wa(instruction[15:12]),
		  .wd(wb_data),
		  .we(reg_write),
		  .rd1(rd1),
		  .rd2(rd2)
	 );
    shifter sh_unit(
	     .data_in(rd2),
		  .amount(instruction[11:7]),
		  .shift_type(instruction[6:5]),
		  .data_out(shifted)
	 );
    extend ext(
	     .imm24(instruction[23:0]),
		  .mode(extend_mode),
		  .extended(extended)
	 );
    always_comb begin
        if (use_imm_dp) operand2={24'b0,instruction[7:0]};
        else if (use_shift) operand2=shifted;
        else if (alu_src) operand2=extended;
        else operand2=rd2;
    end
    alu alu_unit(
	     .a(rd1),
		  .b(operand2),
		  .alu_ctrl(alu_ctrl),
		  .flag_write(cmp),
		  .result(alu_result),
		  .flags(flags_next)
	 );
    dmem dmem_unit(
	     .clk(clk),
		  .reset(reset),
		  .mem_write(mem_write),
		  .address(alu_result),
		  .write_data(rd2),
		  .read_data(read_data)
	 );
    always_comb begin
        wb_data = mem_to_reg ? read_data : alu_result;
        pc_plus4 = pc + 32'd4;
        branch_target = pc + 32'd8 + extended;
        pc_next = branch_taken ? branch_target : pc_plus4;
        write_data = rd2;
    end
    // This simplified processor stores CMP flags in a dedicated flag register.
    logic [3:0] flags_reg;
    always_ff @(posedge clk) begin
        if (reset) flags_reg <= 4'b0;
        else if (cmp) flags_reg <= flags_next;
    end
    always_comb flags = flags_reg;
endmodule
