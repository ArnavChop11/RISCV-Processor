module br_res_station 
import rv32i_types::*;
#(
    parameter   BR_RS_DEPTH = 3
)
(
    input   logic           clk,
    input   logic           rst,

    input   id_res_t        id_res,
    input   id_br_res_t     id_br_res,
    output  br_res_id_t     br_res_id,

    input   cdb_t           cdb,

    output  br_res_prf_t    br_res_prf,

    input   fu_res_t        br_fu_res,
    output  br_res_fu_t     br_res_fu,
    
    // For branch prediction
    input  logic           cm_branch_mispredict
);


    localparam INDEX_WIDTH = (BR_RS_DEPTH > 1 ? $clog2(BR_RS_DEPTH)-1 : 0);

    br_res_entry_t br_res_station [BR_RS_DEPTH];

    logic   [$clog2(BR_RS_DEPTH+1)-1:0]     free_count;
    logic 		                            will_dequeue;
    logic                                   will_enqueue;
    logic   [INDEX_WIDTH:0]                 dequeue_index;
    logic 				                    almost_full;
    logic 				                    full;

    // See if another enqueue will fill the station or station is full
    assign almost_full = (free_count == unsigned'(($clog2(BR_RS_DEPTH+1))'(1)));
    assign full        = (free_count == '0);
   
    // See if an entry will be dequeued
    always_comb begin
        will_dequeue = 1'b0;
        dequeue_index = '0;
      
        for (integer i=0; i<BR_RS_DEPTH; i++) begin
            // Find an index to dequeue
            // valid, fu is available, and rs1/rs2 are ready
            if (br_res_station[i].br_entry_valid && br_fu_res.valid &&
            ((!(br_res_station[i].rs1_used) ||
            br_res_station[i].rs1_ready  ||
            (cdb.cdb_valid && (cdb.cdb_paddr == br_res_station[i].rs1_paddr) && (cdb.cdb_paddr != '0))) &&
            (!(br_res_station[i].rs2_used) ||
            br_res_station[i].rs2_ready  ||
            (cdb.cdb_valid && (cdb.cdb_paddr == br_res_station[i].rs2_paddr) && (cdb.cdb_paddr != '0))))) begin
                will_dequeue = 1'b1;
                dequeue_index = unsigned'((INDEX_WIDTH+1)'(i));
            end
        end
    end
  
    // Are we going to enqueue a place in the station
    assign will_enqueue = (((free_count != '0) || ((free_count == '0) && will_dequeue)) && 
			   id_br_res.br_ctrl_word.valid_inst && !cm_branch_mispredict);
   
    // Valid back to decode
    assign br_res_id.br_ready = ~((full & ~will_dequeue) | (almost_full & will_enqueue & ~will_dequeue));

    // Keep track of number of open entries
    always_ff @(posedge clk) begin
        if (rst || cm_branch_mispredict) begin
           free_count <= unsigned'(($clog2(BR_RS_DEPTH+1))'(BR_RS_DEPTH));
        end else begin
            if (((free_count != '0) && (id_br_res.br_ctrl_word.valid_inst)) && !will_dequeue) begin
                free_count <= free_count - 1'b1;
            end else if ((free_count != unsigned'(($clog2(BR_RS_DEPTH+1))'(BR_RS_DEPTH))) && will_dequeue &&
                !id_br_res.br_ctrl_word.valid_inst) begin
                free_count <= free_count + 1'b1;
            end
        end
    end

    // Logic for filling reservation stations
    always_ff @(posedge clk) begin
        if (rst || cm_branch_mispredict) begin
            for (integer i=0; i<BR_RS_DEPTH; i++) begin
                br_res_station[i] <= '0;
            end
        end
        else begin
            if (cdb.cdb_valid) begin
                for (integer i=0; i<BR_RS_DEPTH; i++) begin
                    if (br_res_station[i].br_entry_valid && ((cdb.cdb_paddr == br_res_station[i].rs1_paddr) && (cdb.cdb_paddr != '0))) 
                        br_res_station[i].rs1_ready <= 1'b1;
                    if (br_res_station[i].br_entry_valid && ((cdb.cdb_paddr == br_res_station[i].rs2_paddr) && (cdb.cdb_paddr != '0))) 
                        br_res_station[i].rs2_ready <= 1'b1;
                end
            end
            
            if (will_dequeue) begin
                br_res_station[dequeue_index].br_entry_valid <= 1'b0;
                br_res_station[dequeue_index].rs1_ready <= 1'b0;
                br_res_station[dequeue_index].rs2_ready <= 1'b0;
            end
            
            // Fill a reservation station if possible
            if (((free_count != '0) || ((free_count == '0) && will_dequeue)) && id_br_res.br_ctrl_word.valid_inst) begin
           
                for (integer i=0; i<BR_RS_DEPTH; i++) begin
                    if ((!br_res_station[i].br_entry_valid) || (will_dequeue && (dequeue_index == unsigned'((INDEX_WIDTH+1)'(i))))) begin
                        br_res_station[i].pc <= id_br_res.pc;
                        br_res_station[i].br_ctrl_word <= id_br_res.br_ctrl_word;
                        br_res_station[i].imm <= id_br_res.imm;
                        br_res_station[i].rd_paddr <= id_res.rd_paddr;
                        br_res_station[i].rs1_paddr <= id_res.rs1_paddr;
                        br_res_station[i].rs1_used <= id_br_res.rs1_used;
                        br_res_station[i].rs2_paddr <= id_res.rs2_paddr;
                        br_res_station[i].rs2_used <= id_br_res.rs2_used;
                        br_res_station[i].rd_used <= id_br_res.rd_used;
                        br_res_station[i].br_entry_valid <= 1'b1;
                        br_res_station[i].rob_idx <= id_res.rob_idx;

                        br_res_station[i].predict_taken <= id_br_res.predict_taken;
                        br_res_station[i].predicted_target <= id_br_res.predicted_target;

                        br_res_station[i].br_entry_valid <= 1'b1;
                        br_res_station[i].rs1_ready <= (id_res.rs1_ready ? 1'b1 : (cdb.cdb_valid && (cdb.cdb_paddr == id_res.rs1_paddr) ? 1'b1 : 1'b0));
                        br_res_station[i].rs2_ready <= (id_res.rs2_ready ? 1'b1 : (cdb.cdb_valid && (cdb.cdb_paddr == id_res.rs2_paddr) ? 1'b1 : 1'b0));
                        break;
                    end
                end
            end
        end
    end

    // Empty the reservation station that was selected for dequeue'ing
    always_comb begin
        br_res_fu.pc                = br_res_station[dequeue_index].pc;
        br_res_fu.br_ctrl_word      = br_res_station[dequeue_index].br_ctrl_word;
        br_res_fu.imm               = br_res_station[dequeue_index].imm;
        br_res_fu.rd_paddr          = br_res_station[dequeue_index].rd_paddr;
        br_res_fu.rs1_paddr         = br_res_station[dequeue_index].rs1_paddr;
        br_res_fu.rs2_paddr         = br_res_station[dequeue_index].rs2_paddr;
        br_res_fu.rob_idx           = br_res_station[dequeue_index].rob_idx;
        br_res_fu.valid_res         = will_dequeue & ~cm_branch_mispredict;
        br_res_fu.predict_taken     = br_res_station[dequeue_index].predict_taken;
        br_res_fu.predicted_target  = br_res_station[dequeue_index].predicted_target;
        br_res_fu.rs1_used          = br_res_station[dequeue_index].rs1_used;
        br_res_fu.rs2_used          = br_res_station[dequeue_index].rs2_used;
        br_res_fu.rd_used           = br_res_station[dequeue_index].rd_used;

        // Address to read register file
        br_res_prf.br_rs1_paddr     = br_res_station[dequeue_index].rs1_paddr;
        br_res_prf.br_rs2_paddr     = br_res_station[dequeue_index].rs2_paddr;
    end
  
endmodule // br_res_station
