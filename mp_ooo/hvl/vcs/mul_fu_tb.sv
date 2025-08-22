module mul_fu_tb;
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
    mul_res_fu_t mul_res_fu;
    fu_cdb_t mul_fu_cdb;
    cdb_fu_t mul_status;
    prf_mul_fu_t    prf_mul_fu;

    // DUT instantiation
    mul_fu dut (
        .clk(clk),
        .rst(rst),
        .mul_res_fu(mul_res_fu),
        .mul_fu_cdb(mul_fu_cdb),
        .cdb_mul_fu(mul_status),
        .prf_mul_fu(prf_mul_fu)
    );

    // typedef struct packed {
    //     logic   [31:0]  inst;
    //     logic   [31:0]  pc;
    //     alu_ctrl_word_t mul_ctrl_word;
    //     logic   [5:0]   rd_paddr;
    //     logic   [5:0]   rs1_paddr;
    //     logic   [5:0]   rs2_paddr;
    //     logic   [31:0]  rs1_data;
    //     logic   [31:0]  rs2_data;
    // } mul_res_fu_t;

    // Perform multiplication
    task perform_mul(
        input logic [31:0] rs1_data,
        input logic [31:0] rs2_data,
        input mul_ops op,
        input logic ready,
        input logic [31:0] inst = 32'h12345678, //doesn't matter since we are not decoding
        input logic [31:0] pc = 32'h80000000,
        input logic [5:0] rd_paddr = 6'h1,
        input logic [5:0] rs1_paddr = 6'h2,
        input logic [5:0] rs2_paddr = 6'h3
    );
        begin
            // input signals
            prf_mul_fu.rs1_data = rs1_data;
            prf_mul_fu.rs2_data = rs2_data;
            mul_res_fu.pc = pc;
            mul_res_fu.inst = inst;
            mul_res_fu.rd_paddr = rd_paddr;
            mul_res_fu.rs1_paddr = rs1_paddr;
            mul_res_fu.rs2_paddr = rs2_paddr;

            // Set control word
            mul_res_fu.mul_ctrl_word = 'x;
            mul_res_fu.mul_ctrl_word.mul_op = op;
            mul_res_fu.mul_ctrl_word.valid_inst = 1'b1;
            mul_status.ready = ready;

            // mul_res_fu.mul_ctrl_word.valid_inst = 1'b1;
            
            // // Random control word (doesn't matter)
            // mul_res_fu.mul_ctrl_word.alu_m1_sel = rs1_out;
            // mul_res_fu.mul_ctrl_word.alu_m2_sel = rs2_out;
            // mul_res_fu.mul_ctrl_word.wb_sel = alu_out;
            // mul_res_fu.mul_ctrl_word.ex_action.reg_file_wb = 1'b1;
            // mul_res_fu.mul_ctrl_word.ex_action.pc_update = 1'b0;
            // mul_res_fu.mul_ctrl_word.ex_action.dmem_wr = 1'b0;
            // mul_res_fu.mul_ctrl_word.ex_action.dmem_ld = 1'b0;
            // mul_res_fu.mul_ctrl_word.ex_action.cmp_alu = 1'b0;
            // mul_res_fu.mul_ctrl_word.is_mul_inst = 1'b1;

            repeat (12) @(posedge clk); // I think needs to be help number of inputs
        end
    endtask

// Mul Function Structure perform_mul_2(rs1_data, rs2_data, op, ready, inst, pc, rd_paddr, rs1_paddr, rs2_paddr);
    task perform_mul_2(
        input logic [31:0] rs1_data,
        input logic [31:0] rs2_data,
        input mul_ops op,
        input logic ready,
        input logic [31:0] inst, //doesn't matter since we are not decoding
        input logic [31:0] pc,
        input logic [5:0] rd_paddr,
        input logic [5:0] rs1_paddr,
        input logic [5:0] rs2_paddr,
        input logic [5:0] rob_idx
    );
        begin
            // input signals
            prf_mul_fu.rs1_data = rs1_data;
            prf_mul_fu.rs2_data = rs2_data;
            mul_res_fu.pc = pc;
            mul_res_fu.inst = inst;
            mul_res_fu.rd_paddr = rd_paddr;
            mul_res_fu.rs1_paddr = rs1_paddr;
            mul_res_fu.rs2_paddr = rs2_paddr;

            // Set control word
            mul_res_fu.mul_ctrl_word = 'x;
            mul_res_fu.mul_ctrl_word.mul_op = op;
            mul_res_fu.mul_ctrl_word.valid_inst = 1'b1;
            mul_status.ready = ready;
            mul_res_fu.rob_idx = rob_idx;

            // mul_res_fu.mul_ctrl_word.valid_inst = 1'b1;
            
            // // Random control word (doesn't matter)
            // mul_res_fu.mul_ctrl_word.alu_m1_sel = rs1_out;
            // mul_res_fu.mul_ctrl_word.alu_m2_sel = rs2_out;
            // mul_res_fu.mul_ctrl_word.wb_sel = alu_out;
            // mul_res_fu.mul_ctrl_word.ex_action.reg_file_wb = 1'b1;
            // mul_res_fu.mul_ctrl_word.ex_action.pc_update = 1'b0;
            // mul_res_fu.mul_ctrl_word.ex_action.dmem_wr = 1'b0;
            // mul_res_fu.mul_ctrl_word.ex_action.dmem_ld = 1'b0;
            // mul_res_fu.mul_ctrl_word.ex_action.cmp_alu = 1'b0;
            // mul_res_fu.mul_ctrl_word.is_mul_inst = 1'b1;

            repeat (12) @(posedge clk);
        end
    endtask

    task check_result(input logic [31:0] expected_result, input string op_name);
        begin
            // Check the result
            if (mul_fu_cdb.rd_data !== expected_result) begin
                $display("Failed :( Expected: %h, Got: %h for %s", expected_result, mul_fu_cdb.rd_data, op_name);
            end else begin
                $display("Passed :) Expected: %h, Got: %h for %s", expected_result, mul_fu_cdb.rd_data, op_name);
            end
        end
    endtask
// Mul Function Structure perform_mul_2(rs1_data, rs2_data, op, ready, inst, pc, rd_paddr, rs1_paddr, rs2_paddr);
    // typedef struct packed {
    //     logic   [31:0]                      pc;
    //     logic   [31:0]                      inst;
    //     logic   [31:0]                      rd_data;
    //     logic   [$clog2(NUM_PHYS_REGS)-1:0] rd_paddr;
    //     logic   [$clog2(ROB_DEPTH)-1:0]     rob_idx;
    //     logic                               valid;
    // } fu_cdb_t;
    task check_result_2(input logic [31:0] expected_result, input logic [31:0] inst, input logic [31:0] pc, input logic [5:0] rd_paddr, input logic [5:0] rob_idx, input string op_name);
        begin
            // Check the result
            if (mul_fu_cdb.rd_data !== expected_result || mul_fu_cdb.inst !== inst || mul_fu_cdb.pc !== pc || mul_fu_cdb.rd_paddr !== rd_paddr || mul_fu_cdb.rob_idx !== rob_idx) begin
                $display("Failed :( Instruction Tested: %s\nEXPECTED Result: %h, Instruction: %h, PC: %h, paddr: %h, rob_idx: %h\nGOT Result: %h, Instruction: %h, PC: %h, paddr: %h, rob_idx: %h",  op_name, expected_result, inst, pc, rd_paddr, rob_idx, mul_fu_cdb.rd_data,  mul_fu_cdb.inst, mul_fu_cdb.pc, mul_fu_cdb.rd_paddr, mul_fu_cdb.rob_idx);
            end else begin
                 $display("Passed :) Instruction Tested: %s\nEXPECTED Result: %h, Instruction: %h, PC: %h, paddr: %h, rob_idx: %h\nGOT Result: %h, Instruction: %h, PC: %h, paddr: %h, rob_idx: %h",  op_name, expected_result, inst, pc, rd_paddr, rob_idx, mul_fu_cdb.rd_data,  mul_fu_cdb.inst, mul_fu_cdb.pc, mul_fu_cdb.rd_paddr, mul_fu_cdb.rob_idx);
            end
        end
    endtask

    // Test cases (Testing just all mult instructions)
    task test_basic_multiplication();
        logic [31:0] expected;
        
        $display("Starting basic multiplication test");
        
        // Test Case 1: 10 * 20
        expected = 32'd200; // 10 * 20 = 200
        perform_mul(32'd10, 32'd20, mul_op_mul, '1);
        check_result(expected, "MUL 10*20");
        
        // Test Case 2: 
        expected = 32'h015d867c; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        perform_mul(32'h3b9aca00, 32'h5dd332b, mul_op_mulh, '1);
        check_result(expected, "MUL 1234*5678");
        // expected = 32'd7006652; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        // perform_mul(32'd1234, 32'd5678, mul_op_mulh);
        // check_result(expected, "MUL 1234*5678");
        // Test Case 3:
        expected = 32'hfd11a5af; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        perform_mul(32'h800aca00, 32'h05dd332b, mul_op_mulhsu, '1);
        check_result(expected, "MUL 1234*5678");
        // Test Case 3
        expected = 32'h42F43DDA; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        perform_mul(32'h800aca00, 32'h85dd332b, mul_op_mulhu, '1);
        check_result(expected, "MUL 1234*5678");
    endtask

    task test_zero ();
        logic [31:0] expected;

        $display("Starting zero multiplication test, a = #, b = 0");
        
        // Test Case 1: 10 * 20
        expected = 32'h0; // 10 * 20 = 200
        perform_mul(32'd10, 32'h0, mul_op_mul, '1);
        check_result(expected, "MUL 10*20");
        
        // Test Case 2: 
        expected = 32'h0; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        perform_mul(32'h3b9aca00, 32'h0, mul_op_mulh, '1);
        check_result(expected, "MUL 1234*5678");
        // expected = 32'd7006652; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        // perform_mul(32'd1234, 32'd5678, mul_op_mulh);
        // check_result(expected, "MUL 1234*5678");
        // Test Case 3:
        expected = 32'h0; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        perform_mul(32'h800aca00, 32'h0, mul_op_mulhsu, '1);
        check_result(expected, "MUL 1234*5678");
        // Test Case 3
        expected = 32'h0; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        perform_mul(32'h800aca00, 32'h0, mul_op_mulhu, '1);
        check_result(expected, "MUL 1234*5678");

        $display("Starting zero multiplication test, a = 0, b = #");
        
        // Test Case 1: 10 * 20
        expected = 32'h0; // 10 * 20 = 200
        perform_mul(32'h0, 32'd20, mul_op_mul, '1);
        check_result(expected, "MUL 10*20");
        
        // Test Case 2: 
        expected = 32'h0; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        perform_mul(32'h0, 32'h5dd332b, mul_op_mulh, '1);
        check_result(expected, "MUL 1234*5678");
        // expected = 32'd7006652; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        // perform_mul(32'd1234, 32'd5678, mul_op_mulh);
        // check_result(expected, "MUL 1234*5678");
        // Test Case 3:
        expected = 32'h0; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        perform_mul(32'h0, 32'h05dd332b, mul_op_mulhsu, '1);
        check_result(expected, "MUL 1234*5678");
        // Test Case 3
        expected = 32'h0; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        perform_mul(32'h0, 32'h85dd332b, mul_op_mulhu, '1);
        check_result(expected, "MUL 1234*5678");

        $display("Starting zero multiplication test, both 0");

                // Test Case 1: 10 * 20
        expected = 32'h0; // 10 * 20 = 200
        perform_mul(32'h0, 32'h0, mul_op_mul, '1);
        check_result(expected, "MUL 10*20");
        
        // Test Case 2: 
        expected = 32'h0; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        perform_mul(32'h0, 32'h0, mul_op_mulh, '1);
        check_result(expected, "MUL 1234*5678");
        // expected = 32'd7006652; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        // perform_mul(32'd1234, 32'd5678, mul_op_mulh);
        // check_result(expected, "MUL 1234*5678");
        // Test Case 3:
        expected = 32'h0; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        perform_mul(32'h0, 32'h0, mul_op_mulhsu, '1);
        check_result(expected, "MUL 1234*5678");
        // Test Case 3
        expected = 32'h0; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        perform_mul(32'h0, 32'h0, mul_op_mulhu, '1);
        check_result(expected, "MUL 1234*5678");


    endtask
// Mul Function Structure perform_mul_2(rs1_data, rs2_data, op, ready, inst, pc, rd_paddr, rs1_paddr, rs2_paddr, rob_idx);
// Check Function Structure check_result_2(expected_result, inst, pc, rd_paddr, rob_idx, name);
    task test_data_passed ();

        logic [31:0] expected;
        
        $display("Starting data pass through test");
        
        // Test Case 1: 10 * 20
        expected = 32'd200; // 10 * 20 = 200
        perform_mul_2(32'd10, 32'd20, mul_op_mul, '1, 32'h12345678, 32'h80000000, 6'h1, 6'h2, 6'h3, 6'h4);
        check_result_2(expected, 32'h12345678, 32'h80000000, 6'h1, 6'h4, "MUL 10*20 with instruction check");

        expected = 32'd200; // 10 * 20 = 200
        perform_mul_2(32'd10, 32'd20, mul_op_mul, '1, 32'h56781234, 32'h01010101, 6'h4, 6'h3, 6'h2, 6'h1);
        check_result_2(expected,  32'h56781234, 32'h01010101, 6'h4, 6'h1, "MUL 10*20 with instruction check");
        
        // // Test Case 2: 
        // expected = 32'h015d867c; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        // perform_mul(32'h3b9aca00, 32'h5dd332b, mul_op_mulh, '1);
        // check_result(expected, "MUL 1234*5678");
        // // expected = 32'd7006652; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        // // perform_mul(32'd1234, 32'd5678, mul_op_mulh);
        // // check_result(expected, "MUL 1234*5678");
        // // Test Case 3:
        // expected = 32'hfd11a5af; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        // perform_mul(32'h800aca00, 32'h05dd332b, mul_op_mulhsu, '1);
        // check_result(expected, "MUL 1234*5678");
        // // Test Case 3
        // expected = 32'h42F43DDA; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        // perform_mul(32'h800aca00, 32'h85dd332b, mul_op_mulhu, '1);
        // check_result(expected, "MUL 1234*5678");


    endtask

    task test_stall (); 

        logic [31:0] expected;
        
        $display("Starting stall test");
        
        // Test Case 1: 10 * 20
        expected = 32'd200; // 10 * 20 = 200
        perform_mul_2(32'd10, 32'd20, mul_op_mul, '1, 32'h12345678, 32'h80000000, 6'h1, 6'h2, 6'h3, 6'h4);
        check_result_2(expected, 32'h12345678, 32'h80000000, 6'h1, 6'h4, "MUL 10*20 with instruction check");

        expected = 32'd200; // 10 * 20 = 200
        perform_mul_2(32'd10, 32'd20, mul_op_mul, '0, 32'h56781234, 32'h01010101, 6'h4, 6'h3, 6'h2, 6'h1);
        check_result_2(expected, 32'h12345678, 32'h80000000, 6'h1, 6'h4, "MUL 10*20 with instruction check");

        // Ask Team about this, likely needs to be changed

    endtask 



    // Main test sequence
    initial begin
        // Set up waveform dumping
        $fsdbDumpfile("mul_fu_dump.fsdb");
        $fsdbDumpvars(0, "+all");
        
        $display("Starting MULT testbench");
        
        // Initialize signals
        mul_res_fu = '0;
        
        // Initial reset
        rst = 1'b1;
        repeat (2) @(posedge clk);
        rst = 1'b0;
        
        // Run tests
        //test_basic_multiplication(); // Tests all instructions are working
        //test_zero(); // Tests zero multiplication
        //test_data_passed (); // Tests all data is passed through the IP
        test_stall (); // Tests stalling

        
        $display("All MULT tests completed");
        #10000;
        $finish;
    end

endmodule
////////////////////////////////////////////////////////////////////////////////////////////////
