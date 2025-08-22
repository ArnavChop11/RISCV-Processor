module alu_res_station_tb;
    timeunit 1ps;
    timeprecision 1ps;

    // Clock generation
    int clock_half_period_ps = 5000; // 10ns clock period

    bit clk;
    bit rst;

    // Clock generation
    always #(clock_half_period_ps) clk = ~clk;

    // FIFO parameters
    parameter ALU_RS_DEPTH = 3;

    // Import types
    import rv32i_types::*;

    // Interface signals
    id_alu_res_t id_alu_res;
    alu_res_id_t alu_res_id;
    cdb_t cdb;
    prf_alu_res_t prf_alu_res;
    alu_res_prf_t alu_res_prf;
    alu_res_fu_t alu_res_fu;

    // DUT instantiation
    alu_res_station #(
            .ALU_RS_DEPTH(ALU_RS_DEPTH)
    ) dut (
        .clk(clk),
        .rst(rst),
        .id_alu_res(id_alu_res),
        .alu_res_id(alu_res_id),
        .cdb(cdb),
        .prf_alu_res(prf_alu_res),
        .alu_res_prf(alu_res_prf),
        .alu_res_fu(alu_res_fu)
    );

    //////////////////////////////////////////
    // Helper functions/tasks
    //////////////////////////////////////////

    // Task for dispatching ALU operations into the reservation station
    task dispatch_instruction(
        input logic [31:0] inst,
        input logic [31:0] pc,
        input alu_ctrl_word_t alu_ctrl_word,
        input logic [31:0] imm,
        input logic [$clog2(NUM_PHYS_REGS)-1:0] rd_paddr,
        input logic rs1_ready,
        input logic [$clog2(NUM_PHYS_REGS)-1:0] rs1_paddr,
        input logic rs2_ready,
        input logic [$clog2(NUM_PHYS_REGS)-1:0] rs2_paddr,
        input logic rs2_used
    );
        begin
            id_alu_res.inst = inst;
            id_alu_res.pc = pc;
            id_alu_res.alu_ctrl_word = alu_ctrl_word;
            id_alu_res.imm = imm;
            id_alu_res.rd_paddr = rd_paddr;
            id_alu_res.rs1_ready = rs1_ready;
            id_alu_res.rs1_paddr = rs1_paddr;
            id_alu_res.rs2_ready = rs2_ready;
            id_alu_res.rs2_paddr = rs2_paddr;
            id_alu_res.rs2_used = rs2_used;

            @(posedge clk);
        end
    endtask

    // Task to broadcast on CDB
    task broadcast_result(
        input logic [$clog2(NUM_PHYS_REGS)-1:0] paddr,
        input logic [31:0] data
    );
        begin
            cdb.cdb_paddr = paddr;
            cdb.cdb_data = data;
            cdb.cdb_valid = 1'b1;

            @(posedge clk);
            cdb.cdb_valid = 1'b0;
        end
    endtask

    // Task to provide PRF data
    task provide_prf_data(
        input logic [31:0] rs1_data,
        input logic [31:0] rs2_data
    );
        begin
            prf_alu_res.alu_rs1_rdata = rs1_data;
            prf_alu_res.alu_rs2_rdata = rs2_data;

            @(posedge clk);
        end
    endtask

    // Function to create an alu_ctrl_word_t 
    function alu_ctrl_word_t create_alu_ctrl_word(
        input alu_m1_sel_t    alu_m1_sel,
        input alu_m2_sel_t    alu_m2_sel,
        input wb_sel_t        wb_sel,     
        input alu_ops         alu_op,
        input branch_f3_t     cmp_op,     
        input cmp_m2_sel_t    cmp_m2_sel, 
        input ex_action_t     ex_action,
        input logic 	      is_alu_inst,
        input logic 	      valid_inst
    );
        alu_ctrl_word_t ctrl_word;
        ctrl_word.alu_m1_sel = alu_m1_sel;
        ctrl_word.alu_m2_sel = alu_m2_sel;
        ctrl_word.wb_sel = wb_sel;
        ctrl_word.alu_op = alu_op;
        ctrl_word.cmp_op = cmp_op;
        ctrl_word.cmp_m2_sel = cmp_m2_sel;
        ctrl_word.ex_action = ex_action;
        ctrl_word.is_alu_inst = is_alu_inst;
        ctrl_word.valid_inst = valid_inst;
        return ctrl_word;
    endfunction

    // Function to create an ex_action_t
    function ex_action_t create_ex_action(
        logic   dmem_wr,
        logic   dmem_ld,
        logic   reg_file_wb,
        logic   pc_update,
        logic   cmp_alu
    );
        ex_action_t action;
        action.dmem_wr = dmem_wr;
        action.dmem_ld = dmem_ld;
        action.reg_file_wb = reg_file_wb;
        action.pc_update = pc_update;
        action.cmp_alu = cmp_alu;
        return action;
    endfunction

    //////////////////////////////////////////
    // Test cases
    //////////////////////////////////////////

    // Test basic opeartion
    task test_basic_operation();
        ex_action_t action;
        alu_ctrl_word_t ctrl_word;

        begin
            $display("Starting basic operation test");

            // Create control structures
            action = create_ex_action(1'b0, 1'b0, 1'b1, 1'b0, 1'b0);
            ctrl_word = create_alu_ctrl_word(
                rs1_out, // alu_m1_sel
                imm_out, // alu_m2_sel
                alu_out, // wb_sel
                alu_op_add, // alu_op
                branch_f3_beq, // cmp_op
                imm_out_cmp, // cmp_m2_sel
                action, // ex_action
                1'b1, // is_alu_inst
                1'b1 // valid_inst
            );

            dispatch_instruction(
                32'h00A00093, // inst: addi x1, x0, 10
                32'h00001000, // pc
                ctrl_word, // alu_ctrl_word
                32'd10, // imm
                5'd1, // rd_paddr (p1)
                1'b1, // rs1_ready
                5'd0, // rs1_paddr (x0)
                1'b1, // rs2_ready (not used for imm)
                5'd0, // rs2_paddr
                1'b0 // rs2_used
            );

            // Provide PRF data
            provide_prf_data(32'h8, 32'h2);

            $display("Dispatching instruction: %h", id_alu_res.inst);
            $display("FU: rd_paddr = %d, rs1_data = %h, rs2_data = %h", 
                     alu_res_fu.rd_paddr, alu_res_fu.rs1_data, alu_res_fu.rs2_data);
        end
    endtask

    //////////////////////////////////////////
    // Main Test Sequence
    //////////////////////////////////////////

    initial begin
        // Set up waveform dumping
        $fsdbDumpfile("alu_res_station_dump.fsdb");
        $fsdbDumpvars(0, "+all");
        
        $display("Starting ALU Reservation Station testbench");
        
        // Initialize signals
        id_alu_res = '0;
        cdb = '0;
        prf_alu_res = '0;
        
        // Initial reset
        rst = 1'b1;
        repeat (2) @(posedge clk);
        rst = 1'b0;
        
        // Run tests
        test_basic_operation();
        
        $display("ALU Reservation Station tests completed");
        #10000;
        $finish;
    end

endmodule