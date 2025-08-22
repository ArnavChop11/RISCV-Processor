// READY FOR TESTING!!!
module commit 
import rv32i_types::*;
#(
    parameter PHYS_REG_COUNT = 64,
    parameter ROB_SIZE = 16
)
(
    input   logic           rst,

    input   rob_cm_t        rob_cm,
    
    output  rob_rat_t       rob_rat,

    output  cm_monitor_t    cm_monitor,

    output  logic           cm_branch_mispredict,
    output  logic   [31:0]  cm_branch_pc
);

    // Commit logic
    always_comb begin
        if (rst) begin
            rob_rat.do_commit = 1'b0;
            rob_rat.rd_paddr_committed = '0;
            rob_rat.rd_committed = rob_cm.rd_addr_committed;
	        rob_rat.restore = 1'b0;
            rob_rat.use_rd_committed = rob_cm.use_rd_committed;
            cm_branch_mispredict = 1'b0;
            cm_branch_pc = '0;
        end else begin
            // Commit request from ROB
            rob_rat.do_commit = 1'b0;
            rob_rat.rd_paddr_committed = 'x;
            rob_rat.rd_committed = 'x;
            rob_rat.use_rd_committed = 'x;

            cm_branch_mispredict = 1'b0;
            cm_branch_pc = '0;

            if (rob_cm.do_commit) begin  
                rob_rat.use_rd_committed = rob_cm.use_rd_committed;        
                // If instruction writes to a register
                if (rob_cm.use_rd_committed) begin
                    // Update RRAT with new physical register mapping
                    rob_rat.do_commit = 1'b1;
                    rob_rat.rd_paddr_committed = rob_cm.rd_paddr_committed;
                    rob_rat.rd_committed = rob_cm.rd_addr_committed;
                end else begin
                    rob_rat.do_commit = 1'b1;
                end
                if (rob_cm.branch_mispredict) begin
                    cm_branch_mispredict = 1'b1;
                    cm_branch_pc = rob_cm.branch_target_pc;
                end
            end else begin
                rob_rat.do_commit = 1'b0;
            end
            rob_rat.restore = cm_branch_mispredict;
        end
    end

    // Assign pass-through signals for the monitor
    assign cm_monitor.order     = rob_cm.order;
    assign cm_monitor.valid     = rob_cm.do_commit;
    assign cm_monitor.inst      = rob_cm.inst;
    assign cm_monitor.pc        = rob_cm.pc;
    assign cm_monitor.next_pc   = rob_cm.is_br_inst ? rob_cm.branch_target_pc : rob_cm.pc + 'd4;
    assign cm_monitor.rs1_addr  = rob_cm.rs1_addr;
    assign cm_monitor.rs2_addr  = rob_cm.rs2_addr;
    assign cm_monitor.rs1_paddr = rob_cm.rs1_paddr;
    assign cm_monitor.rs2_paddr = rob_cm.rs2_paddr;
    assign cm_monitor.rd_paddr  = rob_cm.rd_paddr_committed;
    assign cm_monitor.rd_addr   = rob_cm.rd_addr_committed;
    assign cm_monitor.mem_addr  = rob_cm.mem_addr;
    assign cm_monitor.mem_rmask = rob_cm.mem_rmask;
    assign cm_monitor.mem_wmask = rob_cm.mem_wmask;
    assign cm_monitor.mem_rdata = rob_cm.mem_rdata;
    assign cm_monitor.mem_wdata = rob_cm.mem_wdata;

endmodule
