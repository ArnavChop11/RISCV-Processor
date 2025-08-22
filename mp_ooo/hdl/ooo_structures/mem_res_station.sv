module mem_res_station 
import rv32i_types::*;
#(
    parameter   MEM_RS_DEPTH = 5
)
(
    input   logic           clk,
    input   logic           rst,

    input   id_res_t        id_res,
    input   id_mem_res_t    id_mem_res,
    output  mem_res_id_t    mem_res_id,

    input   rob_mem_res_t   rob_mem_res,

    output  mem_res_prf_t   mem_res_prf,

    input   fu_res_t        mem_fu_res,
    output  mem_res_fu_t    mem_res_fu,

    input   logic           cm_branch_mispredict
);

   localparam INDEX_WIDTH = (MEM_RS_DEPTH > 1 ? $clog2(MEM_RS_DEPTH)-1 : 0);

   mem_res_entry_t incoming_entry, outgoing_entry;

   logic   mem_res_full, mem_res_empty, mem_res_almost_full;

   logic   [INDEX_WIDTH+1:0]    num_of_entries;

   logic enqueue, dequeue;
   
    assign incoming_entry.mem_ctrl_word = id_mem_res.mem_ctrl_word;
    assign incoming_entry.imm           = id_mem_res.imm;
    assign incoming_entry.rd_paddr      = id_res.rd_paddr;
    assign incoming_entry.rs1_paddr     = id_res.rs1_paddr;
    assign incoming_entry.rs2_paddr     = id_res.rs2_paddr;
    assign incoming_entry.rs2_used      = id_mem_res.rs2_used;
    assign incoming_entry.rob_idx       = id_res.rob_idx;   

    // Valid back to decode
    assign mem_res_id.mem_ready = ~((mem_res_full & ~dequeue) | (mem_res_almost_full & enqueue & ~dequeue));

    // Info sent to the functional unit
    assign mem_res_fu.mem_ctrl_word = outgoing_entry.mem_ctrl_word;
    assign mem_res_fu.imm           = outgoing_entry.imm;
    assign mem_res_fu.rd_paddr      = outgoing_entry.rd_paddr;
    assign mem_res_fu.rs1_paddr     = outgoing_entry.rs1_paddr;
    assign mem_res_fu.rs2_paddr     = outgoing_entry.rs2_paddr;
    assign mem_res_fu.rob_idx       = outgoing_entry.rob_idx;
    assign mem_res_fu.valid_res     = (rob_mem_res.is_mem_inst && !mem_res_empty && !cm_branch_mispredict &&
				       (outgoing_entry.rob_idx == rob_mem_res.head));

    // Address to read register file
    assign mem_res_prf.mem_rs1_paddr = outgoing_entry.rs1_paddr;
    assign mem_res_prf.mem_rs2_paddr = outgoing_entry.rs2_paddr;

    assign enqueue = (id_mem_res.mem_ctrl_word.valid_inst && (!mem_res_full || (mem_res_full && dequeue)) && !cm_branch_mispredict);
    assign dequeue = (rob_mem_res.is_mem_inst && mem_fu_res.valid && !cm_branch_mispredict && (outgoing_entry.rob_idx == rob_mem_res.head));
   
    
    fifo_anydepth #($bits(mem_res_entry_t), MEM_RS_DEPTH) mem_res_station(
        .clk(clk),
        .rst(rst | cm_branch_mispredict),
        .enqueue(enqueue),
        .dequeue(dequeue),
        .data_in(incoming_entry),
        .data_out(outgoing_entry),
        .full(mem_res_full),
        .empty(mem_res_empty),
        .almost_full(mem_res_almost_full),
        .count(num_of_entries)
    );
  
endmodule // mem_res_station
