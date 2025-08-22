module div_res_station 
import rv32i_types::*;
#(
    parameter   DIV_RS_DEPTH = 3
)
(
    input   logic           clk,
    input   logic           rst,

    input   id_res_t        id_res,
    input   id_div_res_t    id_div_res,
    output  div_res_id_t    div_res_id,

    input   cdb_t           cdb,

    output  div_res_prf_t   div_res_prf,

    input   fu_res_t        div_fu_res,
    output  div_res_fu_t    div_res_fu,

    input   logic           cm_branch_mispredict   
);


    localparam INDEX_WIDTH = (DIV_RS_DEPTH > 1 ? $clog2(DIV_RS_DEPTH)-1 : 0);

    div_res_entry_t div_res_station [DIV_RS_DEPTH];

    logic   [$clog2(DIV_RS_DEPTH+1)-1:0]    free_count;
    logic 		                            will_dequeue;
    logic 		                            will_enqueue;
    logic   [INDEX_WIDTH:0]                 dequeue_index;
    logic 				    almost_full;
    logic 				    full;

    // See if another enqueue will fill the station or station is full
    assign almost_full = (free_count == unsigned'(($clog2(DIV_RS_DEPTH+1))'(1)));
    assign full        = (free_count == '0);

   
    // See if an entry will be dequeued
    always_comb begin
        will_dequeue = 1'b0;
        dequeue_index = '0;
      
        for (integer i=0; i<DIV_RS_DEPTH; i++) begin
	    // Find an index to dequeue
	        if (div_res_station[i].div_entry_valid &&  div_fu_res.valid &&
	        (div_res_station[i].rs1_ready  || ((cdb.cdb_valid && cdb.cdb_paddr == div_res_station[i].rs1_paddr) && (cdb.cdb_paddr != '0))) &&
	        (div_res_station[i].rs2_ready  || ((cdb.cdb_valid && cdb.cdb_paddr == div_res_station[i].rs2_paddr) && (cdb.cdb_paddr != '0)))) begin
	            will_dequeue = 1'b1;
	            dequeue_index = unsigned'((INDEX_WIDTH+1)'(i));
	        end
        end // for (integer i=0; i<DIV_RS_DEPTH; i++)
    end // always_comb

      
    // Keep track of number of open entries
    always_ff @(posedge clk) begin
        if (rst || cm_branch_mispredict) begin
           free_count <= unsigned'(($clog2(DIV_RS_DEPTH+1))'(DIV_RS_DEPTH));
        end else begin
	        if (((free_count != '0) && (id_div_res.div_ctrl_word.valid_inst)) && !will_dequeue) begin
	            free_count <= free_count - 1'b1;
	        end else if ((free_count != unsigned'(($clog2(DIV_RS_DEPTH+1))'(DIV_RS_DEPTH))) && will_dequeue &&
			    !id_div_res.div_ctrl_word.valid_inst) begin
	            free_count <= free_count + 1'b1;
	        end
        end
    end // always_ff @ (posedge clk)
   
    // Are we going to enqueue a place in the station
    assign will_enqueue = (((free_count != '0) || ((free_count == '0) && will_dequeue)) &&
			   id_div_res.div_ctrl_word.valid_inst && !cm_branch_mispredict);

   // Valid back to decode
    assign div_res_id.div_ready = ~((full & ~will_dequeue) | (almost_full & will_enqueue & ~will_dequeue));


    // Logic for filling reservation stations
    always_ff @(posedge clk) begin
        if (rst || cm_branch_mispredict) begin
            for (integer i=0; i<DIV_RS_DEPTH; i++) begin
                div_res_station[i] <= '0;
            end
        end else begin
            if (cdb.cdb_valid) begin
	            for (integer i=0; i<DIV_RS_DEPTH; i++) begin
                    if (div_res_station[i].div_entry_valid && ((cdb.cdb_paddr == div_res_station[i].rs1_paddr) && (cdb.cdb_paddr != '0))) div_res_station[i].rs1_ready <= 1'b1;
                    if (div_res_station[i].div_entry_valid && ((cdb.cdb_paddr == div_res_station[i].rs2_paddr) && (cdb.cdb_paddr != '0))) div_res_station[i].rs2_ready <= 1'b1;
	            end
            end

            if (will_dequeue) begin
                div_res_station[dequeue_index].div_entry_valid <= 1'b0;
                div_res_station[dequeue_index].rs1_ready       <= 1'b0;
                div_res_station[dequeue_index].rs2_ready       <= 1'b0;
	        end

            // Fill a reservation station if possible
	        if (((free_count != '0) || ((free_count == '0) && will_dequeue)) && id_div_res.div_ctrl_word.valid_inst) begin
                for (integer i=0; i<DIV_RS_DEPTH;i++) begin
                    if ((!div_res_station[i].div_entry_valid) || (will_dequeue && (dequeue_index == unsigned'((INDEX_WIDTH+1)'(i))))) begin
                        div_res_station[i].div_ctrl_word <= id_div_res.div_ctrl_word;
                        div_res_station[i].rd_paddr <= id_res.rd_paddr;
                        div_res_station[i].rs1_paddr <= id_res.rs1_paddr;
                        div_res_station[i].rs2_paddr <= id_res.rs2_paddr;
                        div_res_station[i].div_entry_valid <= 1'b1;
                        div_res_station[i].rob_idx <= id_res.rob_idx;

                        div_res_station[i].div_entry_valid <= 1'b1;
                        div_res_station[i].rs1_ready <= (id_res.rs1_ready ? 1'b1 : (cdb.cdb_valid && (cdb.cdb_paddr == id_res.rs1_paddr) ? 1'b1 : 1'b0));
                        div_res_station[i].rs2_ready <= (id_res.rs2_ready ? 1'b1 : (cdb.cdb_valid && (cdb.cdb_paddr == id_res.rs2_paddr) ? 1'b1 : 1'b0));
		                break;
                    end
                end // for (integer i=0; i<DIV_RS_DEPTH;i++)
	        end // if (((free_count != '0) || ((free_count == '0) && will_dequeue)) && id_div_res.div_ctrl_word.valid_inst)
	    end // else: !if(rst)
    end // always_ff @ (posedge clk)

    // Empty the reservation station that was selected for dequeue'ing
    always_comb begin
        div_res_fu.div_ctrl_word = div_res_station[dequeue_index].div_ctrl_word;
        div_res_fu.rd_paddr      = div_res_station[dequeue_index].rd_paddr;
        div_res_fu.rs1_paddr     = div_res_station[dequeue_index].rs1_paddr;
        div_res_fu.rs2_paddr     = div_res_station[dequeue_index].rs2_paddr;
        div_res_fu.rob_idx       = div_res_station[dequeue_index].rob_idx;
        div_res_fu.valid_res     = will_dequeue & ~cm_branch_mispredict;

        // Address to read register file
        div_res_prf.div_rs1_paddr = div_res_station[dequeue_index].rs1_paddr;
        div_res_prf.div_rs2_paddr = div_res_station[dequeue_index].rs2_paddr;
    end // always_comb
  
endmodule // div_res_station

