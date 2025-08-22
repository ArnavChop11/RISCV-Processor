module mem_fu 
import rv32i_types::*;
(
    input   logic           clk,
    input   logic           rst,

    input   logic   [31:0]  dcache_rdata,
    input   logic           dcache_resp,
    output  logic   [31:0]  dcache_addr,
    output  logic   [3:0] 	dcache_rmask,
    output  logic   [3:0] 	dcache_wmask,
    output  logic   [31:0]  dcache_wdata,
    
    input   mem_res_fu_t    mem_res_fu,
    output  fu_res_t        mem_fu_res,

    input   prf_mem_fu_t    prf_mem_fu,

    output  mem_rob_t       mem_rob,

    input   cdb_fu_t        cdb_mem_fu,
    output  fu_cdb_t        mem_fu_cdb,

    input   logic           cm_branch_mispredict
);

    logic    mem_tran_act;
   
    logic   [31:0]  mem_addr;
    logic   [31:0]  mem_data;
    logic   [3:0]   rmask;
    logic   [3:0]   wmask;
    
    assign mem_addr = prf_mem_fu.rs1_data + mem_res_fu.imm;
    assign mem_data = prf_mem_fu.rs2_data;

    assign dcache_addr  = {mem_addr[31:2], 2'b0};
    assign dcache_rmask = rmask & {4{(mem_res_fu.valid_res | mem_tran_act)}};
    assign dcache_wmask = wmask & {4{(mem_res_fu.valid_res | mem_tran_act)}};

    // Maintain if memory transaction is active
    always_ff @(posedge clk) begin
       if      (rst || cm_branch_mispredict)                mem_tran_act <= 1'b0;
       else if (dcache_resp)                                mem_tran_act <= 1'b0;
       else if (mem_res_fu.valid_res && cdb_mem_fu.ready)   mem_tran_act <= 1'b1;
    end
   
    // Read and Write Masks, Write Data
    // Could be bugs with valid res staying up and initiating another mem op
    // because rmask and wmask are non-zero : after simulating, look into how
    // it's cleared and consider adding another signal or changing how it's cleared
    always_comb begin
        unique case (mem_res_fu.mem_ctrl_word.mem_op)
            // Load Type : Read data from memory
            mem_op_lb, mem_op_lbu : begin
                dcache_wdata = mem_data;
                wmask = 4'b0;
                unique case (mem_addr[1:0])
                    2'b11 : rmask = 4'b1000;
                    2'b10 : rmask = 4'b0100;
                    2'b01 : rmask = 4'b0010;
                    2'b00 : rmask = 4'b0001;
                    default : rmask = 4'b0;
                endcase
            end
            mem_op_lh, mem_op_lhu : begin
                dcache_wdata = mem_data;
                wmask = 4'b0;
                unique case (mem_addr[1])
                    1'b1 : rmask = 4'b1100;
                    1'b0 : rmask = 4'b0011;
                    default: rmask = 4'b0;
                endcase
            end
            mem_op_lw : begin
                dcache_wdata = mem_data;
                wmask = 4'b0;
                rmask = 4'b1111;
            end
            // Store Type : Write data to memory
            mem_op_sb : begin
                dcache_wdata = {4{mem_data[7:0]}};
                rmask = 4'b0;
                unique case (mem_addr[1:0])
                    2'b11 : wmask = 4'b1000;
                    2'b10 : wmask = 4'b0100;
                    2'b01 : wmask = 4'b0010;
                    2'b00 : wmask = 4'b0001;
                    default : wmask = 4'b0;
                endcase
            end
            mem_op_sh : begin
                dcache_wdata = {2{mem_data[15:0]}};
                rmask = 4'b0;
                unique case (mem_addr[1])
                    1'b1 : wmask = 4'b1100;
                    1'b0 : wmask = 4'b0011;
                    default : wmask = 4'b0;
                endcase
            end
            mem_op_sw : begin
                dcache_wdata = mem_data;
                rmask = 4'b0;
                wmask = 4'b1111;
            end
            default : begin
                dcache_wdata = mem_data;
                rmask = 4'b0;
                wmask = 4'b0;
            end
        endcase
    end

    logic sgnext;
    assign sgnext = ((mem_res_fu.mem_ctrl_word.mem_op == mem_op_lb) ||
                    (mem_res_fu.mem_ctrl_word.mem_op == mem_op_lh) ||
                    (mem_res_fu.mem_ctrl_word.mem_op == mem_op_lw));

    // Read data 
    always_comb begin
        if (sgnext) begin
            unique case (dcache_rmask)
                4'b0001 : mem_fu_cdb.rd_data = {{24{dcache_rdata[7]}}, dcache_rdata[7:0]};
                4'b0010 : mem_fu_cdb.rd_data = {{24{dcache_rdata[15]}}, dcache_rdata[15:8]};
                4'b0100 : mem_fu_cdb.rd_data = {{24{dcache_rdata[23]}}, dcache_rdata[23:16]};
                4'b1000 : mem_fu_cdb.rd_data = {{24{dcache_rdata[31]}}, dcache_rdata[31:24]};
                4'b0011 : mem_fu_cdb.rd_data = {{16{dcache_rdata[15]}}, dcache_rdata[15:0]};
                4'b1100 : mem_fu_cdb.rd_data = {{16{dcache_rdata[31]}}, dcache_rdata[31:16]};
                default : mem_fu_cdb.rd_data = dcache_rdata;
            endcase
        end else begin
            unique case (dcache_rmask)
                4'b0001 : mem_fu_cdb.rd_data = {24'b0, dcache_rdata[7:0]};
                4'b0010 : mem_fu_cdb.rd_data = {24'b0, dcache_rdata[15:8]};
                4'b0100 : mem_fu_cdb.rd_data = {24'b0, dcache_rdata[23:16]};
                4'b1000 : mem_fu_cdb.rd_data = {24'b0, dcache_rdata[31:24]};
                4'b0011 : mem_fu_cdb.rd_data = {16'b0, dcache_rdata[15:0]};
                4'b1100 : mem_fu_cdb.rd_data = {16'b0, dcache_rdata[31:16]};
                default : mem_fu_cdb.rd_data = dcache_rdata;
            endcase
        end
    end

    // CDB signals
    assign mem_fu_cdb.rd_paddr  = mem_res_fu.rd_paddr;
    assign mem_fu_cdb.rob_idx   = mem_res_fu.rob_idx;
    assign mem_fu_cdb.use_rd    = ~mem_res_fu.mem_ctrl_word.mem_op[3];
    assign mem_fu_cdb.valid     = dcache_resp;
    assign mem_fu_cdb.branch_mispredict = 1'b0;
    assign mem_fu_cdb.branch_target_pc  = '0;

    // Reservation Station signals
    assign mem_fu_res.valid = dcache_resp;

    // Monitor signals
    assign mem_rob.mem_addr     = dcache_addr;
    assign mem_rob.mem_rmask    = dcache_rmask;
    assign mem_rob.mem_wmask    = dcache_wmask;
    assign mem_rob.mem_rdata    = dcache_rdata;
    assign mem_rob.mem_wdata    = dcache_wdata;
    assign mem_rob.rob_idx      = mem_res_fu.rob_idx;
    assign mem_rob.valid        = dcache_resp;

endmodule
