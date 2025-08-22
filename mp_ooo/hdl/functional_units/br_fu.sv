module br_fu
import rv32i_types::*;
(
    input   br_res_fu_t     br_res_fu,
    output  fu_res_t        br_fu_res,

    input   prf_br_fu_t     prf_br_fu,

    input   cdb_fu_t        cdb_br_fu,
    output  fu_cdb_t        br_fu_cdb
    
    // For branch prediction
    // input  logic           com_branch_mispredict
);
    logic   [31:0]  rs1_val;
    logic   [31:0]  rs2_val;

    logic   [31:0]  rs1_unsigned;
    logic   [31:0]  rs2_unsigned;

    logic signed    [31:0] rs1_signed;
    logic signed    [31:0] rs2_signed;

    logic   [31:0]  target_addr;
    logic   [31:0]  pcplus4;
    
    logic           branch_taken;
    logic           branch_mispredict;
    logic   [31:0]  branch_target;

    assign pcplus4 = br_res_fu.pc + 32'd4;

    // Calculate target address
    always_comb begin
        case (br_res_fu.br_ctrl_word.br_op)
            br_op_jal, br_op_beq, br_op_bne, br_op_blt, br_op_bge, br_op_bltu, br_op_bgeu: begin
                branch_target = br_res_fu.pc + br_res_fu.imm;
            end
            br_op_jalr: begin
                branch_target = rs1_val + br_res_fu.imm; // prob need to check if rs1 is ready
            end
            default: begin
                branch_target = pcplus4;
            end
        endcase
    end

   // Branch target calculation and check condition
    always_comb begin
        // Get RS1 value
        if (cdb_br_fu.valid && cdb_br_fu.use_rd && (cdb_br_fu.rd_paddr != '0) && 
            (cdb_br_fu.rd_paddr == br_res_fu.rs1_paddr) && br_res_fu.rs1_used) begin
            rs1_val = cdb_br_fu.rd_data;
        end else begin
            rs1_val = prf_br_fu.rs1_data;
        end

        // Get RS2 value
        if (cdb_br_fu.valid && cdb_br_fu.use_rd && (cdb_br_fu.rd_paddr != '0) && 
            (cdb_br_fu.rd_paddr == br_res_fu.rs2_paddr) && br_res_fu.rs2_used) begin
            rs2_val = cdb_br_fu.rd_data;
        end else begin
            rs2_val = prf_br_fu.rs2_data;
        end

        rs1_unsigned = rs1_val;
        rs2_unsigned = rs2_val;
        rs1_signed = signed'(rs1_val);
        rs2_signed = signed'(rs2_val);

        // Default values
        branch_taken = 1'b0;
        target_addr = pcplus4;

        // Calculate branch target based on branch type
        case (br_res_fu.br_ctrl_word.br_op)
            br_op_jal: begin
                // JAL: PC + immediate
                target_addr = branch_target;
                branch_taken = 1'b1;           // JAL is always taken
            end
            
            br_op_jalr: begin
                // JALR: RS1 + immediate (with lowest b cleared)
                target_addr = branch_target & ~32'b1;
                branch_taken = 1'b1;           // JALR is always taken
            end
            
            br_op_beq: begin
                target_addr = branch_target;
                branch_taken = (rs1_val == rs2_val);
            end
            
            br_op_bne: begin
                target_addr = branch_target;
                branch_taken = (rs1_val != rs2_val);
            end
            
            br_op_blt: begin
                target_addr = branch_target;
                branch_taken = (rs1_signed < rs2_signed);
            end
            
            br_op_bge: begin
                target_addr = branch_target;
                branch_taken = (rs1_signed >= rs2_signed);
            end
            
            br_op_bltu: begin
                target_addr = branch_target;
                branch_taken = (rs1_unsigned < rs2_unsigned);
            end
            
            br_op_bgeu: begin
                target_addr = branch_target;
                branch_taken = (rs1_unsigned >= rs2_unsigned);
            end
            
            default: begin
                target_addr = pcplus4;
                branch_taken = 1'b0;
            end
        endcase

        // Determine if there was a misprediction
        // For branches and JAL: predicted taken
        // For JALR, predicted not taken (PC+4), will def need a flush at commit
        if (br_res_fu.br_ctrl_word.br_op == br_op_jalr) begin
            branch_mispredict = 1'b1;
        end else begin
            // For branches and JAL
            if (branch_taken != br_res_fu.predict_taken) begin
                branch_mispredict = 1'b1;
            end else if (branch_taken && (target_addr != br_res_fu.predicted_target)) begin
                branch_mispredict = 1'b1;
            end else begin
                branch_mispredict = 1'b0;
            end
        end
    end 

    // Assign outputs
    assign br_fu_res.valid = cdb_br_fu.ready;
    
    // Common Data Bus outputs
    assign br_fu_cdb.rd_paddr = br_res_fu.rd_paddr;
    assign br_fu_cdb.rob_idx = br_res_fu.rob_idx;
    assign br_fu_cdb.valid = br_res_fu.valid_res && br_res_fu.br_ctrl_word.valid_inst;
    assign br_fu_cdb.use_rd = br_res_fu.rd_used;
    assign br_fu_cdb.branch_mispredict = branch_mispredict;
    assign br_fu_cdb.branch_target_pc = branch_taken ? target_addr : pcplus4;
    
    // For JAL/JALR, we need to write PC+4 to rd
    assign br_fu_cdb.rd_data = pcplus4;
    
    // External branch resolution outputs
    // assign br_fu_cdb.branch_target_pc = branch_taken ? target_addr : pcplus4;

endmodule // br_fu
