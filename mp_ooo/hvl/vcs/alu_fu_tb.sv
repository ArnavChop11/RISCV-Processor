module alu_fu_tb;
    timeunit 1ps;
    timeprecision 1ps;
    import rv32i_types::*;

    // Clock generation
    int clock_half_period_ps = 5000; // 10ns clock period

    bit clk;
    bit rst;

    // Clock generation
    always #(clock_half_period_ps) clk = ~clk;

    // DUT interface signals
    alu_res_fu_t alu_res_fu;
    fu_cdb_t alu_fu_cdb;
    cdb_fu_t alu_status;

    // DUT instantiation
    alu_fu dut (
        //.clk(clk),
        //.rst(rst),
        .alu_res_fu(alu_res_fu),
        .alu_fu_cdb(alu_fu_cdb),
        .cdb_alu_fu(alu_status)
    );

    // perform_alu function structure perform_mul_2(rs1_data, rs2_data, imm,  op, ready, wb_sel, mux1_sel, mus2_sel, imm);

task perform_alu(
        input logic [31:0] rs1_data,
        input logic [31:0] rs2_data,
        input logic [31:0] imm,
        input alu_ops op,
        input logic ready,
        input logic wb_sel,
        input logic mux1_sel,
        input logic mux2_sel,
        input logic [31:0] inst = 32'h12345678, //doesn't matter since we are not decoding
        input logic [31:0] pc = 32'h80000000,
        input logic [5:0] rd_paddr = 6'h1,
        input logic [5:0] rs1_paddr = 6'h2,
        input logic [5:0] rs2_paddr = 6'h3
);     
        begin
            // input signals
            alu_res_fu.rs1_data = rs1_data;
            alu_res_fu.rs2_data = rs2_data;
            alu_res_fu.pc = pc;
            alu_res_fu.inst = inst;
            alu_res_fu.rd_paddr = rd_paddr;
            alu_res_fu.rs1_paddr = rs1_paddr;
            alu_res_fu.rs2_paddr = rs2_paddr;
            alu_res_fu.imm = imm;

            // Set control word
            alu_res_fu.alu_ctrl_word = 'x;
            alu_res_fu.alu_ctrl_word.alu_op = op;
            alu_res_fu.alu_ctrl_word.valid_inst = 1'b1;
            alu_status.ready = ready;

            repeat (12) @(posedge clk); // I think needs to be help number of inputs
        end
endtask
// ALU Function Structure perform_mul_2(rs1_data, rs2_data, op, ready, imm, inst, pc, rd_paddr, rs1_paddr, rs2_paddr, rob_idx);

    task perform_alu_2(
        input logic [31:0] rs1_data,
        input logic [31:0] rs2_data,
        input alu_ops op,
        input logic ready,
        input logic [31:0] imm,
        input logic [31:0] inst, //doesn't matter since we are not decoding
        input logic [31:0] pc,
        input logic [5:0] rd_paddr,
        input logic [5:0] rs1_paddr,
        input logic [5:0] rs2_paddr,
        input logic [5:0] rob_idx, 
        input logic wb_sel,
        input logic mux1_sel,
        input logic mux2_sel
    );
        begin
            // input signals
            alu_res_fu.rs1_data = rs1_data;
            alu_res_fu.rs2_data = rs2_data;
            alu_res_fu.pc = pc;
            alu_res_fu.inst = inst;
            alu_res_fu.rd_paddr = rd_paddr;
            alu_res_fu.rs1_paddr = rs1_paddr;
            alu_res_fu.rs2_paddr = rs2_paddr;
            alu_res_fu.imm = imm;

            // Set control word
            alu_res_fu.alu_ctrl_word = 'x;
            alu_res_fu.alu_ctrl_word.alu_op = op;
            alu_res_fu.alu_ctrl_word.valid_inst = 1'b1;
            alu_status.ready = ready;
            alu_res_fu.rob_idx = rob_idx;
            alu_res_fu.alu_ctrl_word.wb_sel = wb_sel;
            alu_res_fu.alu_ctrl_word.alu_m1_sel = mux1_sel;
            alu_res_fu.alu_ctrl_word.alu_m2_sel = mux2_sel;

            repeat (12) @(posedge clk);
        end
    endtask

task check_result(input logic [31:0] expected_result, input string op_name);
        begin
            // Check the result
            if (alu_fu_cdb.rd_data !== expected_result) begin
                $display("Failed :( Expected: %h, Got: %h for %s", expected_result, alu_fu_cdb.rd_data, op_name);
            end else begin
                $display("Passed :) Expected: %h, Got: %h for %s", expected_result, alu_fu_cdb.rd_data, op_name);
            end
        end
endtask

task check_result_2(input logic [31:0] expected_result, input logic [31:0] inst, input logic [31:0] pc, input logic [5:0] rd_paddr, input logic [5:0] rob_idx, input string op_name);
        begin
            // Check the result
            if (alu_fu_cdb.rd_data !== expected_result || alu_fu_cdb.inst !== inst || alu_fu_cdb.pc !== pc || alu_fu_cdb.rd_paddr !== rd_paddr || alu_fu_cdb.rob_idx !== rob_idx) begin
                $display("Failed :( Instruction Tested: %s\nEXPECTED Result: %h, Instruction: %h, PC: %h, paddr: %h, rob_idx: %h\nGOT Result: %h, Instruction: %h, PC: %h, paddr: %h, rob_idx: %h",  op_name, expected_result, inst, pc, rd_paddr, rob_idx, alu_fu_cdb.rd_data,  alu_fu_cdb.inst, alu_fu_cdb.pc, alu_fu_cdb.rd_paddr, alu_fu_cdb.rob_idx);
            end else begin
                 $display("Passed :) Instruction Tested: %s\nEXPECTED Result: %h, Instruction: %h, PC: %h, paddr: %h, rob_idx: %h\nGOT Result: %h, Instruction: %h, PC: %h, paddr: %h, rob_idx: %h",  op_name, expected_result, inst, pc, rd_paddr, rob_idx, alu_fu_cdb.rd_data,  alu_fu_cdb.inst, alu_fu_cdb.pc, alu_fu_cdb.rd_paddr, alu_fu_cdb.rob_idx);
            end
        end
endtask
// ALU Function Structure perform_mul_2(rs1_data, rs2_data, op, ready, imm, inst, pc, rd_paddr, rs1_paddr, rs2_paddr, rob_idx, wb_sel, mux1_sel, mux2_sel);
    //     unique case (alu_res_fu.alu_ctrl_word.alu_op)
    //         alu_op_add: aluout = a +  b;
    //         alu_op_sll: aluout = a <<  b[4:0];
    //         alu_op_sra: aluout = unsigned'(signed'(a) >>> b[4:0]);
    //         alu_op_sub: aluout = a -   b;
    //         alu_op_xor: aluout = a ^   b;
    //         alu_op_srl: aluout = a >>  b[4:0];
    //         alu_op_or : aluout = a |   b;
    //         alu_op_and: aluout = a &   b;
    //         default   : aluout = 'x;
    //     endcase
    // end

// perform_alu function structure perform_mul_2(rs1_data, rs2_data, imm,  op, ready, wb_sel, mux1_sel, mus2_sel, imm);
task test_basic_instructions();
        logic [31:0] expected;
        
        $display("Starting basic alu test");
        
        // Test Case 1:
        expected = 32'hC0000000; // Signed aluision (-2)
        perform_alu(32'h80000000, 32'h40000000, 32'h0, alu_op_add, '1, alu_out, rs1_out, rs2_out);
        check_result(expected, "test");
        
        // Test Case 2: 
        // expected = 32'ha; // unsigned aluison
        // perform_alu(32'h3b9aca00, 32'h5dd332b, alu_op_aluu, '1);
        // check_result(expected, "test");

        // expected = 32'h0xFFFFAC94; // Signed remainder COULD BE WRONG
        // perform_alu(32'h80001234, 32'h0005678, alu_op_rem, '1);
        // check_result(expected, "test");
        // // Test Case 3
        // expected = 32'h800ACA00; // unsigned remainder
        // perform_alu(32'h800aca00, 32'h85dd332b, alu_op_remu, '1);
        // check_result(expected, "test");

endtask



task test_data_passed ();

        logic [31:0] expected;
        
        $display("Starting data pass through test");
        
        // Test Case 1: 10 * 20
        expected = 32'd30; // 10 * 20 = 200
        perform_alu_2(32'd10, 32'd20, alu_op_add, '1, 32'h0,  32'h12345678, 32'h80000000, 6'h1, 6'h2, 6'h3, 6'h4, alu_out, rs1_out, rs2_out);
        check_result_2(expected, 32'h12345678, 32'h80000000, 6'h1, 6'h4, "alu 10*20 with instruction check");

        expected = 32'd30; // 10 * 20 = 200
        perform_alu_2(32'd10, 32'd20, alu_op_add, '1, 32'h0, 32'h56781234, 32'h01010101, 6'h4, 6'h3, 6'h2, 6'h1, alu_out, rs1_out, rs2_out);
        check_result_2(expected,  32'h56781234, 32'h01010101, 6'h4, 6'h1, "alu 10*20 with instruction check");
    
    endtask

// ALU Function Structure perform_mul_2(rs1_data, rs2_data, op, ready, imm, inst, pc, rd_paddr, rs1_paddr, rs2_paddr, rob_idx, wb_sel, mux1_sel, mux2_sel);
task test_stall (); 

        logic [31:0] expected;
        
        $display("Starting stall test");
        
        // Test Case 1: 10 * 20
        expected = 32'd30; // 10 * 20 = 200
        perform_alu_2(32'd10, 32'd20, alu_op_add, '1, 32'h0, 32'h12345678, 32'h80000000, 6'h1, 6'h2, 6'h3, 6'h4, alu_out, rs1_out, rs2_out);
        check_result_2(expected, 32'h12345678, 32'h80000000, 6'h1, 6'h4, "alu 10*20 with instruction check");

        expected = 32'd30; // 10 * 20 = 200
        perform_alu_2(32'd20, 32'd10, alu_op_add, '0, 32'h0, 32'h56781234, 32'h01010101, 6'h4, 6'h3, 6'h2, 6'h1, alu_out, rs1_out, rs2_out);
        check_result_2(expected, 32'h12345678, 32'h80000000, 6'h1, 6'h4, "alu 10*20 with instruction check");

        // Ask Team about this, likely needs to be changed

endtask 



   initial begin
        // Set up waveform dumping
        $fsdbDumpfile("alu_fu_dump.fsdb");
        $fsdbDumpvars(0, "+all");
        
        $display("Starting ALU testbench");
        
        // Initialize signals
        alu_res_fu = '0;
        
        // Initial reset
        rst = 1'b1;
        repeat (2) @(posedge clk);
        rst = 1'b0;
        
        // Run tests
        test_basic_instructions(); // Tests all instructions are working
        //test_zero(); // Tests zero alutiplication
        //test_data_passed (); // Tests all data is passed through the module
        //test_stall (); // Tests stalling

        
        $display("All ALU tests completed");
        #10000;
        $finish;
    end

endmodule