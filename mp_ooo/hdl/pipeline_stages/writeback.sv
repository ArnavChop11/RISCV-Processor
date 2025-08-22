module writeback 
import rv32i_types::*;
#(
    parameter PHYS_REG_COUNT = 64,  // Number of physical registers
    parameter ROB_DEPTH = 16,        // Size of ROB
    parameter NUM_FU = 5
)
(
    input   logic       clk,
    input   logic       rst,

    input   fu_cdb_t    alu_fu_cdb,
    input   fu_cdb_t    mul_fu_cdb,
    input   fu_cdb_t    div_fu_cdb,
    input   fu_cdb_t    mem_fu_cdb,
    input   fu_cdb_t    br_fu_cdb,
    output  cdb_fu_t    cdb_alu_fu,
    output  cdb_fu_t    cdb_mul_fu,
    output  cdb_fu_t    cdb_div_fu,
    output  cdb_fu_t    cdb_mem_fu,
    output  cdb_fu_t    cdb_br_fu,

    output  fu_prf_t    fu_prf,
    
    output  cdb_t       cdb,

    input   logic       cm_branch_mispredict
);

    logic [$clog2(NUM_FU)-1:0] current_fu;
    logic found_valid;

    fu_cdb_t    all_fu  [NUM_FU];

    logic   ready   [NUM_FU];
   
    // Latch in the information for FUs
    always_ff @(posedge clk) begin
        if(rst || cm_branch_mispredict) begin
            for (integer i=0; i<NUM_FU; i++) begin
                all_fu[i] <= '0;
                ready[i] <= 1'b1;
            end
        end else begin
            // Fill structures and assign ready signals for functional units
            if (cdb_alu_fu.ready && alu_fu_cdb.valid) begin
                all_fu[0] <= alu_fu_cdb;
                ready[0] <= 1'b0;
            end else if (current_fu == ($clog2(NUM_FU))'(0)) begin
                all_fu[0].valid <= 1'b0;
                ready[0] <= 1'b1;
            end
        
            if (cdb_mul_fu.ready  && mul_fu_cdb.valid) begin
                all_fu[1] <= mul_fu_cdb;
                ready[1] <= 1'b0;
            end else if (current_fu == ($clog2(NUM_FU))'(1)) begin
                all_fu[1].valid <= 1'b0;
                ready[1] <= 1'b1;
            end
        
            if (cdb_div_fu.ready && div_fu_cdb.valid) begin
                all_fu[2] <= div_fu_cdb;
                ready[2] <= 1'b0;
            end else if (current_fu == unsigned'(($clog2(NUM_FU))'(2))) begin
                all_fu[2].valid <= 1'b0;
                ready[2] <= 1'b1;
            end

            if (cdb_br_fu.ready && br_fu_cdb.valid) begin
                all_fu[3] <= br_fu_cdb;
                ready[3] <= 1'b0;
            end else if (current_fu == unsigned'(($clog2(NUM_FU))'(3))) begin
                all_fu[3].valid <= 1'b0;
                ready[3] <= 1'b1;
            end

            if (cdb_mem_fu.ready && mem_fu_cdb.valid) begin
                all_fu[4] <= mem_fu_cdb;
                ready[4] <= 1'b0;
            end else if (current_fu == unsigned'(($clog2(NUM_FU))'(4))) begin
                all_fu[4].valid <= 1'b0;
                ready[4] <= 1'b1;
            end
	    end // else: !if(rst)
    end // always_ff @ (posedge clk)
   
    // Decide which information to writeback
    always_comb begin
        found_valid = 1'b0;
        current_fu = '0;
        // Choose which fu to send data to the bus from
        for (integer i=NUM_FU-1; i>=0; i--) begin
            if (all_fu[i].valid) begin
                current_fu = unsigned'(($clog2(NUM_FU))'(i));
                found_valid = 1'b1;
                break;
            end	   
        end
    end // always_comb
   
    // Assign all the signals to write back on common bus
    assign fu_prf.rd_paddr = all_fu[current_fu].rd_paddr;
    assign fu_prf.rd_data  = all_fu[current_fu].rd_data;
    assign fu_prf.rd_we    = (found_valid && all_fu[current_fu].use_rd);

    // Common Data Bus
    assign cdb.cdb_rob_idx  = all_fu[current_fu].rob_idx;      
    assign cdb.cdb_valid    = (all_fu[current_fu].valid && found_valid);                    
    assign cdb.cdb_paddr    = all_fu[current_fu].rd_paddr;
    assign cdb.cdb_data     = all_fu[current_fu].rd_data;
    assign cdb.cdb_use_rd   = all_fu[current_fu].use_rd;

    assign cdb.cdb_branch_mispredict = (current_fu == unsigned'(($clog2(NUM_FU))'(3))) ? 
                                all_fu[3].branch_mispredict : 1'b0;
    assign cdb.cdb_branch_target_pc = (current_fu == unsigned'(($clog2(NUM_FU))'(3))) ? 
                                all_fu[3].branch_target_pc : '0;

    // Assign common data bus to alu FU
    assign cdb_alu_fu.ready    = (ready[0] || (found_valid && current_fu == unsigned'(($clog2(NUM_FU))'(0))));
    assign cdb_alu_fu.valid    = (all_fu[current_fu].valid && found_valid);                    
    assign cdb_alu_fu.rd_paddr = all_fu[current_fu].rd_paddr;
    assign cdb_alu_fu.rd_data  = all_fu[current_fu].rd_data;
    assign cdb_alu_fu.use_rd   = all_fu[current_fu].use_rd;
    assign cdb_alu_fu.branch_mispredict = 1'b0;
    assign cdb_alu_fu.branch_target_pc = '0;
   
    // Assign common data bus to mul FU
    assign cdb_mul_fu.ready    = (ready[1] || (found_valid && current_fu == unsigned'(($clog2(NUM_FU))'(1))));
    assign cdb_mul_fu.valid    = (all_fu[current_fu].valid && found_valid);                    
    assign cdb_mul_fu.rd_paddr = all_fu[current_fu].rd_paddr;
    assign cdb_mul_fu.rd_data  = all_fu[current_fu].rd_data;
    assign cdb_mul_fu.use_rd   = all_fu[current_fu].use_rd;
    assign cdb_mul_fu.branch_mispredict = 1'b0;
    assign cdb_mul_fu.branch_target_pc = '0;
   
    // Assign common data bus to div FU
    assign cdb_div_fu.ready    = (ready[2] || (found_valid && current_fu == unsigned'(($clog2(NUM_FU))'(2))));
    assign cdb_div_fu.valid    = (all_fu[current_fu].valid && found_valid);                    
    assign cdb_div_fu.rd_paddr = all_fu[current_fu].rd_paddr;
    assign cdb_div_fu.rd_data  = all_fu[current_fu].rd_data;
    assign cdb_div_fu.use_rd   = all_fu[current_fu].use_rd;
    assign cdb_div_fu.branch_mispredict = 1'b0;
    assign cdb_div_fu.branch_target_pc = '0;

    // Assign common data bus to br FU
    assign cdb_br_fu.ready    = (ready[3] || (found_valid && current_fu == unsigned'(($clog2(NUM_FU))'(3))));
    assign cdb_br_fu.valid    = (all_fu[current_fu].valid && found_valid);                    
    assign cdb_br_fu.rd_paddr = all_fu[current_fu].rd_paddr;
    assign cdb_br_fu.rd_data  = all_fu[current_fu].rd_data;
    assign cdb_br_fu.use_rd   = all_fu[current_fu].use_rd;
    assign cdb_br_fu.branch_mispredict = all_fu[current_fu].branch_mispredict;
    assign cdb_br_fu.branch_target_pc = all_fu[current_fu].branch_target_pc;

    // Assign common data bus to mem FU
    assign cdb_mem_fu.ready    = (ready[4] || (found_valid && current_fu == unsigned'(($clog2(NUM_FU))'(4))));
    assign cdb_mem_fu.valid    = (all_fu[current_fu].valid && found_valid);                    
    assign cdb_mem_fu.rd_paddr = all_fu[current_fu].rd_paddr;
    assign cdb_mem_fu.rd_data  = all_fu[current_fu].rd_data;
    assign cdb_mem_fu.use_rd   = all_fu[current_fu].use_rd;
    assign cdb_mem_fu.branch_mispredict = 1'b0;
    assign cdb_mem_fu.branch_target_pc = '0;

   
endmodule
