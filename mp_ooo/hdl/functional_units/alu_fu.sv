// READY FOR TESTING!!!
module alu_fu 
import rv32i_types::*;
(
    input   alu_res_fu_t    alu_res_fu,
    output  fu_res_t        alu_fu_res,

    input   prf_alu_fu_t    prf_alu_fu,

    input   cdb_fu_t        cdb_alu_fu,
    output  fu_cdb_t        alu_fu_cdb
);

    logic   [31:0]  a;
    logic   [31:0]  b;

    logic   [31:0]  au;
    logic   [31:0]  bu;

    logic signed    [31:0] as;
    logic signed    [31:0] bs;

    logic   [31:0]  aluout;

    logic           cmpout;

    always_comb begin
        // assign a based on ALU MUX selection with cdb forwarding
        if (cdb_alu_fu.valid && cdb_alu_fu.use_rd && (cdb_alu_fu.rd_paddr != '0) && (cdb_alu_fu.rd_paddr == alu_res_fu.rs1_paddr) && (alu_m1_sel_t'(alu_res_fu.alu_ctrl_word.alu_m1_sel) == rs1_out)) begin
	        a = cdb_alu_fu.rd_data;
	    end else if (alu_m1_sel_t'(alu_res_fu.alu_ctrl_word.alu_m1_sel) == rs1_out) a = prf_alu_fu.rs1_data;
        else if (alu_m1_sel_t'(alu_res_fu.alu_ctrl_word.alu_m1_sel) == pc_out) a = alu_res_fu.pc;
        else a = 32'b0;

        // assign b based on ALU MUX selection with forwarding
        if (cdb_alu_fu.valid && cdb_alu_fu.use_rd && (cdb_alu_fu.rd_paddr != '0) && ((cdb_alu_fu.rd_paddr == alu_res_fu.rs2_paddr) && (alu_m2_sel_t'(alu_res_fu.alu_ctrl_word.alu_m2_sel) == rs2_out))) begin
	        b = cdb_alu_fu.rd_data;
	    end else if (alu_m2_sel_t'(alu_res_fu.alu_ctrl_word.alu_m2_sel) == rs2_out) b = prf_alu_fu.rs2_data;
        else b = alu_res_fu.imm;

        // ALU Unit
        unique case (alu_res_fu.alu_ctrl_word.alu_op)
            alu_op_add: aluout = a +  b;
            alu_op_sll: aluout = a <<  b[4:0];
            alu_op_sra: aluout = unsigned'(signed'(a) >>> b[4:0]);
            alu_op_sub: aluout = a -   b;
            alu_op_xor: aluout = a ^   b;
            alu_op_srl: aluout = a >>  b[4:0];
            alu_op_or : aluout = a |   b;
            alu_op_and: aluout = a &   b;
            default   : aluout = 'x;
        endcase
    end

    // perform CMP operations
    always_comb begin
        // assign au and as based on rs1 and writeback
        if (cdb_alu_fu.valid && cdb_alu_fu.use_rd && (cdb_alu_fu.rd_paddr != '0) && (cdb_alu_fu.rd_paddr == alu_res_fu.rs1_paddr)) begin 
	        au =  cdb_alu_fu.rd_data;
        end else au = prf_alu_fu.rs1_data;
       
        if (cdb_alu_fu.valid && cdb_alu_fu.use_rd && (cdb_alu_fu.rd_paddr != '0) && (cdb_alu_fu.rd_paddr == alu_res_fu.rs1_paddr)) begin 
	        as = signed'(cdb_alu_fu.rd_data);
        end else as = signed'(prf_alu_fu.rs1_data);

        // assign bu and bs based on rs2 and writeback
        if (cmp_m2_sel_t'(alu_res_fu.alu_ctrl_word.cmp_m2_sel) == rs2_out_cmp) begin
	        if (cdb_alu_fu.valid && cdb_alu_fu.use_rd && (cdb_alu_fu.rd_paddr != '0) && (cdb_alu_fu.rd_paddr == alu_res_fu.rs2_paddr)) begin 
	            bu =  cdb_alu_fu.rd_data;
	        end else bu = prf_alu_fu.rs2_data;
	        if (cdb_alu_fu.valid && cdb_alu_fu.use_rd && (cdb_alu_fu.rd_paddr != '0) && (cdb_alu_fu.rd_paddr == alu_res_fu.rs2_paddr)) begin 
	            bs = signed'(cdb_alu_fu.rd_data);
	        end else bs = signed'(prf_alu_fu.rs2_data);
        end else begin
            bu = alu_res_fu.imm;
            bs = signed'(alu_res_fu.imm);
        end // else: !if(cmp_m2_sel_t'(alu_res_fu.alu_ctrl_word.cmp_m2_sel) == rs2_out_cmp)

        // Comparitor Circuit
        unique case (alu_res_fu.alu_ctrl_word.cmp_op)
            branch_f3_beq : cmpout = (au == bu);
            branch_f3_bne : cmpout = (au != bu);
            branch_f3_blt : cmpout = (as <  bs);
            branch_f3_bge : cmpout = (as >=  bs);
            branch_f3_bltu: cmpout = (au <  bu);
            branch_f3_bgeu: cmpout = (au >=  bu);
            default       : cmpout = 1'bx;
        endcase
    end

    // Assign output signals
    assign alu_fu_res.valid = cdb_alu_fu.ready;

    assign alu_fu_cdb.rd_paddr = alu_res_fu.rd_paddr;
    assign alu_fu_cdb.rob_idx = alu_res_fu.rob_idx;
    assign alu_fu_cdb.valid = alu_res_fu.valid_res;
    assign alu_fu_cdb.use_rd = 1'b1;
    assign alu_fu_cdb.branch_mispredict = 1'b0;
    assign alu_fu_cdb.branch_target_pc  = '0; 

    always_comb begin
        unique case(alu_res_fu.alu_ctrl_word.wb_sel)
            alu_out : alu_fu_cdb.rd_data = aluout;
            cmp_out : alu_fu_cdb.rd_data = {{31{1'b0}}, cmpout};
            default : alu_fu_cdb.rd_data = '0;
        endcase
    end

endmodule // alu_fu
