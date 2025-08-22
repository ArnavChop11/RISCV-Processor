// covergroup instr_cg with function sample(instr_t instr);
//     // Easy covergroup to see that we're at least exercising
//     // every opcode. Since opcode is an enum, this makes bins
//     // for all its members.
//     all_opcodes : coverpoint instr.i_type.opcode;


//     // Some simple coverpoints on various instruction fields.
//     // Recognize that these coverpoints are inherently less useful
//     // because they really make sense in the context of the opcode itself.
//     all_funct7 : coverpoint funct7_t'(instr.r_type.funct7);

//     // TODO: Write the following coverpoints:

//     // Check that funct3 takes on all possible values.
//     all_funct3 : coverpoint instr.i_type.funct3;

//     // Check that the rs1 and rs2 fields across instructions take on
//     // all possible values (each register is touched).
//     all_regs_rs1 : coverpoint instr.r_type.rs1 {
//         bins regs[] = {[0:31]};
//     }
//     all_regs_rs2 : coverpoint instr.r_type.rs2 {
//         bins regs[] = {[0:31]};
//     }

//     m_extension : coverpoint {instr.r_type.opcode, instr.r_type.funct7, instr.r_type.funct3} {
//         // Multiply operations (funct7 = 0x01, funct3 = 0-3)
//         bins mul    = {op_b_reg, 7'b0000001, arith_f3_mul};
//         bins mulh   = {op_b_reg, 7'b0000001, arith_f3_mulh};
//         bins mulhsu = {op_b_reg, 7'b0000001, arith_f3_mulhsu};
//         bins mulhu  = {op_b_reg, 7'b0000001, arith_f3_mulhu};
        
//         // Divide operations (funct7 = 0x01, funct3 = 4-7)
//         bins div    = {op_b_reg, 7'b0000001, arith_f3_div};
//         bins divu   = {op_b_reg, 7'b0000001, arith_f3_divu};
//         bins rem    = {op_b_reg, 7'b0000001, arith_f3_rem};
//         bins remu   = {op_b_reg, 7'b0000001, arith_f3_remu};
//     }

//     // Now, cross coverage takes in the opcode context to correctly
//     // figure out the /actual/ coverage.
//     funct3_cross : cross instr.i_type.opcode, instr.i_type.funct3 {

//         // We want to ignore the cases where funct3 isn't relevant.

//         // For example, for JAL, funct3 doesn't exist. Put it in an ignore_bins.
//         ignore_bins JAL_FUNCT3 = funct3_cross with (instr.i_type.opcode == op_b_jal);

//         // TODO:    What other opcodes does funct3 not exist for? Put those in
//         // ignore_bins.

//         ignore_bins UTYPE_FUNCT3 = funct3_cross with (instr.i_type.opcode inside {op_b_lui, op_b_auipc});


//         // Branch instructions use funct3, but only 6 of the 8 possible values
//         // are valid. Ignore the other two -- don't add them into the coverage
//         // report. In fact, if they're generated, that's an illegal instruction.
//         illegal_bins BR_FUNCT3 = funct3_cross with
//         (instr.i_type.opcode == op_b_br
//         && !(instr.i_type.funct3 inside {branch_f3_beq, branch_f3_bne, branch_f3_blt, branch_f3_bge, branch_f3_bltu, branch_f3_bgeu}));

//         // TODO: You'll also have to ignore some funct3 cases in JALR, LOAD, and
//         // STORE. Write the illegal_bins/ignore_bins for those cases.
//         illegal_bins JALR_FUNCT3 = funct3_cross with
//         (instr.i_type.opcode == op_b_jalr
//         && (instr.i_type.funct3 != 3'b000));

//         illegal_bins LOAD_FUNCT3 = funct3_cross with
//         (instr.i_type.opcode == op_b_load
//         && !(instr.i_type.funct3 inside {load_f3_lb, load_f3_lbu, load_f3_lh, load_f3_lhu, load_f3_lw}));

//         illegal_bins STORE_FUNCT3 = funct3_cross with
//         (instr.i_type.opcode == op_b_store
//         && !(instr.i_type.funct3 inside {store_f3_sb, store_f3_sh, store_f3_sw}));
//     }

//     // Coverpoint to make separate bins for funct7.
//     // coverpoint instr.r_type.funct7 {
//     //     bins range[] = {[0:$]};
//     //     ignore_bins not_in_spec = {[1:31], [33:127]};
//     // }

//     coverpoint instr.r_type.funct7 {
//         bins base    = {7'b0000000};  // Standard ALU operations
//         bins variant = {7'b0100000};  // SUB, SRA variants
//         bins m_ext   = {7'b0000001};  // MUL/DIV operations
//         ignore_bins not_in_spec = {[2:31], [33:63], [65:127]};
//     }

//     // Cross coverage for funct7.
//     funct7_cross : cross instr.r_type.opcode, instr.r_type.funct3, instr.r_type.funct7 {

//         // No opcodes except op_b_reg and op_b_imm use funct7, so ignore the rest.
//         ignore_bins OTHER_INSTS = funct7_cross with
//         (!(instr.r_type.opcode inside {op_b_reg, op_b_imm}));

//         // TODO: Get rid of all the other cases where funct7 isn't necessary, or cannot
//         // take on certain values.

//         illegal_bins REG_BOTH = funct7_cross with (
//         (instr.r_type.opcode == op_b_reg) && 
//         (instr.r_type.funct3 inside {arith_f3_add, arith_f3_sr}) && 
//         !(instr.r_type.funct7 inside {base, variant}));

//         illegal_bins REG_BASE = funct7_cross with (
//         (instr.r_type.opcode == op_b_reg) && 
//         !(instr.r_type.funct3 inside {arith_f3_add, arith_f3_sr}) && 
//         (instr.r_type.funct7 != base));

//         illegal_bins M_EXT_FUNCT7 = funct7_cross with (
//         (instr.r_type.opcode == op_b_reg) && 
//         (instr.r_type.funct3 >= 4'b1000) &&  // M-extension operations
//         (instr.r_type.funct7 != 7'b0000001));
        
//         illegal_bins IMM_BOTH = funct7_cross with (
//         (instr.r_type.opcode == op_b_imm) && 
//         (instr.r_type.funct3 == arith_f3_sr) && 
//         !(instr.r_type.funct7 inside {base, variant}));

//         illegal_bins IMM_BASE = funct7_cross with (
//         (instr.r_type.opcode == op_b_imm) && 
//         (instr.r_type.funct3 == arith_f3_sll) && 
//         (instr.r_type.funct7 != base));

//         ignore_bins IMM_OTHER = funct7_cross with (
//         (instr.r_type.opcode == op_b_imm) && 
//         (instr.r_type.funct3 != arith_f3_sr) &&
//         (instr.r_type.funct3 != arith_f3_sll));
//     }

// endgroup : instr_cg
