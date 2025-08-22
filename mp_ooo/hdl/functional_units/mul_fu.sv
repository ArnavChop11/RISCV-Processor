module mul_fu
import rv32i_types::*;
#(
    parameter   MUL_STAGES = 4
)
(
    input   logic           clk,
    input   logic           rst,

    input   mul_res_fu_t    mul_res_fu,
    output  fu_res_t        mul_fu_res,   

    input   prf_mul_fu_t    prf_mul_fu,
    
    input   cdb_fu_t        cdb_mul_fu,
    output  fu_cdb_t        mul_fu_cdb,

    input   logic           cm_branch_mispredict    
);

    // Parameters
    localparam a_width = 32; // rs1 width
    localparam b_width = 33; // rs2 width
    localparam num_stages = MUL_STAGES; // 2 is minimum, could be increased to more stages, discuss with team
    localparam stall_mode = 1; // Can be stalled
    localparam rst_mode = 1; // 1 means async reset
    localparam op_iso_mode = 0; // minPower mode,default is 0, look into later
    
    logic   [64:0]  product; // Needs to be masked based on funct3
    logic   [31:0]  temp_mul; // Temporary variable for product
    logic           tc_in; 
    logic   [31:0]  a; // Sign Adjusted values 
    logic   [32:0]  b;
    logic   [31:0]  pre_a; // Data forwarded or data from regfile
    logic   [31:0]  pre_b; // Data forwarded or data from regfile

    mul_shift_t  mul_fu_cdb_shift [num_stages-1];
    logic 	    mul_en;
    logic 	    active_mul;

    // Get the muxed data from either regfile or forwarded on cdb
    always_comb begin
        if (cdb_mul_fu.valid && cdb_mul_fu.use_rd && (cdb_mul_fu.rd_paddr != '0) && (cdb_mul_fu.rd_paddr == mul_res_fu.rs1_paddr)) begin
	        pre_a = cdb_mul_fu.rd_data;
        end else begin
	        pre_a = prf_mul_fu.rs1_data;
        end
       
        if (cdb_mul_fu.valid && cdb_mul_fu.use_rd && (cdb_mul_fu.rd_paddr != '0) && (cdb_mul_fu.rd_paddr == mul_res_fu.rs2_paddr)) begin
	        pre_b = cdb_mul_fu.rd_data;
        end else begin
	        pre_b = prf_mul_fu.rs2_data;
        end
    end // always_comb
   
    // Cast to signed or unsigned 
    always_comb begin
        unique case (mul_res_fu.mul_ctrl_word.mul_op) 
            mul_op_mul: begin 
                a = (pre_a);
                b = {pre_b[31],pre_b};
                tc_in = 1'b1;
            end
            mul_op_mulh: begin
                a = (pre_a);
                b = {pre_b[31],pre_b};
                tc_in = 1'b1;
            end
            mul_op_mulhsu: begin 
                a = (pre_a);
                b = {1'b0,pre_b}; 
                tc_in = 1'b1;
            end
            mul_op_mulhu: begin
                a = (pre_a);
                b = {1'b0,pre_b};
                tc_in = 1'b0;
            end
            default: begin
                a = (pre_a);
                b = {pre_b[31],pre_b};
                tc_in = 1'b1;
            end
        endcase
    end

    DW_mult_pipe #( // Instantiation of pipelined multiplication IP
            a_width,
            b_width,
            num_stages,
            stall_mode,
            rst_mode,
            op_iso_mode
    ) mult_pipe (
            .clk(clk),
            .rst_n(~rst || ~cm_branch_mispredict), // Active-low reset, maybe use !rst
            .en(mul_en),
            .tc(tc_in),
            .a(a),
            .b(b),
            .product(product)
        );


    always_ff @(posedge clk) begin
        if (rst || cm_branch_mispredict) begin
            for (integer i=0; i<num_stages-1; i++) begin
                mul_fu_cdb_shift[i] <= '0;
            end
        end else if (mul_en) begin
            // Shift all entries up one position
            for (integer i = num_stages-2; i > 0; i--) begin
                mul_fu_cdb_shift[i] <= mul_fu_cdb_shift[i-1];
            end
            // Insert new data
            mul_fu_cdb_shift[0].rd_paddr <= mul_res_fu.rd_paddr;
            mul_fu_cdb_shift[0].rob_idx <= mul_res_fu.rob_idx;
            mul_fu_cdb_shift[0].valid <= mul_res_fu.valid_res;
            mul_fu_cdb_shift[0].mul_op <= mul_res_fu.mul_ctrl_word.mul_op;
       end
    end // always_ff @ (posedge clk)

    // See if multiplier is actively operating
    always_comb begin
        active_mul = 1'b0;
        for (integer i = 0; i < num_stages-1; i++) begin
	        if (mul_fu_cdb_shift[i].valid) active_mul = 1'b1;
        end
    end

    // Multiplier enable
    assign mul_en = cdb_mul_fu.ready & (mul_res_fu.valid_res | active_mul);
   
    // Assign output signals
    assign mul_fu_cdb.rd_paddr  = mul_fu_cdb_shift[num_stages-2].rd_paddr;
    assign mul_fu_cdb.rob_idx   = mul_fu_cdb_shift[num_stages-2].rob_idx;
    assign mul_fu_cdb.valid     = mul_fu_cdb_shift[num_stages-2].valid;
    assign mul_fu_cdb.use_rd    = 1'b1;
    assign mul_fu_cdb.branch_mispredict = 1'b0;
    assign mul_fu_cdb.branch_target_pc  = '0;

    assign mul_fu_res.valid = cdb_mul_fu.ready;

    always_comb begin // Double check, could be an issue since its pipelined, should act as a "black box" though
        unique case (mul_fu_cdb_shift[num_stages-2].mul_op) 
            mul_op_mul: begin 
                mul_fu_cdb.rd_data = product[31:0]; // MUL (lower 32 bits, signed x signed)
            end
            mul_op_mulh: begin
                mul_fu_cdb.rd_data = product[63:32]; // MULH (upper 32 bits, signed × signed)
            end
            mul_op_mulhsu: begin 
                mul_fu_cdb.rd_data = product[63:32]; // MULHSU (upper 32 bits, signed × unsigned)
            end
            mul_op_mulhu: begin
                mul_fu_cdb.rd_data = product[63:32]; // MULHU (upper 32 bits, unsigned × unsigned)
            end
            default: begin
                mul_fu_cdb.rd_data = '0;
            end
        endcase

    end

endmodule
