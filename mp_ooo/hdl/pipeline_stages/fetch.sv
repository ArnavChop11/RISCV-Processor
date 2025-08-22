module if_stage
import rv32i_types::*;
#(
    parameter FIFO_DEPTH = 16
)
(
   input    logic 	        clk,
   input    logic 	        rst,

   input    logic 	        icache_resp,
   input    logic   [31:0]  icache_rdata,

   output   logic   [31:0]  icache_addr,
   output   logic   [3:0]   icache_rmask,

   input    id_if_t         id_if,
   output   if_id_t         if_id,

   input    logic           cm_branch_mispredict,
   input    logic   [31:0]  cm_branch_pc     
);

    // Assign internal variable to structure to decode
    logic [31:0] inst;
    logic [31:0] pc_fetched;
    logic        if_empty, if_full;
    logic        valid_ifetch;

    assign if_id.inst         = inst;
    assign if_id.pc           = pc_fetched;
    assign if_id.fifo_empty   = if_empty;

    // Signals for cache and fifo control
    logic fifo_wants_req;
    logic icache_req;
    logic icache_req_error;

    // During a branch make sure any outstanding requests have finished before servicing
    logic  wait_br_on_active_req;
    logic [31:0] cm_branch_pc_hld;
    
    always_ff @(posedge clk) begin
       if      (rst)                                                wait_br_on_active_req <= 1'b0;
       else if (cm_branch_mispredict && icache_req && !icache_resp) wait_br_on_active_req <= 1'b1;
       else if (icache_resp)                                        wait_br_on_active_req <= 1'b0;
    end

    always_ff @(posedge clk) begin
       if      (rst)                  cm_branch_pc_hld <= '0;
       else if (cm_branch_mispredict) cm_branch_pc_hld <= cm_branch_pc;
    end
   

    // assign signals
    assign valid_ifetch     = icache_resp && ~wait_br_on_active_req;
    assign fifo_wants_req   = (if_empty | ~if_full);
    assign icache_req       = fifo_wants_req & ~rst;
    assign icache_req_error = if_full & valid_ifetch;

    // Branch prediction signals
    logic is_branch, is_jal, is_jalr;
    logic [31:0] branch_target, jal_target, jalr_target;
    logic [31:0] predicted_pc;
    logic predict_taken;

    always_comb begin
        is_branch = 1'b0;
        is_jal    = 1'b0;
        is_jalr   = 1'b0;
        if (valid_ifetch) begin
            case (rv32i_opcode'(icache_rdata[6:0]))
                op_b_br : is_branch = 1'b1; // B-type
                op_b_jal : is_jal    = 1'b1; // JAL
                op_b_jalr : is_jalr   = 1'b1; // JALR
                default: ;
            endcase
        end
    end

    // Register the PC
    logic [31:0] pc;

    logic [31:0] b_imm;
    logic [31:0] j_imm; // JAL
    // Calculate target address for branch/jump instructions
    always_comb begin
        
        b_imm = {{19{icache_rdata[31]}}, icache_rdata[31], icache_rdata[7], icache_rdata[30:25], icache_rdata[11:8], 1'b0};
        j_imm = {{11{icache_rdata[31]}}, icache_rdata[31], icache_rdata[19:12], icache_rdata[20], icache_rdata[30:21], 1'b0};

        // logic [31:0] i_imm; // JALR
        // i_imm = {{20{icache_rdata[31]}}, icache_rdata[31:20]};

        branch_target = pc + b_imm;
        jal_target    = pc + j_imm;
        jalr_target   = pc + 'd4; // Need to calculate target address at execute (placeholder)
    end

    // Determine the predicted next PC
    always_comb begin
        predicted_pc = pc + 'd4;
        predict_taken = 1'b0;

        if (is_branch) begin
            predicted_pc = branch_target;
            predict_taken = 1'b1;
        end
        else if (is_jal) begin
            predicted_pc = jal_target;
            predict_taken = 1'b1;
        end
    end
    
    logic immediate_br_ld, delayed_br_ld;                                                         
    assign immediate_br_ld = (cm_branch_mispredict & ((icache_req & icache_resp) | ~icache_req));
    assign delayed_br_ld   = (wait_br_on_active_req & icache_resp);

    always_ff @(posedge clk) begin
        if      (rst)             pc <= 32'haaaaa000;
        else if (immediate_br_ld) pc <= cm_branch_pc;
        else if (delayed_br_ld)   pc <= cm_branch_pc_hld;
        else if (icache_resp)     pc <= predict_taken ? predicted_pc : icache_addr + 'd4;
    end
   
    always_comb begin
        // determine what the next possible PC is
        // Branch, or next instruction (pc + 4)
        icache_addr = pc;

        // if memory is responding, all the bytes in instruction memory should be read
        if (icache_req) icache_rmask = 4'b1111;
        else            icache_rmask = 4'b0000;
    end // always_comb

    // Register the request address (i.e. the PC being requested)
    logic [31:0] req_addr;
    
    always_ff @(posedge clk) begin
        if      (rst)        req_addr <= 32'haaaaa000;
        else if (icache_req) req_addr <= icache_addr;
    end

    // Number of Fifo Entries
    logic   [$clog2(FIFO_DEPTH):0]  num_of_entries;
    logic   [30:0]                  fifo_hold;

    fifo #(128, FIFO_DEPTH) instruction_fifo(
        .clk(clk),
        .rst(rst | cm_branch_mispredict),
        .enqueue(valid_ifetch),
        .dequeue(id_if.read_inst),
        .data_in({icache_rdata, pc, predicted_pc, predict_taken, 31'b0}), // 32, 32, 32, 1
        .data_out({inst, pc_fetched, if_id.predicted_target, if_id.predict_taken, fifo_hold}),
        .full(if_full),
        .empty(if_empty),
        .count(num_of_entries)
    );
   

    // Debug Info
    //opcode_debug_t fetch_opcode;
    
    //debug_opcode debug_opcode_i (
        //.instr(icache_rdata),
        //.dbg_opcode(fetch_opcode)
    //); 

endmodule : if_stage
