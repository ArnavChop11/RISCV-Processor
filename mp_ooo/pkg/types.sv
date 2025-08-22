package rv32i_types;

    localparam NUM_PHYS_REGS = 64;
    localparam ALU_RS_DEPTH = 2;
    localparam MUL_RS_DEPTH = 2;
    localparam DIV_RS_DEPTH = 2;
    localparam MEM_RS_DEPTH = 2;
    localparam BR_RS_DEPTH = 2;
    localparam INST_FIFO_DEPTH = 16;
    localparam ROB_DEPTH = 16;
    localparam NUM_FU = 5;
    localparam MUL_STAGES = 4;
    localparam DIV_STAGES = 7;


    // opcode definitions for debug
    typedef enum logic [13:0] {
        dbg_op_b_lui                = 14'b0000_000_0110111, // load upper immediate (U type)
        dbg_op_b_auipc              = 14'b0001_000_0010111, // add upper immediate PC (U type)
        dbg_op_b_jal                = 14'b0010_000_1101111, // jump and link (J type)
        dbg_op_b_jalr               = 14'b0011_000_1100111, // jump and link register (I type)
			      
        dbg_op_b_br_branch_f3_beq   = 14'b0100_000_1100011, // branch (B type)
        dbg_op_b_br_branch_f3_bne   = 14'b0100_001_1100011, // branch (B type)
        dbg_op_b_br_branch_f3_blt   = 14'b0100_100_1100011, // branch (B type)
        dbg_op_b_br_branch_f3_bge   = 14'b0100_101_1100011, // branch (B type)
        dbg_op_b_br_branch_f3_bltu  = 14'b0100_110_1100011, // branch (B type)
        dbg_op_b_br_branch_f3_bgeu  = 14'b0100_111_1100011, // branch (B type)
			      
        op_b_load_load_f3_lb        = 14'b0101_000_0000011, // load (I type)
        op_b_load_load_f3_lh        = 14'b0101_001_0000011, // load (I type)
        op_b_load_load_f3_lw        = 14'b0101_010_0000011, // load (I type)
        op_b_load_load_f3_lbu       = 14'b0101_100_0000011, // load (I type)
        op_b_load_load_f3_lhu       = 14'b0101_101_0000011, // load (I type)
			      
        dbg_op_b_store_store_f3_sb  = 14'b0110_000_0100011, // store (S type)
        dbg_op_b_store_store_f3_sh  = 14'b0110_001_0100011, // store (S type)
        dbg_op_b_store_store_f3_sl  = 14'b0110_010_0100011, // store (S type)
			      
        dbg_op_b_imm_addi           = 14'b0111_000_0010011, // arith ops with register/immediate operands (I type)
        dbg_op_b_imm_slti           = 14'b0111_010_0010011, // arith ops with register/immediate operands (I type)
        dbg_op_b_imm_sltiu          = 14'b0111_011_0010011, // arith ops with register/immediate operands (I type)
        dbg_op_b_imm_xori           = 14'b0111_100_0010011, // arith ops with register/immediate operands (I type)
        dbg_op_b_imm_ori            = 14'b0111_110_0010011, // arith ops with register/immediate operands (I type)
        dbg_op_b_imm_andi           = 14'b0111_111_0010011, // arith ops with register/immediate operands (I type)
        dbg_op_b_imm_slli           = 14'b0111_001_0010011, // arith ops with register/immediate operands (I type)
        dbg_op_b_imm_srli           = 14'b0111_101_0010011, // arith ops with register/immediate operands (I type)
        dbg_op_b_imm_srai           = 14'b1000_101_0010011, // arith ops with register/immediate operands (I type)
			      
        dbg_op_b_reg_add            = 14'b1001_000_0110011,  // arith ops with register operands (R type)
        dbg_op_b_reg_sub            = 14'b1010_000_0110011,  // arith ops with register operands (R type)
        dbg_op_b_reg_sll            = 14'b1001_001_0110011,  // arith ops with register operands (R type)
        dbg_op_b_reg_slt            = 14'b1001_010_0110011,  // arith ops with register operands (R type)
        dbg_op_b_reg_sltu           = 14'b1001_011_0110011,  // arith ops with register operands (R type)
        dbg_op_b_reg_xor            = 14'b1001_100_0110011,  // arith ops with register operands (R type)
        dbg_op_b_reg_srl            = 14'b1001_101_0110011,  // arith ops with register operands (R type)
        dbg_op_b_reg_sra            = 14'b1011_101_0110011,  // arith ops with register operands (R type)
        dbg_op_b_reg_or             = 14'b1001_110_0110011,  // arith ops with register operands (R type)
        dbg_op_b_reg_and            = 14'b1001_111_0110011,  // arith ops with register operands (R type)

	    dbg_nop                     = 14'b1100_000_0000000,
	    dbg_illegal                 = 14'b1101_000_0000000			      
    } opcode_debug_t;

    // Types for cache controller
    typedef enum integer unsigned {
        s_idle,
        s_tag_check,
        s_allocate,
        s_write_back,
        s_allocate_prop
    } cache_state_t;

   // Types for memory/cache Adapter
    typedef enum integer unsigned {
        s_adapter_idle,
        s_first_burst,
        s_sec_burst,
        s_third_burst,
        s_fourth_burst,
        s_adapter_read_addr,
        s_adapter_done
    } adapter_state_t;

    // Types for memory arbiter
    typedef enum integer unsigned {
        s_bmem_arb_free,
        s_bmem_arb_imem_rd,
        s_bmem_arb_dmem_wr,
        s_bmem_arb_dmem_rd
    } bmem_arb_state_t;

    // MUX definitions
    typedef enum logic [1:0] {
        rs1_out   = 2'b00,
        pc_out    = 2'b01,
        zero_out  = 2'b11
    } alu_m1_sel_t;

    typedef enum logic {
        rs2_out = 1'b0,
        imm_out = 1'b1
    } alu_m2_sel_t;

    typedef enum logic {
        rs2_out_cmp = 1'b0,
        imm_out_cmp = 1'b1
    } cmp_m2_sel_t;

    typedef enum logic [1:0] {
        alu_out    = 2'b00,
        dmem_out   = 2'b01,
        cmp_out    = 2'b10,
        pc_plus4   = 2'b11
    } wb_sel_t;

    typedef enum logic {
        pc_out_pc    = 1'b0,
        alu_out_pc   = 1'b1
    } pc_sel_t;

    // Opcode definitions
    typedef enum logic [6:0] {
        op_b_lui       = 7'b0110111, // load upper immediate (U type)
        op_b_auipc     = 7'b0010111, // add upper immediate PC (U type)
        op_b_jal       = 7'b1101111, // jump and link (J type)
        op_b_jalr      = 7'b1100111, // jump and link register (I type)
        op_b_br        = 7'b1100011, // branch (B type)
        op_b_load      = 7'b0000011, // load (I type)
        op_b_store     = 7'b0100011, // store (S type)
        op_b_imm       = 7'b0010011, // arith ops with register/immediate operands (I type)
        op_b_reg       = 7'b0110011  // arith ops with register operands (R type)
    } rv32i_opcode;

    // funct3 definitions
    typedef enum logic [2:0] {
        branch_f3_beq  = 3'b000,
        branch_f3_bne  = 3'b001,
        branch_f3_blt  = 3'b100,
        branch_f3_bge  = 3'b101,
        branch_f3_bltu = 3'b110,
        branch_f3_bgeu = 3'b111
    } branch_f3_t;

    typedef enum logic [3:0] {
        arith_f3_add    = 4'b0000, // check logic 30 for sub if op_reg op
        arith_f3_sll    = 4'b0001,
        arith_f3_slt    = 4'b0010,
        arith_f3_sltu   = 4'b0011,
        arith_f3_xor    = 4'b0100,
        arith_f3_sr     = 4'b0101, // check logic 30 for logical/arithmetic
        arith_f3_or     = 4'b0110,
        arith_f3_and    = 4'b0111,
        arith_f3_mul    = 4'b1000,
        arith_f3_mulh   = 4'b1001,
        arith_f3_mulhsu = 4'b1010,
        arith_f3_mulhu  = 4'b1011,
        arith_f3_div    = 4'b1100,
        arith_f3_divu   = 4'b1101,
        arith_f3_rem    = 4'b1110,
        arith_f3_remu   = 4'b1111
    } arith_f3_t;

    typedef enum logic [2:0] {
        load_f3_lb     = 3'b000,
        load_f3_lh     = 3'b001,
        load_f3_lw     = 3'b010,
        load_f3_lbu    = 3'b100,
        load_f3_lhu    = 3'b101
    } load_f3_t;

    typedef enum logic [2:0] {
        store_f3_sb    = 3'b000,
        store_f3_sh    = 3'b001,
        store_f3_sw    = 3'b010
    } store_f3_t;

    // ALU operation definitions
    typedef enum logic [2:0] {
        alu_op_add     = 3'b000,
        alu_op_sll     = 3'b001,
        alu_op_sra     = 3'b010,
        alu_op_sub     = 3'b011,
        alu_op_xor     = 3'b100,
        alu_op_srl     = 3'b101,
        alu_op_or      = 3'b110,
        alu_op_and     = 3'b111
    } alu_ops;

    // MUL operation definitions
    typedef enum logic [1:0] {
        mul_op_mul    = 2'b00,
        mul_op_mulh   = 2'b01,
        mul_op_mulhsu = 2'b10,
        mul_op_mulhu  = 2'b11
    } mul_ops;

    // DIV operation definitions
    typedef enum logic [1:0] {
        div_op_div  = 2'b00,
        div_op_divu = 2'b01,
        div_op_rem  = 2'b10,
        div_op_remu = 2'b11
    } div_ops;

    // MEM operation definitions
    typedef enum logic [3:0] { 
        mem_op_lb   = 4'b0000,
        mem_op_lh   = 4'b0001,
        mem_op_lw   = 4'b0010,
        mem_op_lbu  = 4'b0100,
        mem_op_lhu  = 4'b0101,
        mem_op_sb   = 4'b1000,
        mem_op_sh   = 4'b1001,
        mem_op_sw   = 4'b1010
    } mem_ops;

    typedef enum logic [2:0] {
        br_op_beq   = 3'b000,
        br_op_bne   = 3'b001,
        br_op_jal   = 3'b010,
        br_op_jalr  = 3'b011,
        br_op_blt   = 3'b100,
        br_op_bge   = 3'b101,
        br_op_bltu  = 3'b110,
        br_op_bgeu  = 3'b111
    } br_ops;

    // Control structures
    typedef struct packed {
        logic   dmem_wr;
        logic   dmem_ld;
        logic   reg_file_wb;
        logic   pc_update;
        logic   cmp_alu;
    } ex_action_t;

    typedef struct packed {
        alu_m1_sel_t    alu_m1_sel; 
        alu_m2_sel_t    alu_m2_sel; 
        wb_sel_t        wb_sel;      
        alu_ops         alu_op;     
        mul_ops         mul_op;     
        div_ops         div_op; 
        mem_ops         mem_op;  
        br_ops          branch_op;   
        pc_sel_t        pc_sel;     
        cmp_m2_sel_t    cmp_m2_sel; 
        ex_action_t     ex_action; 
    } ctrl_word_t;

    typedef struct packed {
        alu_m1_sel_t    alu_m1_sel; 
        alu_m2_sel_t    alu_m2_sel; 
        wb_sel_t        wb_sel;     
        alu_ops         alu_op;
        branch_f3_t     cmp_op;     
        cmp_m2_sel_t    cmp_m2_sel; 
        ex_action_t     ex_action;
        logic 	        is_alu_inst;
        logic 	        valid_inst;
    } alu_ctrl_word_t;

    typedef struct packed {     
        mul_ops mul_op;     
        logic 	is_mul_inst;
        logic 	valid_inst;
    } mul_ctrl_word_t;

    typedef struct packed {     
        div_ops div_op;     
        logic 	is_div_inst;
        logic 	valid_inst;
    } div_ctrl_word_t;

    typedef struct packed {
        mem_ops mem_op;
        logic   is_mem_inst;      
        logic   valid_inst;
    } mem_ctrl_word_t;
    
    typedef struct packed {
        br_ops      br_op;
        logic       is_br_inst;
        logic       valid_inst;
    } br_ctrl_word_t;

    ///////////////////////////////
    // Pipeline register structures
    ///////////////////////////////

    // Fetch -> Decode/Rename/Dispatch
    typedef struct packed {
        logic   [31:0]  inst;
        logic   [31:0]  pc;
        logic           fifo_empty;
        logic           predict_taken;
        logic   [31:0]  predicted_target;
    } if_id_t;

    // Decode/Rename/Dispatch -> Fetch
    typedef struct packed {
        logic   read_inst;
    } id_if_t;

    // Decode/Rename/Dispatch -> Issue
    typedef struct packed {
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rs1_paddr;
        logic 			                    rs1_ready;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rs2_paddr;
        logic 			                    rs2_ready;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rd_paddr;
        logic   [$clog2(ROB_DEPTH)-1:0]     rob_idx;
    } id_res_t;

    typedef struct packed {
        logic   [31:0]  pc;
        alu_ctrl_word_t alu_ctrl_word; 
        logic   [31:0]  imm; 
        logic           rs2_used;
        logic           rs1_used;
    } id_alu_res_t;

    typedef struct packed {
        mul_ctrl_word_t mul_ctrl_word; 
    } id_mul_res_t;

    typedef struct packed {
        div_ctrl_word_t div_ctrl_word; 
    } id_div_res_t;

    typedef struct packed {
        mem_ctrl_word_t mem_ctrl_word;
        logic           rs2_used;
        logic           rd_used;
        logic   [31:0]  imm;
    } id_mem_res_t;

    typedef struct packed {
        br_ctrl_word_t  br_ctrl_word; 
        logic           rs1_used;
        logic           rs2_used;
        logic           rd_used;
        logic           predict_taken;
        logic   [31:0]  predicted_target;
        logic   [31:0]  pc;
        logic   [31:0]  imm;
    } id_br_res_t;

    // Issue -> Decode/Rename/Dispatch
    typedef struct packed {
        logic   alu_ready;
    } alu_res_id_t;

    typedef struct packed {
        logic   mul_ready;
    } mul_res_id_t;

    typedef struct packed {
        logic   div_ready;
    } div_res_id_t;

    typedef struct packed {
        logic   mem_ready;
    } mem_res_id_t;

    typedef struct packed {
        logic   br_ready;
    } br_res_id_t;

    // Issue -> Functional Units
    typedef struct packed {
        logic   [31:0]                      pc;
        alu_ctrl_word_t                     alu_ctrl_word;
        logic   [31:0]                      imm;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rd_paddr;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rs1_paddr;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rs2_paddr;
        logic   [$clog2(ROB_DEPTH)-1:0]     rob_idx;
        logic                               valid_res;
    } alu_res_fu_t;

    typedef struct packed {
        mul_ctrl_word_t                     mul_ctrl_word;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rd_paddr;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rs1_paddr;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rs2_paddr;
        logic   [$clog2(ROB_DEPTH)-1:0]     rob_idx;
        logic                               valid_res;
    } mul_res_fu_t;

    typedef struct packed {
        div_ctrl_word_t                     div_ctrl_word;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rd_paddr;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rs1_paddr;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rs2_paddr;
        logic   [$clog2(ROB_DEPTH)-1:0]     rob_idx;
        logic                               valid_res;
    } div_res_fu_t;

    typedef struct packed {
        mem_ctrl_word_t                     mem_ctrl_word;
        logic   [31:0]                      imm;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rd_paddr;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rs1_paddr;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rs2_paddr;
        logic   [$clog2(ROB_DEPTH)-1:0]     rob_idx;
        logic                               valid_res;
    } mem_res_fu_t;

    typedef struct packed {
        br_ctrl_word_t                      br_ctrl_word;
        logic   [31:0]                      imm;
        logic   [31:0]                      pc;
        logic                               predict_taken;
        logic   [31:0]                      predicted_target;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rd_paddr;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rs1_paddr;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rs2_paddr;
        logic   [$clog2(ROB_DEPTH)-1:0]     rob_idx;
        logic                               valid_res;
        logic                               rs1_used;
        logic                               rs2_used;
        logic                               rd_used;
    } br_res_fu_t;

    // Functional Units -> Reservation Stations
    typedef struct packed {
        logic   valid;
    } fu_res_t;

    // Functional Units -> Writeback
    typedef struct packed {
        logic   [31:0]                      rd_data;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rd_paddr;
        logic   [$clog2(ROB_DEPTH)-1:0]     rob_idx;
        logic                               valid;
        logic                               use_rd;
        logic                               branch_mispredict;
        logic   [31:0]                      branch_target_pc;
    } fu_cdb_t;

    typedef struct packed {
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rd_paddr;
        logic   [$clog2(ROB_DEPTH)-1:0]     rob_idx;
        logic                               valid;
        mul_ops                             mul_op;
    } mul_shift_t;

    typedef struct packed {
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rd_paddr;
        logic   [$clog2(ROB_DEPTH)-1:0]     rob_idx;
        logic                               valid;
        div_ops                             div_op;
        logic   [31:0]                      rs1_data;
        logic                               overflow;
    } div_shift_t;

    // Writeback -> Functional Units
    typedef struct packed {
        logic                               ready;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rd_paddr;
        logic   [31:0]                      rd_data;
        logic                               valid;
        logic                               use_rd;
        logic                               branch_mispredict;
        logic   [31:0]                      branch_target_pc;
    } cdb_fu_t;

    ///////////////////////////
    // Passes to ERR Structures
    ///////////////////////////

    // Decode/Rename/Dispatch -> RAT
    typedef struct packed {
        logic   [4:0]   rs1;
        logic   [4:0]   rs2;
        logic   [4:0]   rd;
        logic 	        use_rd;
        logic 	        valid_inst;
    } id_rat_t;

    // Decode/Rename/Dispatch -> ROB
    typedef struct packed {
        logic                               valid;
        logic   [31:0]                      inst;
        logic   [31:0]                      pc;
        logic   [4:0]                       rs1_addr;
        logic   [4:0]                       rs2_addr;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rs1_paddr;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rs2_paddr;
        logic   [$clog2(ROB_DEPTH)-1:0]     rob_idx;
        logic                               is_mem_inst;
        logic                               is_br_inst;
    } id_rob_t;

    // RAT -> Decode/Rename/Dispatch
    typedef struct packed {
        logic 	                            all_dispatched;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rs1_paddr;
        logic 			                    rs1_ready;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rs2_paddr;
        logic 			                    rs2_ready;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rd_paddr;
    } rat_id_t;

    // Memory FU -> ROB
    typedef struct packed {
        logic   [31:0]                  mem_addr;
        logic   [3:0]                   mem_rmask;
        logic   [3:0]                   mem_wmask;
        logic   [31:0]                  mem_rdata;
        logic   [31:0]                  mem_wdata;
        logic   [$clog2(ROB_DEPTH)-1:0] rob_idx;
        logic                           valid;
    } mem_rob_t;

    // Commit -> RAT
    typedef struct packed {
        logic   [4:0]                       rd_committed;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rd_paddr_committed;
        logic 			                    do_commit;
        logic                               use_rd_committed;
        logic 			                    restore;
    } rob_rat_t;

    // Commit -> Monitor
    typedef struct packed {
        logic           valid;
        logic   [63:0]  order;
        logic   [31:0]  inst;
        logic   [31:0]  pc;
        logic   [31:0]  next_pc;
        logic   [4:0]   rs1_addr;
        logic   [4:0]   rs2_addr;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rs1_paddr;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rs2_paddr;
        logic   [4:0]   rd_addr;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rd_paddr;
        logic   [31:0]  mem_addr;
        logic   [3:0]   mem_rmask;
        logic   [3:0]   mem_wmask;
        logic   [31:0]  mem_rdata;
        logic   [31:0]  mem_wdata;
    } cm_monitor_t;

    // ROB -> Decode/Rename/Dispatch
    typedef struct packed {
        logic   [$clog2(ROB_DEPTH)-1:0]     rob_idx;
        logic                               rob_full;
    } rob_id_t;

    // RAT -> ROB
    typedef struct packed {
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rd_paddr;
        logic   [4:0]                       rd_addr;
        logic                               use_rd;
        logic                               rat_entry_valid;
    } rat_rob_t;

    // ROB -> Commit
    typedef struct packed {
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rd_paddr_committed;
        logic   [4:0]                       rd_addr_committed;
        logic                               use_rd_committed;
        logic                               do_commit;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rs1_paddr;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rs2_paddr;
        logic                               branch_mispredict;
        logic   [31:0]                      branch_target_pc;
        logic                               is_br_inst;
        // Purely for monitor
        logic   [63:0]  order;
        logic   [31:0]  inst;
        logic   [31:0]  pc;
        logic   [4:0]   rs1_addr;
        logic   [4:0]   rs2_addr;
        logic   [31:0]  mem_addr;
        logic   [3:0]   mem_rmask;
        logic   [3:0]   mem_wmask;
        logic   [31:0]  mem_rdata;
        logic   [31:0]  mem_wdata;
    } rob_cm_t;

    // ROB -> MEM Reservation Staion
    typedef struct packed {
        logic                           is_mem_inst;
        logic   [$clog2(ROB_DEPTH)-1:0] head;
    } rob_mem_res_t;

    // PRF -> Reservation Stations
    typedef struct packed {
        logic   [31:0]  rs1_data;
        logic   [31:0]  rs2_data;
    } prf_alu_fu_t;

    typedef struct packed {
        logic   [31:0]  rs1_data;
        logic   [31:0]  rs2_data;
    } prf_mul_fu_t;

    typedef struct packed {
        logic   [31:0]  rs1_data;
        logic   [31:0]  rs2_data;
    } prf_div_fu_t;

    typedef struct packed {
        logic   [31:0]  rs1_data;
        logic   [31:0]  rs2_data;
    } prf_mem_fu_t;

    typedef struct packed {
        logic   [31:0]  rs1_data;
        logic   [31:0]  rs2_data;
    } prf_br_fu_t;

    // Reservation Stations -> PRF
    typedef struct packed {
        logic   [$clog2(NUM_PHYS_REGS)-1:0] alu_rs1_paddr;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] alu_rs2_paddr;
    } alu_res_prf_t;

    typedef struct packed {
        logic   [$clog2(NUM_PHYS_REGS)-1:0] mul_rs1_paddr;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] mul_rs2_paddr;
    } mul_res_prf_t;

    typedef struct packed {
        logic   [$clog2(NUM_PHYS_REGS)-1:0] div_rs1_paddr;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] div_rs2_paddr;
    } div_res_prf_t;

    typedef struct packed {
        logic   [$clog2(NUM_PHYS_REGS)-1:0] mem_rs1_paddr;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] mem_rs2_paddr;
    } mem_res_prf_t;

    typedef struct packed {
        logic   [$clog2(NUM_PHYS_REGS)-1:0] br_rs1_paddr;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] br_rs2_paddr;
    } br_res_prf_t;

    // Writeback -> PRF
    typedef struct packed {
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rd_paddr;
        logic 	                            rd_we;
        logic   [31:0]                      rd_data;
    } fu_prf_t;

    /////////////////
    // ERR Structures
    /////////////////

    // Common Data Bus
    typedef struct packed {
        logic   [$clog2(NUM_PHYS_REGS)-1:0] cdb_paddr;
        logic   [31:0]                      cdb_data;
        logic 			                    cdb_valid;
        logic   [$clog2(ROB_DEPTH)-1:0]     cdb_rob_idx;
        logic                               cdb_use_rd;
        logic                               cdb_branch_mispredict;
        logic   [31:0]                      cdb_branch_target_pc;
    } cdb_t;

    // ALU Reservation Station Entry
    typedef struct packed {
        logic   [31:0]                      pc;
        alu_ctrl_word_t                     alu_ctrl_word;
        logic   [31:0]                      imm;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rd_paddr;
        logic                               rs1_ready;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rs1_paddr;
        logic                               rs1_used;
        logic                               rs2_ready;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rs2_paddr;
        logic                               rs2_used;
        logic                               alu_entry_valid;
        logic   [$clog2(ROB_DEPTH)-1:0]     rob_idx;
    } alu_res_entry_t;

    // MUL Reservation Station Entry
    typedef struct packed {
        mul_ctrl_word_t                     mul_ctrl_word;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rd_paddr;
        logic                               rs1_ready;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rs1_paddr;
        logic                               rs2_ready;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rs2_paddr;
        logic                               mul_entry_valid;
        logic   [$clog2(ROB_DEPTH)-1:0]     rob_idx;
    } mul_res_entry_t;

    // DIV Reservation Station Entry
    typedef struct packed {
        div_ctrl_word_t                     div_ctrl_word;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rd_paddr;
        logic                               rs1_ready;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rs1_paddr;
        logic                               rs2_ready;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rs2_paddr;
        logic                               div_entry_valid;
        logic   [$clog2(ROB_DEPTH)-1:0]     rob_idx;
    } div_res_entry_t;

    // MEM Reservation Station Entry
    typedef struct packed {
        mem_ctrl_word_t                     mem_ctrl_word;
        logic   [31:0]                      imm;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rd_paddr;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rs1_paddr;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rs2_paddr;
        logic                               rs2_used;
        logic   [$clog2(ROB_DEPTH)-1:0]     rob_idx;
    } mem_res_entry_t;

    // BR Reservation Station Entry
    typedef struct packed {
        logic   [31:0]                      pc;
        br_ctrl_word_t                      br_ctrl_word;
        logic   [31:0]                      imm;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rd_paddr;
        logic                               rs1_ready;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rs1_paddr;
        logic                               rs1_used;
        logic                               rs2_ready;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rs2_paddr;
        logic                               rs2_used;
        logic                               rd_used;
        logic                               br_entry_valid;
        logic   [$clog2(ROB_DEPTH)-1:0]     rob_idx;
        logic                               predict_taken;
        logic   [31:0]                      predicted_target;
    } br_res_entry_t;

    // Re-order Buffer
    typedef struct packed {
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rd_paddr;
        logic   [4:0]                       rd_addr;
        logic                               use_rd;
        logic                               complete;
        logic                               rob_entry_valid;
        logic                               is_mem_inst;
        logic                               is_br_inst;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rs1_paddr;
        logic   [$clog2(NUM_PHYS_REGS)-1:0] rs2_paddr; 
        // Purely for monitor
        logic   [31:0]  inst;
        logic   [31:0]  pc;
        logic   [4:0]   rs1_addr;
        logic   [4:0]   rs2_addr;
        logic   [31:0]  mem_addr;
        logic   [3:0]   mem_rmask;
        logic   [3:0]   mem_wmask;
        logic   [31:0]  mem_rdata;
        logic   [31:0]  mem_wdata;
    } rob_entry_t;

    typedef enum logic [6:0] {
        base           = 7'b0000000,
        variant        = 7'b0100000
    } funct7_t;

    typedef union packed {
        logic [31:0] word;

        struct packed {
            logic [11:0] i_imm;
            logic [4:0]  rs1;
            logic [2:0]  funct3;
            logic [4:0]  rd;
            rv32i_opcode opcode;
        } i_type;

        struct packed {
            logic [6:0]  funct7;
            logic [4:0]  rs2;
            logic [4:0]  rs1;
            logic [2:0]  funct3;
            logic [4:0]  rd;
            rv32i_opcode opcode;
        } r_type;

        struct packed {
            logic [11:5] imm_s_top;
            logic [4:0]  rs2;
            logic [4:0]  rs1;
            logic [2:0]  funct3;
            logic [4:0]  imm_s_bot;
            rv32i_opcode opcode;
        } s_type;


        // struct packed {
        //
        // } b_type;

        struct packed {
            logic [11:5] imm_b_top;
            logic [4:0]  rs2;
            logic [4:0]  rs1;
            logic [2:0]  funct3;
            logic [4:1]  imm_b_bot;
            logic        imm11;
            rv32i_opcode opcode;
        } b_type;

        struct packed {
            logic [31:12] imm;
            logic [4:0]   rd;
            rv32i_opcode  opcode;
        } u_type;

        struct packed {
            logic [31:12] imm;
            logic [4:0]   rd;
            rv32i_opcode  opcode;
        } j_type;

    } instr_t;

    

endpackage // rv32i_types

