module alu_res_station 
import rv32i_types::*;
#(
    parameter   ALU_RS_DEPTH = 3
)
(
    input   logic           clk,
    input   logic           rst,

    input   id_res_t        id_res,
    input   id_alu_res_t    id_alu_res,
    output  alu_res_id_t    alu_res_id,

    input   cdb_t           cdb,

    output  alu_res_prf_t   alu_res_prf,

    input   fu_res_t        alu_fu_res,
    output  alu_res_fu_t    alu_res_fu,

    input   logic           cm_branch_mispredict    
);


    localparam INDEX_WIDTH = (ALU_RS_DEPTH > 1 ? $clog2(ALU_RS_DEPTH)-1 : 0);

    alu_res_entry_t alu_res_station [ALU_RS_DEPTH];

    logic   [$clog2(ALU_RS_DEPTH+1)-1:0]    free_count;
    logic 		                            will_dequeue;
    logic 		                            will_enqueue;
    logic   [INDEX_WIDTH:0]                 dequeue_index;
    logic 				    almost_full;
    logic 				    full;

    // See if another enqueue will fill the station or station is full
    assign almost_full = (free_count == unsigned'(($clog2(ALU_RS_DEPTH+1))'(1)));
    assign full        = (free_count == '0);
   
    // See if an entry will be dequeued
    always_comb begin
        will_dequeue = 1'b0;
        dequeue_index = '0;
      
        for (integer i=0; i<ALU_RS_DEPTH; i++) begin
	    // Find an index to dequeue
	        if (alu_res_station[i].alu_entry_valid &&  alu_fu_res.valid &&
	        ((!(alu_res_station[i].rs1_used) ||
	        alu_res_station[i].rs1_ready  ||
	        (cdb.cdb_valid && (cdb.cdb_paddr == alu_res_station[i].rs1_paddr) && (cdb.cdb_paddr != '0))) &&
	        (!(alu_res_station[i].rs2_used) ||
	        alu_res_station[i].rs2_ready  ||
	        (cdb.cdb_valid && (cdb.cdb_paddr == alu_res_station[i].rs2_paddr) && (cdb.cdb_paddr != '0))))) begin
	            will_dequeue = 1'b1;
	            dequeue_index = unsigned'((INDEX_WIDTH+1)'(i));
	        end
        end // for (integer i=0; i<ALU_RS_DEPTH; i++)
    end // always_comb

      
    // Keep track of number of open entries
    always_ff @(posedge clk) begin
        if (rst || cm_branch_mispredict) begin
           free_count <= unsigned'(($clog2(ALU_RS_DEPTH+1))'(ALU_RS_DEPTH));
        end else begin
	        if (((free_count != '0) && (id_alu_res.alu_ctrl_word.valid_inst)) && !will_dequeue) begin
	            free_count <= free_count - 1'b1;
	        end else if ((free_count != unsigned'(($clog2(ALU_RS_DEPTH+1))'(ALU_RS_DEPTH))) && will_dequeue &&
			    !id_alu_res.alu_ctrl_word.valid_inst) begin
	            free_count <= free_count + 1'b1;
	        end
        end
    end // always_ff @ (posedge clk)
   

    // Are we going to enqueue a place in the station
    assign will_enqueue = (((free_count != '0) || ((free_count == '0) && will_dequeue)) &&
			   id_alu_res.alu_ctrl_word.valid_inst && !cm_branch_mispredict);
   
    // Valid back to decode
    assign alu_res_id.alu_ready = ~((full & ~will_dequeue) | (almost_full & will_enqueue & ~will_dequeue));

    // Logic for filling reservation stations
    always_ff @(posedge clk) begin
        if (rst || cm_branch_mispredict) begin
            for (integer i=0; i<ALU_RS_DEPTH; i++) begin
                alu_res_station[i] <= '0;
            end
        end
        else begin
            if (cdb.cdb_valid) begin
	            for (integer i=0; i<ALU_RS_DEPTH; i++) begin
                    if (alu_res_station[i].alu_entry_valid && ((cdb.cdb_paddr == alu_res_station[i].rs1_paddr) && (cdb.cdb_paddr != '0))) alu_res_station[i].rs1_ready <= 1'b1;
                    if (alu_res_station[i].alu_entry_valid && ((cdb.cdb_paddr == alu_res_station[i].rs2_paddr) && (cdb.cdb_paddr != '0))) alu_res_station[i].rs2_ready <= 1'b1;
	            end
            end
            
            if (will_dequeue) begin
                alu_res_station[dequeue_index].alu_entry_valid <= 1'b0;
                alu_res_station[dequeue_index].rs1_ready       <= 1'b0;
                alu_res_station[dequeue_index].rs2_ready       <= 1'b0;
	        end

            // Fill a reservation station if possible
	        if (((free_count != '0) || ((free_count == '0) && will_dequeue)) && id_alu_res.alu_ctrl_word.valid_inst) begin
	       
                for (integer i=0; i<ALU_RS_DEPTH;i++) begin
                    if ((!alu_res_station[i].alu_entry_valid) || (will_dequeue && (dequeue_index == unsigned'((INDEX_WIDTH+1)'(i))))) begin
                        alu_res_station[i].pc <= id_alu_res.pc;
                        alu_res_station[i].alu_ctrl_word <= id_alu_res.alu_ctrl_word;
                        alu_res_station[i].imm <= id_alu_res.imm;
                        alu_res_station[i].rd_paddr <= id_res.rd_paddr;
                        alu_res_station[i].rs1_paddr <= id_res.rs1_paddr;
                        alu_res_station[i].rs1_used <= id_alu_res.rs1_used;
                        alu_res_station[i].rs2_paddr <= id_res.rs2_paddr;
                        alu_res_station[i].rs2_used <= id_alu_res.rs2_used;
                        alu_res_station[i].alu_entry_valid <= 1'b1;
                        alu_res_station[i].rob_idx <= id_res.rob_idx;

                        alu_res_station[i].alu_entry_valid <= 1'b1;
                        alu_res_station[i].rs1_ready <= (id_res.rs1_ready ? 1'b1 : (cdb.cdb_valid && (cdb.cdb_paddr == id_res.rs1_paddr) ? 1'b1 : 1'b0));
                        alu_res_station[i].rs2_ready <= (id_res.rs2_ready ? 1'b1 : (cdb.cdb_valid && (cdb.cdb_paddr == id_res.rs2_paddr) ? 1'b1 : 1'b0));
		                break;
                    end
                end // for (integer i=0; i<ALU_RS_DEPTH;i++)
	        end // if (((free_count != '0) || ((free_count == '0) && will_dequeue)) && id_alu_res.alu_ctrl_word.valid_inst)
	    end // else: !if(rst)
    end // always_ff @ (posedge clk)

    // Empty the reservation station that was selected for dequeue'ing
    always_comb begin
        alu_res_fu.pc            = alu_res_station[dequeue_index].pc;
        alu_res_fu.alu_ctrl_word = alu_res_station[dequeue_index].alu_ctrl_word;
        alu_res_fu.imm           = alu_res_station[dequeue_index].imm;
        alu_res_fu.rd_paddr      = alu_res_station[dequeue_index].rd_paddr;
        alu_res_fu.rs1_paddr     = alu_res_station[dequeue_index].rs1_paddr;
        alu_res_fu.rs2_paddr     = alu_res_station[dequeue_index].rs2_paddr;
        alu_res_fu.rob_idx       = alu_res_station[dequeue_index].rob_idx;
        alu_res_fu.valid_res     = will_dequeue & ~cm_branch_mispredict;

        // Address to read register file
        alu_res_prf.alu_rs1_paddr = alu_res_station[dequeue_index].rs1_paddr;
        alu_res_prf.alu_rs2_paddr = alu_res_station[dequeue_index].rs2_paddr;
    end // always_comb
  
endmodule // alu_res_station

