module controller(
    input logic [31:0] instr,
    input logic [3:0] flags,
    output logic reg_write, mem_write, mem_to_reg, alu_src,
    output logic [3:0] alu_ctrl,
    output logic use_shift, use_imm_dp,
    output logic branch, branch_taken, cmp,
    output logic [1:0] extend_mode
);
    logic [3:0] cond, opcode;
    logic [1:0] instr_class;
    logic is_dp, is_mem, is_branch;
    always_comb begin
        cond=instr[31:28]; opcode=instr[24:21]; instr_class=instr[27:26];
        is_dp = (instr[27:26] == 2'b00);
        is_mem = (instr[27:26] == 2'b01);
        is_branch = (instr[27:25] == 3'b101);
        reg_write=0; mem_write=0; mem_to_reg=0; alu_src=0;
        alu_ctrl=4'h2; use_shift=0; use_imm_dp=0; branch=0; branch_taken=0; cmp=0;
        extend_mode=2'b00;
        if (is_dp) begin
            use_imm_dp = instr[25];
            use_shift = !instr[25] && (instr[11:7] != 0 || instr[6:5] != 0);
            case (opcode)
                4'h0: begin alu_ctrl=4'h0; reg_write=1; end // AND
                4'h1: begin alu_ctrl=4'h0; reg_write=1; end // AND variant
                4'h2: begin alu_ctrl=4'h3; reg_write=1; end // SUB
                4'h4: begin alu_ctrl=4'h2; reg_write=1; end // ADD
                4'hC: begin alu_ctrl=4'h1; reg_write=1; end // ORR
                4'hD: begin alu_ctrl=4'h4; reg_write=1; end // MOV
                4'hA: begin alu_ctrl=4'h3; reg_write=0; cmp=1; end // CMP
                default: begin alu_ctrl=4'h2; reg_write=0; end
            endcase
        end else if (is_mem) begin
            alu_ctrl=4'h2; alu_src=1; extend_mode=2'b01;
            if (instr[20]) begin reg_write=1; mem_to_reg=1; end
            else mem_write=1;
        end else if (is_branch) begin
            branch=1; extend_mode=2'b10;
        end
        // ARM condition support: EQ and unconditional. Other condition codes are not implemented.
        if (branch) begin
            if (cond==4'hE) branch_taken=1;
            else if (cond==4'h0 && flags[2]) branch_taken=1; // Z flag
        end
        if (cond!=4'hE && cond!=4'h0) begin
            reg_write=0; mem_write=0; branch_taken=0;
        end
    end
endmodule
