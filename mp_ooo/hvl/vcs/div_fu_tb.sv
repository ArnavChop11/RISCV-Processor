module div_fu_tb;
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
    div_res_fu_t div_res_fu;
    fu_cdb_t div_fu_cdb;
    cdb_fu_t div_status;
    prf_div_fu_t    prf_div_fu; 

    // DUT instantiation
    div_fu dut (
        .clk(clk),
        .rst(rst),
        .div_res_fu(div_res_fu),
        .div_fu_cdb(div_fu_cdb),
        .cdb_div_fu(div_status),
        .prf_div_fu(prf_div_fu)
    );

task perform_div(
        input logic [31:0] rs1_data,
        input logic [31:0] rs2_data,
        input div_ops op,
        input logic ready,
        input logic [31:0] inst = 32'h12345678, //doesn't matter since we are not decoding
        input logic [31:0] pc = 32'h80000000,
        input logic [5:0] rd_paddr = 6'h1,
        input logic [5:0] rs1_paddr = 6'h2,
        input logic [5:0] rs2_paddr = 6'h3
    );
        begin
            // input signals
            prf_div_fu.rs1_data = rs1_data;
            prf_div_fu.rs2_data = rs2_data;
            div_res_fu.pc = pc;
            div_res_fu.inst = inst;
            div_res_fu.rd_paddr = rd_paddr;
            div_res_fu.rs1_paddr = rs1_paddr;
            div_res_fu.rs2_paddr = rs2_paddr;

            // Set control word
            div_res_fu.div_ctrl_word = 'x;
            div_res_fu.div_ctrl_word.div_op = op;
            div_res_fu.div_ctrl_word.valid_inst = 1'b1;
            div_status.ready = ready;

            repeat (12) @(posedge clk); // Talk to team about this
        end
    endtask

task perform_div_2(
        input logic [31:0] rs1_data,
        input logic [31:0] rs2_data,
        input div_ops op,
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
            prf_div_fu.rs1_data = rs1_data;
            prf_div_fu.rs2_data = rs2_data;
            div_res_fu.pc = pc;
            div_res_fu.inst = inst;
            div_res_fu.rd_paddr = rd_paddr;
            div_res_fu.rs1_paddr = rs1_paddr;
            div_res_fu.rs2_paddr = rs2_paddr;

            // Set control word
            div_res_fu.div_ctrl_word = 'x;
            div_res_fu.div_ctrl_word.div_op = op;
            div_res_fu.div_ctrl_word.valid_inst = 1'b1;
            div_status.ready = ready; 
            div_res_fu.rob_idx = rob_idx;

            repeat (12) @(posedge clk);
        end
    endtask

task check_result(input logic [31:0] expected_result, input string op_name);
    begin
        // Check the result
        if (div_fu_cdb.rd_data !== expected_result) begin
            $display("Failed :( Expected: %h, Got: %h for %s", expected_result, div_fu_cdb.rd_data, op_name);
        end else begin
            $display("Passed :) Expected: %h, Got: %h for %s", expected_result, div_fu_cdb.rd_data, op_name);
        end
    end
endtask  

task check_result_2(input logic [31:0] expected_result, input logic [31:0] inst, input logic [31:0] pc, input logic [5:0] rd_paddr, input logic [5:0] rob_idx, input string op_name);
        begin
            // Check the result
            if (div_fu_cdb.rd_data !== expected_result || div_fu_cdb.inst !== inst || div_fu_cdb.pc !== pc || div_fu_cdb.rd_paddr !== rd_paddr || div_fu_cdb.rob_idx !== rob_idx) begin
                $display("Failed :( Instruction Tested: %s\nEXPECTED Result: %h, Instruction: %h, PC: %h, paddr: %h, rob_idx: %h\nGOT Result: %h, Instruction: %h, PC: %h, paddr: %h, rob_idx: %h",  op_name, expected_result, inst, pc, rd_paddr, rob_idx, div_fu_cdb.rd_data,  div_fu_cdb.inst, div_fu_cdb.pc, div_fu_cdb.rd_paddr, div_fu_cdb.rob_idx);
            end else begin
                 $display("Passed :) Instruction Tested: %s\nEXPECTED Result: %h, Instruction: %h, PC: %h, paddr: %h, rob_idx: %h\nGOT Result: %h, Instruction: %h, PC: %h, paddr: %h, rob_idx: %h",  op_name, expected_result, inst, pc, rd_paddr, rob_idx, div_fu_cdb.rd_data,  div_fu_cdb.inst, div_fu_cdb.pc, div_fu_cdb.rd_paddr, div_fu_cdb.rob_idx);
            end
        end
    endtask

task test_basic_division();
        logic [31:0] expected;
        
        $display("Starting basic division test");
        
        // Test Case 1:
        expected = 32'hFFFFFFFE; // Signed division (-2)
        perform_div(32'h80000000, 32'h40000000, div_op_div, '1);
        check_result(expected, "test");
        
        // Test Case 2: 
        expected = 32'ha; // unsigned divison
        perform_div(32'h3b9aca00, 32'h5dd332b, div_op_divu, '1);
        check_result(expected, "test");

        expected = 32'hFFFFAC94; // Signed remainder COULD BE WRONG
        perform_div(32'h80001234, 32'h0005678, div_op_rem, '1);
        check_result(expected, "test");
        // Test Case 3
        expected = 32'h800ACA00; // unsigned remainder
        perform_div(32'h800aca00, 32'h85dd332b, div_op_remu, '1);
        check_result(expected, "test");

endtask

task test_zero ();
        logic [31:0] expected;

        $display("Starting zero divison test, a = #, b = 0");
        
        // Test Case 1:
        expected = 32'hFFFFFFFF;
        perform_div(32'h10, 32'h0, div_op_div, '1);
        check_result(expected, "div 10*20");
        
        // Test Case 2: 
        expected = 32'hFFFFFFFF; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        perform_div(32'h3b9aca00, 32'h0, div_op_divu, '1);
        check_result(expected, "div 1234*5678");

        // Test Case 3:
        expected = 32'h700aca00; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        perform_div(32'h700aca00, 32'h0, div_op_rem, '1);
        check_result(expected, "div 1234*5678");

        // Test Case 4:
        expected = 32'h800aca00; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        perform_div(32'h800aca00, 32'h0, div_op_remu, '1);
        check_result(expected, "div 1234*5678");

        $display("Starting zero divtiplication test, a = 0, b = #");
        
        // Test Case 1: 10 * 20
        expected = 32'h0; // 10 * 20 = 200
        perform_div(32'h0, 32'd20, div_op_div, '1);
        check_result(expected, "div 10*20");
        
        // Test Case 2: 
        expected = 32'h0; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        perform_div(32'h0, 32'h5dd332b, div_op_divu, '1);
        check_result(expected, "div 1234*5678");

        // Test Case 3:
        expected = 32'h0; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        perform_div(32'h0, 32'h05dd332b, div_op_rem, '1);
        check_result(expected, "div 1234*5678");
        // Test Case 3
        expected = 32'h0; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        perform_div(32'h0, 32'h85dd332b, div_op_remu, '1);
        check_result(expected, "div 1234*5678");

        $display("Starting zero divtiplication test, both 0");

                // Test Case 1: 10 * 20
        expected = 32'hFFFFFFFF; // 10 * 20 = 200
        perform_div(32'h0, 32'h0, div_op_div, '1);
        check_result(expected, "div 10*20");
        
        // Test Case 2: 
        expected = 32'hFFFFFFFF; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        perform_div(32'h0, 32'h0, div_op_divu, '1);
        check_result(expected, "div 1234*5678");
        // expected = 32'd7006652; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        // perform_div(32'd1234, 32'd5678, div_op_divh);
        // check_result(expected, "div 1234*5678");
        // Test Case 3:
        expected = 32'h0; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        perform_div(32'h0, 32'h0, div_op_rem, '1);
        check_result(expected, "div 1234*5678");
        // Test Case 3
        expected = 32'h0; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        perform_div(32'h0, 32'h0, div_op_remu, '1);
        check_result(expected, "div 1234*5678");

    endtask

     task test_data_passed ();

        logic [31:0] expected;
        
        $display("Starting data pass through test");
        
        // Test Case 1: 10 * 20
        expected = 32'd2; // 10 * 20 = 200
        perform_div_2(32'd20, 32'd10, div_op_div, '1, 32'h12345678, 32'h80000000, 6'h1, 6'h2, 6'h3, 6'h4);
        check_result_2(expected, 32'h12345678, 32'h80000000, 6'h1, 6'h4, "div 10*20 with instruction check");

        expected = 32'd2; // 10 * 20 = 200
        perform_div_2(32'd20, 32'd10, div_op_div, '1, 32'h56781234, 32'h01010101, 6'h4, 6'h3, 6'h2, 6'h1);
        check_result_2(expected,  32'h56781234, 32'h01010101, 6'h4, 6'h1, "div 10*20 with instruction check");
        
        // // Test Case 2: 
        // expected = 32'h015d867c; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        // perform_div(32'h3b9aca00, 32'h5dd332b, div_op_divh, '1);
        // check_result(expected, "div 1234*5678");
        // // expected = 32'd7006652; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        // // perform_div(32'd1234, 32'd5678, div_op_divh);
        // // check_result(expected, "div 1234*5678");
        // // Test Case 3:
        // expected = 32'hfd11a5af; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        // perform_div(32'h800aca00, 32'h05dd332b, div_op_divhsu, '1);
        // check_result(expected, "div 1234*5678");
        // // Test Case 3
        // expected = 32'h42F43DDA; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        // perform_div(32'h800aca00, 32'h85dd332b, div_op_divhu, '1);
        // check_result(expected, "div 1234*5678");


    endtask

task test_stall (); 

    logic [31:0] expected;
    
    $display("Starting stall test");
    
    // Test Case 1: 10 * 20
    expected = 32'd2; // 10 * 20 = 200
    perform_div_2(32'd20, 32'd10, div_op_div, '1, 32'h12345678, 32'h80000000, 6'h1, 6'h2, 6'h3, 6'h4);
    check_result_2(expected, 32'h12345678, 32'h80000000, 6'h1, 6'h4, "div 10*20 with instruction check");

    expected = 32'd2; // 10 * 20 = 200
    perform_div_2(32'd20, 32'd10, div_op_div, '0, 32'h56781234, 32'h01010101, 6'h4, 6'h3, 6'h2, 6'h1);
    check_result_2(expected, 32'h12345678, 32'h80000000, 6'h1, 6'h4, "div 10*20 with instruction check");

    // Ask Team about this, likely needs to be changed

endtask 

task test_overflow (); 

        logic [31:0] expected;
        
        $display("Starting overflow test");
        
        // Test Case 1:
        expected = 32'h80000000; // Signed division (-2)
        perform_div(32'h80000000, 32'hFFFFFFFF, div_op_div, '1);
        check_result(expected, "test");

        // Test Case 3
        expected = 32'h0; // unsigned remainder
        perform_div(32'h80000000, 32'hFFFFFFFF, div_op_rem, '1);
        check_result(expected, "test");


endtask


 initial begin
        // Set up waveform dumping
        $fsdbDumpfile("div_fu_dump.fsdb");
        $fsdbDumpvars(0, "+all");
        
        $display("Starting DIV testbench");
        
        // Initialize signals
        div_res_fu = '0;
        
        // Initial reset
        rst = 1'b1;
        repeat (2) @(posedge clk);
        rst = 1'b0;
        
        // Run tests
        //test_basic_division(); // Tests all instructions are working
        //test_zero(); // Tests zero divtiplication
        //test_data_passed (); // Tests all data is passed through the IP
        //test_stall (); // Tests stalling
        test_overflow(); 

        
        $display("All FIFO tests completed");
        #10000;
        $finish;
    end

endmodule