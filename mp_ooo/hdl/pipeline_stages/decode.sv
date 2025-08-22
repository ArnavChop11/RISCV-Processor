module id_stage
import rv32i_types::*;
(
    input logic             clk,
    input logic             rst,

    input 	rat_id_t        rat_id,
    output 	id_rat_t        id_rat,

    input 	rob_id_t        rob_id,
    output  id_rob_t        id_rob,

    input 	alu_res_id_t    alu_res_id,
    input 	mul_res_id_t    mul_res_id,
    input 	div_res_id_t    div_res_id,
    input   mem_res_id_t    mem_res_id,
    input   br_res_id_t     br_res_id,

    output 	id_alu_res_t    id_alu_res,
    output 	id_mul_res_t    id_mul_res,
    output 	id_div_res_t    id_div_res,
    output  id_mem_res_t    id_mem_res,
    output  id_br_res_t     id_br_res,
    output 	id_res_t        id_res,

    input   if_id_t         if_id,
    output 	id_if_t         id_if,

    input   logic           cm_branch_mispredict
);

    // Some Internals related to logical register reads/writes
    logic [4:0] rs1_s;
    logic [4:0] rs2_s;
    logic [4:0] rd_s;
    logic [31:0] imm;

    logic reads_from_rs1;
    logic reads_from_rs2;
   
    rv32i_opcode opcode;
    arith_f3_t   funct3_arith;
    load_f3_t    funct3_load;
    store_f3_t   funct3_store;
    branch_f3_t  funct3_branch;
    ctrl_word_t  ctrl_word;

    logic [6:0] funct7;

    logic       is_alu_inst;
    logic       is_mul_inst;
    logic       is_div_inst;
    logic       is_mem_inst;
    logic       is_br_inst; 

    logic   res_station_ready;
    assign  res_station_ready = ((is_alu_inst && alu_res_id.alu_ready) ||
                                (is_mul_inst && mul_res_id.mul_ready) ||
                                (is_div_inst && div_res_id.div_ready) ||
                                (is_mem_inst && mem_res_id.mem_ready) ||
                                (is_br_inst && br_res_id.br_ready));

    logic           read_inst;
    logic   [31:0]  inst;
    logic   [31:0]  pc;
    logic           inst_ready;
    logic           decode_ready;   

    assign id_rat.rs1        = rs1_s;
    assign id_rat.rs2        = rs2_s;
    assign id_rat.rd         = rd_s;
    assign id_rat.use_rd     = ctrl_word.ex_action.reg_file_wb;
    assign id_rat.valid_inst = (res_station_ready && (!rob_id.rob_full) && inst_ready);

    assign read_inst = (inst_ready && (!rat_id.all_dispatched) && res_station_ready && (!rob_id.rob_full));
    assign decode_ready = (inst_ready && (!rat_id.all_dispatched) && (!rob_id.rob_full) && !cm_branch_mispredict);
    assign id_if.read_inst = read_inst;

    assign inst         = if_id.inst;
    assign pc           = if_id.pc;
    assign inst_ready   = ~if_id.fifo_empty;
   
    // Pass to the issue stage
    always_ff @(posedge clk) begin
        if (rst || cm_branch_mispredict) begin
            id_res      <= '0;
            id_alu_res  <= '0;
            id_mul_res  <= '0;
            id_div_res  <= '0;
            id_mem_res  <= '0;
            id_br_res   <= '0;
            id_rob      <= '0;
        end else if (read_inst) begin
            if (is_alu_inst || is_mul_inst || is_div_inst || is_mem_inst || is_br_inst) begin
                id_res.rs1_paddr                 <= rat_id.rs1_paddr;
                id_res.rs1_ready                 <= rat_id.rs1_ready;
                id_res.rs2_paddr                 <= rat_id.rs2_paddr;
                id_res.rs2_ready                 <= rat_id.rs2_ready;
                id_res.rd_paddr                  <= rat_id.rd_paddr;
                id_res.rob_idx                   <= rob_id.rob_idx;
                // Set monitor signals
                id_rob.inst         <= inst;
                id_rob.pc           <= pc;
                id_rob.rs1_addr     <= reads_from_rs1 ? rs1_s : '0;
                id_rob.rs2_addr     <= reads_from_rs2 ? rs2_s : '0;
                id_rob.rs1_paddr    <= reads_from_rs1 ? rat_id.rs1_paddr : '0;
                id_rob.rs2_paddr    <= reads_from_rs2 ? rat_id.rs2_paddr : '0;
                id_rob.rob_idx      <= rob_id.rob_idx;
                id_rob.valid        <= read_inst;
                id_rob.is_mem_inst  <= is_mem_inst;
                id_rob.is_br_inst   <= is_br_inst;
            end
            if (is_alu_inst) begin
                id_alu_res.pc                        <= if_id.pc;
                id_alu_res.alu_ctrl_word.alu_m1_sel  <= ctrl_word.alu_m1_sel;
                id_alu_res.alu_ctrl_word.alu_m2_sel  <= ctrl_word.alu_m2_sel;
                id_alu_res.alu_ctrl_word.wb_sel      <= ctrl_word.wb_sel;
                id_alu_res.alu_ctrl_word.alu_op      <= ctrl_word.alu_op;
                id_alu_res.alu_ctrl_word.cmp_op      <= branch_f3_t'(ctrl_word.branch_op);
                id_alu_res.alu_ctrl_word.cmp_m2_sel  <= ctrl_word.cmp_m2_sel;
                id_alu_res.alu_ctrl_word.ex_action   <= ctrl_word.ex_action;
                id_alu_res.alu_ctrl_word.is_alu_inst <= is_alu_inst;
                id_alu_res.imm                       <= imm;
                id_alu_res.rs2_used                  <= reads_from_rs2;
                id_alu_res.rs1_used                  <= reads_from_rs1;
            end 
            if (is_mul_inst) begin
                id_mul_res.mul_ctrl_word.mul_op      <= ctrl_word.mul_op;
                id_mul_res.mul_ctrl_word.is_mul_inst <= is_mul_inst;
            end 
            if (is_div_inst) begin
                id_div_res.div_ctrl_word.div_op      <= ctrl_word.div_op;
                id_div_res.div_ctrl_word.is_div_inst <= is_div_inst;
            end
            if (is_mem_inst) begin
                id_mem_res.mem_ctrl_word.mem_op         <= ctrl_word.mem_op;
                id_mem_res.mem_ctrl_word.is_mem_inst    <= is_mem_inst;
                id_mem_res.rs2_used                     <= reads_from_rs2;
                id_mem_res.rd_used                      <= ctrl_word.ex_action.reg_file_wb;
                id_mem_res.imm                          <= imm;
            end
            if (is_br_inst) begin
                id_br_res.br_ctrl_word.br_op        <= ctrl_word.branch_op;
                id_br_res.br_ctrl_word.is_br_inst   <= is_br_inst;
                id_br_res.rs1_used                  <= reads_from_rs1;
                id_br_res.rs2_used                  <= reads_from_rs2;
                id_br_res.rd_used                   <= ctrl_word.ex_action.reg_file_wb;
                id_br_res.predict_taken             <= if_id.predict_taken;
                id_br_res.predicted_target          <= if_id.predicted_target;
                id_br_res.pc                        <= pc;
                id_br_res.imm                       <= imm;
            end
        end
        id_alu_res.alu_ctrl_word.valid_inst <= is_alu_inst & alu_res_id.alu_ready & decode_ready;
        id_mul_res.mul_ctrl_word.valid_inst <= is_mul_inst & mul_res_id.mul_ready & decode_ready;
        id_div_res.div_ctrl_word.valid_inst <= is_div_inst & div_res_id.div_ready & decode_ready;
        id_mem_res.mem_ctrl_word.valid_inst <= is_mem_inst & mem_res_id.mem_ready & decode_ready;
        id_br_res.br_ctrl_word.valid_inst   <= is_br_inst  & br_res_id.br_ready   & decode_ready;
    end

    // Intermediate signals
    assign funct7 = inst[31:25];
    assign opcode = rv32i_opcode'(inst[6:0]);

    assign funct3_arith  = (opcode == op_b_reg) ? arith_f3_t'({inst[25], inst[14:12]}) : arith_f3_t'({1'b0, inst[14:12]});
    assign funct3_load   = load_f3_t'(inst[14:12]);
    assign funct3_store  = store_f3_t'(inst[14:12]);
    assign funct3_branch = branch_f3_t'(inst[14:12]);
   
    assign rs1_s  = inst[19:15];
    assign rs2_s  = inst[24:20];
    assign rd_s   = ctrl_word.ex_action.reg_file_wb ? inst[11:7] : '0;

    // Decode the instructions
    always_comb begin
        unique case (opcode)
            op_b_lui : begin
                ctrl_word.alu_m1_sel = zero_out;
				ctrl_word.alu_m2_sel = imm_out;
				ctrl_word.wb_sel = alu_out;
				ctrl_word.alu_op = alu_op_add;
                ctrl_word.mul_op = mul_op_mul;
                ctrl_word.div_op = div_op_div;
				ctrl_word.branch_op = br_op_beq;
				ctrl_word.mem_op = mem_ops'({1'b0, load_f3_lw});
				ctrl_word.pc_sel = pc_out_pc;
				ctrl_word.cmp_m2_sel = imm_out_cmp;
				ctrl_word.ex_action = {1'b0, 1'b0, 1'b1, 1'b0, 1'b0};
				imm = {inst[31:12], 12'h000};
				reads_from_rs1 = 1'b0;
				reads_from_rs2 = 1'b0;
                is_alu_inst = 1'b1;
                is_mul_inst = 1'b0;
                is_div_inst = 1'b0;
                is_mem_inst = 1'b0;
                is_br_inst = 1'b0;
            end

            op_b_auipc : begin
                ctrl_word.alu_m1_sel = pc_out;
				ctrl_word.alu_m2_sel = imm_out;
				ctrl_word.wb_sel = alu_out;
				ctrl_word.alu_op = alu_op_add;
                ctrl_word.mul_op = mul_op_mul;
                ctrl_word.div_op = div_op_div;
				ctrl_word.branch_op = br_op_beq;
				ctrl_word.mem_op = mem_ops'({1'b0, load_f3_lw});
				ctrl_word.pc_sel = pc_out_pc;
				ctrl_word.cmp_m2_sel = imm_out_cmp;
				ctrl_word.ex_action = {1'b0, 1'b0, 1'b1, 1'b0, 1'b0};
				imm = {inst[31:12], 12'h000};
				reads_from_rs1 = 1'b0;
				reads_from_rs2 = 1'b0; 
                is_alu_inst = 1'b1;
                is_mul_inst = 1'b0;
                is_div_inst = 1'b0;
                is_mem_inst = 1'b0;
                is_br_inst = 1'b0;
            end

            op_b_imm : begin // Register-Immediate Instructions
                ctrl_word.alu_m1_sel = rs1_out;
				ctrl_word.alu_m2_sel = imm_out;
                ctrl_word.mul_op = mul_op_mul;
                ctrl_word.div_op = div_op_div;
                ctrl_word.mem_op = mem_ops'({1'b0, load_f3_lw});
                ctrl_word.pc_sel = pc_out_pc;
				ctrl_word.cmp_m2_sel = imm_out_cmp;
                imm = {{20{if_id.inst[31]}}, if_id.inst[31:20]};
                reads_from_rs1 = 1'b1;
                reads_from_rs2 = 1'b0; 
                is_alu_inst = 1'b1;
                is_mul_inst = 1'b0;
                is_div_inst = 1'b0;
                is_mem_inst = 1'b0;
                is_br_inst = 1'b0;
                unique case (funct3_arith)
                    arith_f3_add : begin
						ctrl_word.wb_sel = alu_out;
						ctrl_word.alu_op = alu_op_add;
                        ctrl_word.branch_op = br_op_beq;
                        ctrl_word.ex_action = {1'b0, 1'b0, 1'b1, 1'b0, 1'b0};
                    end
                    arith_f3_slt : begin
                        ctrl_word.wb_sel = cmp_out;
						ctrl_word.alu_op = alu_op_sub;
                        ctrl_word.branch_op = br_op_blt;
                        ctrl_word.ex_action = {1'b0, 1'b0, 1'b1, 1'b0, 1'b1};
                    end
                    arith_f3_sltu : begin
                        ctrl_word.wb_sel = cmp_out;
						ctrl_word.alu_op = alu_op_sub;
                        ctrl_word.branch_op = br_op_bltu;
                        ctrl_word.ex_action = {1'b0, 1'b0, 1'b1, 1'b0, 1'b1};
                    end
                    arith_f3_xor : begin
                        ctrl_word.wb_sel = alu_out;
						ctrl_word.alu_op = alu_op_xor;
                        ctrl_word.branch_op = br_op_beq;
                        ctrl_word.ex_action = {1'b0, 1'b0, 1'b1, 1'b0, 1'b0};
                    end
                    arith_f3_or : begin
                        ctrl_word.wb_sel = alu_out;
						ctrl_word.alu_op = alu_op_or;
                        ctrl_word.branch_op = br_op_beq;
                        ctrl_word.ex_action = {1'b0, 1'b0, 1'b1, 1'b0, 1'b0};
                    end
                    arith_f3_and : begin
                        ctrl_word.wb_sel = alu_out;
						ctrl_word.alu_op = alu_op_and;
                        ctrl_word.branch_op = br_op_beq;
                        ctrl_word.ex_action = {1'b0, 1'b0, 1'b1, 1'b0, 1'b0};
                    end
                    arith_f3_sll : begin
                        ctrl_word.wb_sel = alu_out;
						ctrl_word.alu_op = alu_op_sll;
                        ctrl_word.branch_op = br_op_beq;
                        ctrl_word.ex_action = {1'b0, 1'b0, 1'b1, 1'b0, 1'b0};
                    end
                    arith_f3_sr : begin
                        ctrl_word.wb_sel = alu_out;
						ctrl_word.alu_op = (funct7[5] ? alu_op_sra : alu_op_srl);
                        ctrl_word.branch_op = br_op_beq;
                        ctrl_word.ex_action = {1'b0, 1'b0, 1'b1, 1'b0, 1'b0};
                    end
                    default : begin
                        ctrl_word.wb_sel = alu_out;
						ctrl_word.alu_op = alu_op_add;
                        ctrl_word.branch_op = br_op_beq;
                        ctrl_word.ex_action = {1'b0, 1'b0, 1'b1, 1'b0, 1'b0};
                    end
                endcase // unique case (funct3_arith)
            end // op_b_imm

            op_b_reg : begin // Register-Register Instructions
                ctrl_word.alu_m1_sel = rs1_out;
				ctrl_word.alu_m2_sel = rs2_out;
                ctrl_word.mem_op = mem_ops'({1'b0, load_f3_lw});
                ctrl_word.pc_sel = pc_out_pc;
                ctrl_word.cmp_m2_sel = rs2_out_cmp;
                imm = 32'b0;
                reads_from_rs1 = 1'b1;
                reads_from_rs2 = 1'b1;
                is_mem_inst = 1'b0;
                is_br_inst = 1'b0;
                unique case (funct3_arith)
                    arith_f3_add : begin
                        ctrl_word.wb_sel = alu_out;
						ctrl_word.alu_op = (funct7[5] ? alu_op_sub : alu_op_add);
                        ctrl_word.mul_op = mul_op_mul;
                        ctrl_word.div_op = div_op_div;
                        ctrl_word.branch_op = br_op_beq;
                        ctrl_word.ex_action = {1'b0, 1'b0, 1'b1, 1'b0, 1'b0};
                        is_alu_inst = 1'b1;
                        is_mul_inst = 1'b0;
                        is_div_inst = 1'b0;
                    end
                    arith_f3_sll : begin
                        ctrl_word.wb_sel = alu_out;
						ctrl_word.alu_op = alu_op_sll;
                        ctrl_word.mul_op = mul_op_mul;
                        ctrl_word.div_op = div_op_div;
                        ctrl_word.branch_op = br_op_beq;
                        ctrl_word.ex_action = {1'b0, 1'b0, 1'b1, 1'b0, 1'b0};
                        is_alu_inst = 1'b1;
                        is_mul_inst = 1'b0;
                        is_div_inst = 1'b0;
                    end
                    arith_f3_slt : begin
                        ctrl_word.wb_sel = cmp_out;
						ctrl_word.alu_op = alu_op_add;
                        ctrl_word.mul_op = mul_op_mul;
                        ctrl_word.div_op = div_op_div;
                        ctrl_word.branch_op = br_op_blt;
                        ctrl_word.ex_action = {1'b0, 1'b0, 1'b1, 1'b0, 1'b1};
                        is_alu_inst = 1'b1;
                        is_mul_inst = 1'b0;
                        is_div_inst = 1'b0;
                    end
                    arith_f3_sltu : begin
                        ctrl_word.wb_sel = cmp_out;
						ctrl_word.alu_op = alu_op_add;
                        ctrl_word.mul_op = mul_op_mul;
                        ctrl_word.div_op = div_op_div;
                        ctrl_word.branch_op = br_op_bltu;
                        ctrl_word.ex_action = {1'b0, 1'b0, 1'b1, 1'b0, 1'b1};
                        is_alu_inst = 1'b1;
                        is_mul_inst = 1'b0;
                        is_div_inst = 1'b0;
                    end
                    arith_f3_xor : begin
                        ctrl_word.wb_sel = alu_out;
						ctrl_word.alu_op = alu_op_xor;
                        ctrl_word.mul_op = mul_op_mul;
                        ctrl_word.div_op = div_op_div;
                        ctrl_word.branch_op = br_op_beq;
                        ctrl_word.ex_action = {1'b0, 1'b0, 1'b1, 1'b0, 1'b0};
                        is_alu_inst = 1'b1;
                        is_mul_inst = 1'b0;
                        is_div_inst = 1'b0;
                    end
                    arith_f3_sr : begin
                        ctrl_word.wb_sel = alu_out;
						ctrl_word.alu_op = (funct7[5] ? alu_op_sra : alu_op_srl);;
                        ctrl_word.mul_op = mul_op_mul;
                        ctrl_word.div_op = div_op_div;
                        ctrl_word.branch_op = br_op_beq;
                        ctrl_word.ex_action = {1'b0, 1'b0, 1'b1, 1'b0, 1'b0};
                        is_alu_inst = 1'b1;
                        is_mul_inst = 1'b0;
                        is_div_inst = 1'b0;
                    end
                    arith_f3_or : begin
                        ctrl_word.wb_sel = alu_out;
						ctrl_word.alu_op = alu_op_or;
                        ctrl_word.mul_op = mul_op_mul;
                        ctrl_word.div_op = div_op_div;
                        ctrl_word.branch_op = br_op_beq;
                        ctrl_word.ex_action = {1'b0, 1'b0, 1'b1, 1'b0, 1'b0};
                        is_alu_inst = 1'b1;
                        is_mul_inst = 1'b0;
                        is_div_inst = 1'b0;
                    end
                    arith_f3_and : begin
                        ctrl_word.wb_sel = alu_out;
						ctrl_word.alu_op = alu_op_and;
                        ctrl_word.mul_op = mul_op_mul;
                        ctrl_word.div_op = div_op_div;
                        ctrl_word.branch_op = br_op_beq;
                        ctrl_word.ex_action = {1'b0, 1'b0, 1'b1, 1'b0, 1'b0};
                        is_alu_inst = 1'b1;
                        is_mul_inst = 1'b0;
                        is_div_inst = 1'b0;
                    end
                    arith_f3_mul : begin
                        ctrl_word.wb_sel = alu_out;
						ctrl_word.alu_op = alu_op_and;
						ctrl_word.mul_op = mul_op_mul;
                        ctrl_word.div_op = div_op_div;
                        ctrl_word.branch_op = br_op_beq;
                        ctrl_word.ex_action = {1'b0, 1'b0, 1'b1, 1'b0, 1'b0};
                        is_alu_inst = 1'b0;
                        is_mul_inst = 1'b1;
                        is_div_inst = 1'b0;
                    end
                    arith_f3_mulh : begin
                        ctrl_word.wb_sel = alu_out;
						ctrl_word.alu_op = alu_op_and;
						ctrl_word.mul_op = mul_op_mulh;
                        ctrl_word.div_op = div_op_div;
                        ctrl_word.branch_op = br_op_beq;
                        ctrl_word.ex_action = {1'b0, 1'b0, 1'b1, 1'b0, 1'b0};
                        is_alu_inst = 1'b0;
                        is_mul_inst = 1'b1;
                        is_div_inst = 1'b0;
                    end
                    arith_f3_mulhsu : begin
                        ctrl_word.wb_sel = alu_out;
						ctrl_word.alu_op = alu_op_and;
						ctrl_word.mul_op = mul_op_mulhsu;
                        ctrl_word.div_op = div_op_div;
                        ctrl_word.branch_op = br_op_beq;
                        ctrl_word.ex_action = {1'b0, 1'b0, 1'b1, 1'b0, 1'b0};
                        is_alu_inst = 1'b0;
                        is_mul_inst = 1'b1;
                        is_div_inst = 1'b0;
                    end
                    arith_f3_mulhu : begin
                        ctrl_word.wb_sel = alu_out;
						ctrl_word.alu_op = alu_op_and;
						ctrl_word.mul_op = mul_op_mulhu;
                        ctrl_word.div_op = div_op_div;
                        ctrl_word.branch_op = br_op_beq;
                        ctrl_word.ex_action = {1'b0, 1'b0, 1'b1, 1'b0, 1'b0};
                        is_alu_inst = 1'b0;
                        is_mul_inst = 1'b1;
                        is_div_inst = 1'b0;
                    end
                    arith_f3_div : begin
                        ctrl_word.wb_sel = alu_out;
						ctrl_word.alu_op = alu_op_and;
						ctrl_word.mul_op = mul_op_mul;
                        ctrl_word.div_op = div_op_div;
                        ctrl_word.branch_op = br_op_beq;
                        ctrl_word.ex_action = {1'b0, 1'b0, 1'b1, 1'b0, 1'b0};
                        is_alu_inst = 1'b0;
                        is_mul_inst = 1'b0;
                        is_div_inst = 1'b1;
                    end
                    arith_f3_divu : begin
                        ctrl_word.wb_sel = alu_out;
						ctrl_word.alu_op = alu_op_and;
						ctrl_word.mul_op = mul_op_mul;
                        ctrl_word.div_op = div_op_divu;
                        ctrl_word.branch_op = br_op_beq;
                        ctrl_word.ex_action = {1'b0, 1'b0, 1'b1, 1'b0, 1'b0};
                        is_alu_inst = 1'b0;
                        is_mul_inst = 1'b0;
                        is_div_inst = 1'b1;
                    end
                    arith_f3_rem : begin
                        ctrl_word.wb_sel = alu_out;
						ctrl_word.alu_op = alu_op_and;
						ctrl_word.mul_op = mul_op_mul;
                        ctrl_word.div_op = div_op_rem;
                        ctrl_word.branch_op = br_op_beq;
                        ctrl_word.ex_action = {1'b0, 1'b0, 1'b1, 1'b0, 1'b0};
                        is_alu_inst = 1'b0;
                        is_mul_inst = 1'b0;
                        is_div_inst = 1'b1;
                    end
                    arith_f3_remu : begin
                        ctrl_word.wb_sel = alu_out;
						ctrl_word.alu_op = alu_op_and;
						ctrl_word.mul_op = mul_op_mul;
                        ctrl_word.div_op = div_op_remu;
                        ctrl_word.branch_op = br_op_beq;
                        ctrl_word.ex_action = {1'b0, 1'b0, 1'b1, 1'b0, 1'b0};
                        is_alu_inst = 1'b0;
                        is_mul_inst = 1'b0;
                        is_div_inst = 1'b1;
                    end
                    default : begin
                        ctrl_word.wb_sel = alu_out;
						ctrl_word.alu_op = (funct7[5] ? alu_op_sub : alu_op_add);
                        ctrl_word.mul_op = mul_op_mul;
                        ctrl_word.div_op = div_op_div;
                        ctrl_word.branch_op = br_op_beq;
                        ctrl_word.ex_action = {1'b0, 1'b0, 1'b1, 1'b0, 1'b0};
                        is_alu_inst = 1'b1;
                        is_mul_inst = 1'b0;
                        is_div_inst = 1'b0;  
                    end
                endcase // unique case (funct3_arith)
            end // case : op_b_reg

            op_b_load : begin
                ctrl_word.alu_m1_sel = rs1_out;
				ctrl_word.alu_m2_sel = imm_out;
				ctrl_word.wb_sel = dmem_out;
				ctrl_word.alu_op = alu_op_add;
                ctrl_word.mul_op = mul_op_mul;
                ctrl_word.div_op = div_op_div;
				ctrl_word.mem_op = mem_ops'({1'b0, funct3_load});
                ctrl_word.branch_op = br_op_beq;
				ctrl_word.pc_sel = pc_out_pc;
				ctrl_word.cmp_m2_sel = imm_out_cmp;
				ctrl_word.ex_action = {1'b0, 1'b1, 1'b1, 1'b0, 1'b0};
				imm = {{20{if_id.inst[31]}}, if_id.inst[31:20]};
				reads_from_rs1 = 1'b1;
				reads_from_rs2 = 1'b0;
                is_alu_inst = 1'b0;
                is_mul_inst = 1'b0;
                is_div_inst = 1'b0;
                is_mem_inst = 1'b1;
                is_br_inst = 1'b0; 
            end

            op_b_store  : begin // Memory Stores
				ctrl_word.alu_m1_sel = rs1_out;
				ctrl_word.alu_m2_sel = imm_out;
				ctrl_word.wb_sel = alu_out;
				ctrl_word.alu_op = alu_op_add;
                ctrl_word.mul_op = mul_op_mul;
                ctrl_word.div_op = div_op_div;
				ctrl_word.mem_op = mem_ops'({1'b1, funct3_store});
                ctrl_word.branch_op = br_op_beq;
				ctrl_word.pc_sel = pc_out_pc;
				ctrl_word.cmp_m2_sel = imm_out_cmp;
				ctrl_word.ex_action = {1'b1, 1'b0, 1'b0, 1'b0, 1'b0};
				imm = {{20{if_id.inst[31]}}, if_id.inst[31:25],  if_id.inst[11:7]};
				reads_from_rs1 = 1'b1;
				reads_from_rs2 = 1'b1; 
                is_alu_inst = 1'b0;
                is_mul_inst = 1'b0;
                is_div_inst = 1'b0;
                is_mem_inst = 1'b1;
                is_br_inst = 1'b0;
			end

            op_b_jal : begin  // jal
				ctrl_word.alu_m1_sel = pc_out;
				ctrl_word.alu_m2_sel = imm_out;
				ctrl_word.wb_sel = pc_plus4;
				ctrl_word.alu_op = alu_op_add;
                ctrl_word.mul_op = mul_op_mul;
                ctrl_word.div_op = div_op_div;
				ctrl_word.mem_op = mem_ops'({1'b0, load_f3_lw});
                ctrl_word.branch_op = br_op_jal;
				ctrl_word.pc_sel = alu_out_pc;
				ctrl_word.cmp_m2_sel = imm_out_cmp;
				ctrl_word.ex_action = {1'b0, 1'b0, 1'b1, 1'b1, 1'b0};
				imm = {{11{if_id.inst[31]}}, if_id.inst[31], if_id.inst[19:12], if_id.inst[20], if_id.inst[30:21], 1'b0};
				reads_from_rs1 = 1'b0;
				reads_from_rs2 = 1'b0;
                is_alu_inst = 1'b0;
                is_mul_inst = 1'b0;
                is_div_inst = 1'b0;
                is_mem_inst = 1'b0;
                is_br_inst = 1'b1; 
            end

            op_b_jalr : begin  // jalr
				ctrl_word.alu_m1_sel = rs1_out;
				ctrl_word.alu_m2_sel = imm_out;
				ctrl_word.wb_sel = pc_plus4;
				ctrl_word.alu_op = alu_op_add;
                ctrl_word.mul_op = mul_op_mul;
                ctrl_word.div_op = div_op_div;
				ctrl_word.mem_op = mem_ops'({1'b0, load_f3_lw});
                ctrl_word.branch_op = br_op_jalr;
				ctrl_word.pc_sel = alu_out_pc;
				ctrl_word.cmp_m2_sel = imm_out_cmp;
				ctrl_word.ex_action = {1'b0, 1'b0, 1'b1, 1'b1, 1'b0};
				imm = {{20{if_id.inst[31]}}, if_id.inst[31:20]};
				reads_from_rs1 = 1'b1;
				reads_from_rs2 = 1'b0;
                is_alu_inst = 1'b0;
                is_mul_inst = 1'b0;
                is_div_inst = 1'b0;
                is_mem_inst = 1'b0;
                is_br_inst = 1'b1; 
			end 

            op_b_br : begin // Branches
				ctrl_word.alu_m1_sel = pc_out;
				ctrl_word.alu_m2_sel = imm_out;
				ctrl_word.wb_sel = alu_out;
				ctrl_word.alu_op = alu_op_add;
                ctrl_word.mul_op = mul_op_mul;
                ctrl_word.div_op = div_op_div;
				ctrl_word.mem_op = mem_ops'({1'b0, load_f3_lw});
                ctrl_word.branch_op = br_ops'(funct3_branch);
				ctrl_word.pc_sel = alu_out_pc;
				ctrl_word.cmp_m2_sel = rs2_out_cmp;
				ctrl_word.ex_action = {1'b0, 1'b0, 1'b0, 1'b1, 1'b0};
				imm = {{19{if_id.inst[31]}}, if_id.inst[31], if_id.inst[7], if_id.inst[30:25], if_id.inst[11:8], 1'b0};
				reads_from_rs1 = 1'b1;
				reads_from_rs2 = 1'b1; 
                is_alu_inst = 1'b0;
                is_mul_inst = 1'b0;
                is_div_inst = 1'b0;
                is_mem_inst = 1'b0;
                is_br_inst = 1'b1;
			end

            default: begin
                ctrl_word.alu_m1_sel = rs1_out;
				ctrl_word.alu_m2_sel = imm_out;
				ctrl_word.wb_sel = alu_out;
				ctrl_word.alu_op = alu_op_add;
                ctrl_word.mul_op = mul_op_mul;
                ctrl_word.div_op = div_op_div;
				ctrl_word.branch_op = br_op_beq;
				ctrl_word.mem_op = mem_ops'({1'b0, load_f3_lw});
				ctrl_word.pc_sel = pc_out_pc;
				ctrl_word.cmp_m2_sel = imm_out_cmp;
				ctrl_word.ex_action = {1'b0, 1'b0, 1'b0, 1'b0, 1'b0};
				imm = '0;
				reads_from_rs1 = 1'b0;
				reads_from_rs2 = 1'b0;
                is_alu_inst = 1'b0;
                is_mul_inst = 1'b0;
                is_div_inst = 1'b0;
                is_mem_inst = 1'b0;
                is_br_inst = 1'b0; 
            end
        endcase // unique case (opcode)
    end // always_comb

endmodule // id_stage
