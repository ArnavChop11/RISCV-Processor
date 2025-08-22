module rob 
import rv32i_types::*;
#(
    parameter NUM_PHYS_REGS = 64,
    parameter ROB_DEPTH = 16
)
(
    input   logic           clk,
    input   logic           rst,

    input   cdb_t           cdb,

    input   rat_rob_t       rat_rob,

    input   id_rob_t        id_rob,
    output  rob_id_t        rob_id,

    output  rob_mem_res_t   rob_mem_res,

    input   mem_rob_t       mem_rob,

    output  rob_cm_t        rob_cm,

    input   logic           cm_branch_mispredict

);
    
    rob_entry_t rob [ROB_DEPTH];

    // Store branch misprediction information
    logic [ROB_DEPTH-1:0] branch_mispredict_flags;
    logic [31:0] branch_target_pcs [ROB_DEPTH];

    // Head and tail pointers
    logic [$clog2(ROB_DEPTH)-1:0] head;
    logic [$clog2(ROB_DEPTH)-1:0] tail;
    
    // Count of valid entries
    logic [$clog2(ROB_DEPTH):0] count;
    logic   head_changed;
    logic   tail_changed;
    logic rob_empty;

    // Determine full/empty status
    assign rob_id.rob_full = ((count == unsigned'(($clog2(ROB_DEPTH)+1)'(ROB_DEPTH))) ||
			      (!head_changed && tail_changed && (count == (unsigned'(($clog2(ROB_DEPTH)+1)'(ROB_DEPTH)))-1'b1)));
    assign rob_empty = (count == 0);
    
    assign rob_id.rob_idx = tail;

    logic   [63:0]  order;
    
    // Update head and tail pointers
    always_ff @(posedge clk) begin
        if (rst) begin
            head <= '0;
            tail <= '0;
            count <= '0;
            rob_cm <= '0;
            order <= 64'b0;
            head_changed <= 1'b0;
            tail_changed <= 1'b0;
            
            for (integer i = 0; i < ROB_DEPTH; i++) begin
                rob[i] <= '0; 
                branch_mispredict_flags[i] <= 1'b0;
                branch_target_pcs[i] <= '0;
            end
        end else begin
            // From CDB
            if (cdb.cdb_valid) begin
                if (rob[cdb.cdb_rob_idx].rob_entry_valid &&
                ((rob[cdb.cdb_rob_idx].rd_paddr == cdb.cdb_paddr) || !cdb.cdb_use_rd)) begin
                rob[cdb.cdb_rob_idx].complete <= 1'b1;
                    // Store branch misprediction information
                    if (cdb.cdb_branch_mispredict) begin
                        branch_mispredict_flags[cdb.cdb_rob_idx] <= 1'b1;
                    end
                    branch_target_pcs[cdb.cdb_rob_idx] <= cdb.cdb_branch_target_pc;
                end  
            end

            // Update the ROB based on decode for monitor signals and mem inst
            if (id_rob.valid) begin
                rob[id_rob.rob_idx].inst        <= id_rob.inst;
                rob[id_rob.rob_idx].pc          <= id_rob.pc;
                rob[id_rob.rob_idx].rs1_addr    <= id_rob.rs1_addr;
                rob[id_rob.rob_idx].rs2_addr    <= id_rob.rs2_addr;
                rob[id_rob.rob_idx].rs1_paddr   <= id_rob.rs1_paddr;
                rob[id_rob.rob_idx].rs2_paddr   <= id_rob.rs2_paddr;
                rob[id_rob.rob_idx].is_mem_inst <= id_rob.is_mem_inst;
                rob[id_rob.rob_idx].is_br_inst  <= id_rob.is_br_inst;
            end

            // Update the ROB based on memory for monitor signals
            if (mem_rob.valid) begin
                rob[mem_rob.rob_idx].mem_addr   <= mem_rob.mem_addr;
                rob[mem_rob.rob_idx].mem_rmask  <= mem_rob.mem_rmask;
                rob[mem_rob.rob_idx].mem_wmask  <= mem_rob.mem_wmask;
                rob[mem_rob.rob_idx].mem_rdata  <= mem_rob.mem_rdata;
                rob[mem_rob.rob_idx].mem_wdata  <= mem_rob.mem_wdata;
            end

            // Commit
            if ((rob[head].complete) && !(cm_branch_mispredict)) begin
                // Set committed signals for commit stage
                rob_cm.do_commit            <= rob[head].rob_entry_valid && rob[head].complete;
                rob_cm.use_rd_committed     <= rob[head].use_rd;
                rob_cm.rd_paddr_committed   <= rob[head].rd_paddr;
                rob_cm.rd_addr_committed    <= rob[head].rd_addr;
                // Pass branch mispredict signals
                rob_cm.branch_mispredict <= branch_mispredict_flags[head];
                rob_cm.branch_target_pc  <= branch_target_pcs[head];
                rob_cm.is_br_inst        <= rob[head].is_br_inst;
                // Set monitor signals
                rob_cm.order        <= order;
                rob_cm.inst         <= rob[head].inst;
                rob_cm.pc           <= rob[head].pc;
                rob_cm.rs1_addr     <= rob[head].rs1_addr;
                rob_cm.rs2_addr     <= rob[head].rs2_addr;
                rob_cm.rs1_paddr    <= rob[head].rs1_paddr;
                rob_cm.rs2_paddr    <= rob[head].rs2_paddr;
                rob_cm.mem_addr     <= rob[head].mem_addr;
                rob_cm.mem_rmask    <= rob[head].mem_rmask;
                rob_cm.mem_wmask    <= rob[head].mem_wmask;
                rob_cm.mem_rdata    <= rob[head].mem_rdata;
                rob_cm.mem_wdata    <= rob[head].mem_wdata;        
                // Clear committed entry at head
                rob[head].rob_entry_valid   <= 1'b0;
                rob[head].complete          <= 1'b0;
                rob[head].mem_addr          <= '0;
                rob[head].mem_rmask         <= '0;
                rob[head].mem_wmask         <= '0;
                rob[head].mem_rdata         <= '0;
                rob[head].mem_wdata         <= '0;

                branch_mispredict_flags[head] <= 1'b0;
                // Change the head
                head <= (head == unsigned'(($clog2(ROB_DEPTH))'(ROB_DEPTH-1))) ? '0 : head + 1'b1;
                head_changed <= 1'b1;
                
                order <= order + 'd1;

            end else if (cm_branch_mispredict) begin
               // Flush ROB on branch misprediction
                head <= '0;
                tail <= '0;
                count <= '0;
                head_changed <= 1'b0;
                tail_changed <= 1'b0;
                rob_cm.branch_mispredict <= 1'b0;

                for (integer i = 0; i < ROB_DEPTH; i++) begin
                    rob[i].rob_entry_valid  <= 1'b0;
                    rob[i].complete         <= 1'b0;
                    branch_mispredict_flags[i] <= 1'b0;
                end
 	        rob_cm.do_commit <= 1'b0;	   
            end else begin
                head_changed <= 1'b0;
                rob_cm.do_commit <= 1'b0;
            end
            // Allocation
            if (rat_rob.rat_entry_valid && !rob_id.rob_full && !cm_branch_mispredict) begin
                tail <= (tail == unsigned'(($clog2(ROB_DEPTH))'(ROB_DEPTH-1))) ? '0 : tail + 1'b1;
                tail_changed <= 1'b1;
                
                // Add new entry at tail
                rob[tail].rd_paddr          <= rat_rob.rd_paddr;
                rob[tail].rd_addr           <= rat_rob.rd_addr;
                rob[tail].use_rd            <= rat_rob.use_rd;
                rob[tail].complete         <= 1'b0;
                rob[tail].rob_entry_valid   <= 1'b1;
            end else tail_changed <= 1'b0;

            // Change counter
            if (head_changed && !tail_changed && !cm_branch_mispredict) count <= count - unsigned'(($clog2(ROB_DEPTH)+1)'(1));
            else if (!head_changed && tail_changed & !cm_branch_mispredict) count <= count + unsigned'(($clog2(ROB_DEPTH)+1)'(1));
        end
    end // always_ff @ (posedge clk)


    always_comb begin
        if (rob[head].rob_entry_valid) rob_mem_res.is_mem_inst = rob[head].is_mem_inst;
        else                           rob_mem_res.is_mem_inst = 1'b0;

        rob_mem_res.head = head;
    end
   

endmodule
