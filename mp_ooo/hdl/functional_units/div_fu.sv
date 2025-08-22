module div_fu
import rv32i_types::*;
#(
    parameter   DIV_STAGES = 4
)
(

    input   logic           clk, 
    input   logic           rst,
    
    input 	div_res_fu_t    div_res_fu,
    output 	fu_res_t        div_fu_res,

    input   prf_div_fu_t    prf_div_fu,

    input 	cdb_fu_t        cdb_div_fu,
    output 	fu_cdb_t        div_fu_cdb,

    input   logic           cm_branch_mispredict 

);

    logic   [31:0]  pre_a; // Data forwarded or data from regfile
    logic   [31:0]  pre_b; // Data forwarded or data from regfile

    // Get the muxed data from either regfile or forwarded on cdb
    always_comb begin
        if (cdb_div_fu.valid && cdb_div_fu.use_rd && (cdb_div_fu.rd_paddr != '0) && (cdb_div_fu.rd_paddr == div_res_fu.rs1_paddr)) begin
	        pre_a = cdb_div_fu.rd_data;
        end else begin
	        pre_a = prf_div_fu.rs1_data;
        end
       
        if (cdb_div_fu.valid && cdb_div_fu.use_rd && (cdb_div_fu.rd_paddr != '0) && (cdb_div_fu.rd_paddr == div_res_fu.rs2_paddr)) begin
	        pre_b = cdb_div_fu.rd_data;
        end else begin
	        pre_b = prf_div_fu.rs2_data;
        end
    end // always_comb

    logic   divide_by_0;

    //logic rem_mode_in;
    logic [32:0] quotient_out; // Needed to handle divide_by_o case
    logic [32:0] remainder_out;  

    logic [32:0] a;
    logic [32:0] b;
    logic overflow; 

    assign overflow = (pre_a == 32'h80000000 && pre_b == 32'hFFFFFFFF) ? 1'b1 : 1'b0;

    localparam a_width = 33;
    localparam b_width = 33;
    localparam stall_mode = 1; // Can be stalled
    localparam rst_mode = 1; // 1 means async reset
    localparam op_iso_mode = 0; // minPower mode,default is 0, look into later
    localparam num_stages = DIV_STAGES;
    localparam tc_mode = 1'b1;
    localparam rem_mode = 1; // two's complement, not sure about this

    div_shift_t     div_fu_cdb_shift    [num_stages-1];    
    logic 	        div_en;
    logic 	        active_div;

    always_comb begin
        unique case (div_res_fu.div_ctrl_word.div_op)
            div_op_div, div_op_rem : begin
                a = {pre_a[31], pre_a};
                b = {pre_b[31], pre_b};
            end
            div_op_divu, div_op_remu : begin
                a = {1'b0, pre_a};
                b = {1'b0, pre_b};
            end
        endcase
    end

    DW_div_pipe #( // Instantiation of pipelined division IP
            a_width,
            b_width,
            tc_mode,
            rem_mode,
            num_stages,
            stall_mode,
            rst_mode,
            op_iso_mode
    ) div_pipe (
        .clk(clk),
        .rst_n(~rst || ~cm_branch_mispredict), // Active-low reset
        .en(div_en),
        .a(a),
        .b(b),
        //outputs
        .quotient(quotient_out),
        .remainder(remainder_out),
        .divide_by_0(divide_by_0)
    );

    always_ff @(posedge clk) begin
        if (rst || cm_branch_mispredict) begin
            for (integer i=0; i<num_stages-1; i++) begin
                div_fu_cdb_shift[i] <= '0;
            end
        end else if (div_en) begin
            // Shift all entries up one position
            for (integer i = num_stages-2; i > 0; i--) begin
                div_fu_cdb_shift[i] <= div_fu_cdb_shift[i-1];
            end
            // Insert new data
            div_fu_cdb_shift[0].rd_paddr <= div_res_fu.rd_paddr;
            div_fu_cdb_shift[0].rob_idx <= div_res_fu.rob_idx;
            div_fu_cdb_shift[0].valid <= div_res_fu.valid_res;
            div_fu_cdb_shift[0].div_op <= div_res_fu.div_ctrl_word.div_op;
            div_fu_cdb_shift[0].rs1_data <= pre_a;
            div_fu_cdb_shift[0].overflow <= overflow;
        end
    end

    // See if divider is actively operating
    always_comb begin
        active_div = 1'b0;
        for (integer i = 0; i < num_stages-1; i++) begin
	        if (div_fu_cdb_shift[i].valid) active_div = 1'b1;
        end
    end

    // Multiplier enable
    assign div_en = cdb_div_fu.ready & (div_res_fu.valid_res | active_div);
 
    // Assign output signals
    assign div_fu_cdb.rd_paddr  = div_fu_cdb_shift[num_stages-2].rd_paddr;
    assign div_fu_cdb.rob_idx   = div_fu_cdb_shift[num_stages-2].rob_idx;
    assign div_fu_cdb.valid     = div_fu_cdb_shift[num_stages-2].valid;
    assign div_fu_cdb.use_rd    = 1'b1;
    assign div_fu_cdb.branch_mispredict = 1'b0;
    assign div_fu_cdb.branch_target_pc  = '0;

    assign div_fu_res.valid = cdb_div_fu.ready;

    always_comb begin // One edge case regarding overflow is needed, think about this later
        if (divide_by_0) begin
            unique case (div_fu_cdb_shift[num_stages-2].div_op) 
                div_op_div: begin 
                    div_fu_cdb.rd_data = 32'hFFFF_FFFF;
                end
                div_op_divu: begin
                    div_fu_cdb.rd_data = 32'hFFFF_FFFF;
                end
                div_op_rem: begin
                    div_fu_cdb.rd_data = div_fu_cdb_shift[num_stages-2].rs1_data; 
                end
                div_op_remu: begin
                    div_fu_cdb.rd_data = div_fu_cdb_shift[num_stages-2].rs1_data; 
                end
                default: begin
                    div_fu_cdb.rd_data = '0;
                end
            endcase
        end else begin
            unique case (div_fu_cdb_shift[num_stages-2].div_op) 
                div_op_div: begin 
                     if (div_fu_cdb_shift[num_stages-2].overflow) begin
                        div_fu_cdb.rd_data = 32'h80000000;
                    end else begin
                        div_fu_cdb.rd_data = quotient_out[31:0];
                    end
                end
                div_op_divu: begin
                    div_fu_cdb.rd_data = quotient_out[31:0];
                end
                div_op_rem: begin
                    if (div_fu_cdb_shift[num_stages-2].overflow) begin
                        div_fu_cdb.rd_data = '0;
                    end else begin
                        div_fu_cdb.rd_data = remainder_out[31:0];
                    end

                end
                div_op_remu: begin
                    div_fu_cdb.rd_data = remainder_out[31:0];
                end
                default: begin
                    div_fu_cdb.rd_data = '0; // Double check, just guessing 0
                end
            endcase
        end
    end


endmodule
