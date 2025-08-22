// module mul_fu_tb;

//     timeunit 1ps;
//     timeprecision 1ps;

//     int clock_half_period_ps = 5000;

//     bit clk;
//     bit rst;

//     always #(clock_half_period_ps) clk = ~clk;

//     // DUT interface signals
//     // logic en;
//     // logic [31:0] a;
//     // logic [31:0] b;
//     // logic [2:0] funct3;
//     // logic [31:0] product;

//    import rv32i_types::*; 

//    mul_res_fu_t mul_in;
//    fu_cdb_t mul_out;
//    cdb_fu_t mul_status; // Determins if mul fu is ready

//     mul_fu dut(
//         .clk(clk),
//         .rst(rst),
//         .mul_res_fu(mul_in),
//         .mul_fu_cdb(mul_out),
//         .cdb_mul_fu(mul_status)
//     );

// task test (
//             input   logic [31:0]    inst,
//             input   logic [31:0]    pc,
//             input   logic [5:0] rd_paddr,
//             input   logic [5:0] rs1_paddr,
//             input   logic [5:0] rs2_paddr,
//             input   logic [31:0]    rs1_data,
//             input   logic [31:0]    rs2_data,
//             input   logic [3:0] rob_idx,
//             input logic [1:0] mul_op 
//             //input logic valid_inst,
//             //input logic ready 

// );
//     begin
//        mul_in.inst = inst;
//        mul_in.pc = pc;
//        mul_in.rd_paddr = rd_paddr;
//        mul_in.rs1_paddr = rs1_paddr;
//        mul_in.rs2_paddr = rs2_paddr; 
//        mul_in.rs1_data = rs1_data;
//        mul_in.rs2_data = rs2_data;
//        mul_in.rob_idx = rob_idx;
//        mul_in.mul_ctrl_word.mul_op = mul_ops'(mul_op);
//        mul_in.mul_ctrl_word.valid_inst = '1; 
//        mul_status.ready = '1;
//     end
// endtask

// // Test Function Order
// // test(instruction, pc, rd_paddr, rs1_paddr, rs2_paddr, rs1_data, rs2_data, rob_idx, mul_op, valid_inst, ready);

// // Testing mul operation with two positive numbers, both are signed
// task mul_test_pos ();
//     begin
//         logic signed [31:0] rand_a, rand_b; // Want to test two signed values
//         logic signed [63:0] expected_val; 

//         rand_a = $urandom_range(1, 100);
//         rand_b = $urandom_range(1, 100);

//         //expected_val = (rand_a * rand_b); // Just does the multiplication
//         //expected_val = $signed({rand_a}) * $signed({rand_b});
//         expected_val = $signed({{32{rand_a[31]}}, rand_a}) * $signed({{32{rand_b[31]}}, rand_b}); // Double check if logic is correct, may just resort to waveform debugging

//         $display("Basic Test with a=%0d and b=%0d", rand_a, rand_b); 
//         test( 'x, 'x, 'x, 'x, 'x, rand_a, rand_b, 'x, mul_op_mul);

//         if (mul_out.rd_data !== expected_val[31:0]) begin
//             $display("Error: Expected %0d, got %0d", expected_val[31:0], mul_out.rd_data);
//         end else begin
//             $display("Success: Expected %0d, got %0d", expected_val[31:0], mul_out.rd_data);
//         end
//     end
// endtask
// // ///////////////////////////////////////////////////////////////////////
// // task mul_test_neg ();
// //     begin
// //         logic signed [31:0] rand_a, rand_b; // Want to test two signed values
// //         logic signed [31:0] expected_val; 

// //         rand_a = $urandom_range(-100, -1);
// //         rand_b = $urandom_range(-100, -1);

// //         expected_val = rand_a * rand_b; // Just does the multiplication

// //         $display("Basic Test with a=%0d and b=%0d", rand_a, rand_b); 
// //         test( 'x, 'x, 'x, 'x, 'x, rand_a, rand_b, 'x, mul_op_mul, '1, '1);

// //         if (mul_out.rd_data !== expected_val) begin
// //             $display("Error: Expected %0d, got %0d", expected_val, mul_out.rd_data);
// //         end else begin
// //             $display("Success: Expected %0d, got %0d", expected_val, mul_out.rd_data);
// //         end
// //     end
// // endtask
// // //////////////////////////////////////////////////////////////////////
// // task mul_test_mix ();
// //     begin
// //         logic signed [31:0] rand_a, rand_b; // Want to test two signed values
// //         logic signed [31:0] expected_val; 

// //         rand_a = $urandom_range(-100, -1);
// //         rand_b = $urandom_range(1, 100);

// //         expected_val = rand_a * rand_b; // Just does the multiplication

// //         $display("Basic Test with a=%0d and b=%0d", rand_a, rand_b); 
// //         test( 'x, 'x, 'x, 'x, 'x, rand_a, rand_b, 'x, mul_op_mul, '1, '1);

// //         if (mul_out.rd_data !== expected_val) begin
// //             $display("Error: Expected %0d, got %0d", expected_val, mul_out.rd_data);
// //         end else begin
// //             $display("Success: Expected %0d, got %0d", expected_val, mul_out.rd_data);
// //         end
// //     end
// // endtask
// // //////////////////////////////////////////////////////////////////////
// // task mulh_test ();
// //     begin
// //         logic signed [31:0] rand_a, rand_b; // Want to test two signed values
// //         logic signed [31:0] expected_val; 

// //         rand_a = $urandom_range(1, 100);
// //         rand_b = $urandom_range(1, 100);

// //         expected_val = rand_a * rand_b; // Just does the multiplication

// //         $display("Basic Test with a=%0d and b=%0d", rand_a, rand_b); 
// //         test( 'x, 'x, 'x, 'x, 'x, rand_a, rand_b, 'x, mul_op_mulh, '1, '1);

// //         if (mul_out.rd_data !== expected_val) begin
// //             $display("Error: Expected %0d, got %0d", expected_val, mul_out.rd_data);
// //         end else begin
// //             $display("Success: Expected %0d, got %0d", expected_val, mul_out.rd_data);
// //         end
// //     end
// // endtask
// // /////////////////////////////////////////////////////////////////////
// // task mulhsu_test ();
// //     begin
// //         logic signed [31:0] rand_a, rand_b; // Want to test two signed values
// //         logic signed [31:0] expected_val; 

// //         rand_a = $urandom_range(1, 100);
// //         rand_b = $urandom_range(1, 100);

// //         expected_val = rand_a * rand_b; // Just does the multiplication

// //         $display("Basic Test with a=%0d and b=%0d", rand_a, rand_b); 
// //         test( 'x, 'x, 'x, 'x, 'x, rand_a, rand_b, 'x, mul_op_mulhu, '1, '1);

// //         if (mul_out.rd_data !== expected_val) begin
// //             $display("Error: Expected %0d, got %0d", expected_val, mul_out.rd_data);
// //         end else begin
// //             $display("Success: Expected %0d, got %0d", expected_val, mul_out.rd_data);
// //         end
// //     end
// // endtask
// // //////////////////////////////////////////////////////////////////
// // task msb_test ();
// //     begin
// //         // logic signed [31:0] rand_a, rand_b; // Want to test two signed values
// //          logic signed [63:0] expected_val; 

// //         // rand_a = $urandom_range(1, 100);
// //         // rand_b = $urandom_range(1, 100);

// //         logic signed [31:0] a, b; // Want to test two signed values
// //         a = 32'hF0000000; //Both MSB are 1, testing to see if issue with tc signal
// //         b = 32'h80000000;

// //         expected_val = a * b; // Just does the multiplication

// //         $display("Basic Test with a=%0d and b=%0d", a, b); 
// //         test( 'x, 'x, 'x, 'x, 'x, a, b, 'x, mul_op_mulhu, '1, '1);

// //         if (mul_out.rd_data !== expected_val) begin
// //             $display("Error: Expected %0d, got %0d", expected_val, mul_out.rd_data);
// //         end else begin
// //             $display("Success: Expected %0d, got %0d", expected_val, mul_out.rd_data);
// //         end
// //     end
// // endtask
// // //////////////////////////////////////////////////////////////////
// // task zero_test ();
// //     begin
// //         // logic signed [31:0] rand_a, rand_b; // Want to test two signed values
// //         logic signed [63:0] expected_val; 

// //         // rand_a = $urandom_range(1, 100);
// //         // rand_b = $urandom_range(1, 100);

// //         logic signed [31:0] a, b; // Want to test two signed values
// //         a = '0; 
// //         b = 32'h80000000;

// //         expected_val = '0; // Just does the multiplication

// //         $display("Basic Test with a=%0d and b=%0d", a, b); 
// //         test( 'x, 'x, 'x, 'x, 'x, a, b, 'x, mul_op_mulhu, '1, '1);

// //         if (mul_out.rd_data !== expected_val) begin
// //             $display("Error: Expected %0d, got %0d", expected_val, mul_out.rd_data);
// //         end else begin
// //             $display("Success: Expected %0d, got %0d", expected_val, mul_out.rd_data);
// //         end
// //     end
// // endtask
// //////////////////////////////////////////////////////////////////
// initial begin
//         // Set up waveform dumping
//         $fsdbDumpfile("mul_dump.fsdb");
//         $fsdbDumpvars(0, "+all");
        
//         $display("Starting Mul testbench");
        
//         // Initialize signals
//         mul_in = '0; 
//         // Initial reset
//         rst = 1'b1;
//         repeat (2) @(posedge clk);
//         rst = 1'b0;

//         for (int i = 0; i < 10; i++) begin
//                 $display("Running basic test number: %0d", i);
//                 mul_test_pos();
//                 //repeat(2) @(posedge clk); // Could be useful to add a delay between tests since pipelined
//         end

//         $display("All MUL tests completed");
//         #10000;
//         $finish;
//     end

// endmodule
//////////////////////////////////////////////////////////////////////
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

    // DUT instantiation
    mul_fu dut (
        .clk(clk),
        .rst(rst),
        .mul_res_fu(mul_res_fu),
        .mul_fu_cdb(mul_fu_cdb),
        .cdb_mul_fu(mul_status)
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
        input logic [31:0] inst = 32'h12345678, //doesn't matter since we are not decoding
        input logic [31:0] pc = 32'h80000000,
        input logic [5:0] rd_paddr = 6'h1,
        input logic [5:0] rs1_paddr = 6'h2,
        input logic [5:0] rs2_paddr = 6'h3
        //input logic ready = '1; 
    );
        begin
            // input signals
            mul_res_fu.rs1_data = rs1_data;
            mul_res_fu.rs2_data = rs2_data;
            mul_res_fu.pc = pc;
            mul_res_fu.inst = inst;
            mul_res_fu.rd_paddr = rd_paddr;
            mul_res_fu.rs1_paddr = rs1_paddr;
            mul_res_fu.rs2_paddr = rs2_paddr;

            // Set control word
            mul_res_fu.mul_ctrl_word = 'x;
            mul_res_fu.mul_ctrl_word.mul_op = op;
            mul_res_fu.mul_ctrl_word.valid_inst = 1'b1;
            mul_status.ready = '1;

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

    // Test cases (Testing just all mult instructions)
    task test_basic_multiplication();
        logic [31:0] expected;
        
        $display("Starting basic multiplication test");
        
        // Test Case 1: 10 * 20
        expected = 32'd200; // 10 * 20 = 200
        perform_mul(32'd10, 32'd20, mul_op_mul);
        check_result(expected, "MUL 10*20");
        
        // Test Case 2: 
        expected = 32'h015d867c; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        perform_mul(32'h3b9aca00, 32'h5dd332b, mul_op_mulh);
        check_result(expected, "MUL 1234*5678");
        // expected = 32'd7006652; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        // perform_mul(32'd1234, 32'd5678, mul_op_mulh);
        // check_result(expected, "MUL 1234*5678");
        // Test Case 3:
        expected = 32'hfd11a5af; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        perform_mul(32'h800aca00, 32'h05dd332b, mul_op_mulhsu);
        check_result(expected, "MUL 1234*5678");
        // Test Case 3
        expected = 32'h42F43DDA; // 1234 * 5678 = 7006652 (0x9FD0C0 in the lower 32 bits)
        perform_mul(32'h800aca00, 32'h85dd332b, mul_op_mulhu);
        check_result(expected, "MUL 1234*5678");
    endtask

    // Main test sequence
    initial begin
        // Set up waveform dumping
        $fsdbDumpfile("mul_fu_dump.fsdb");
        $fsdbDumpvars(0, "+all");
        
        $display("Starting FIFO testbench");
        
        // Initialize signals
        mul_res_fu = '0;
        
        // Initial reset
        rst = 1'b1;
        repeat (2) @(posedge clk);
        rst = 1'b0;
        
        // Run tests
        test_basic_multiplication();
        // test_basic_fifo();
        // test_fifo_empty();
        // test_fifo_full();
        // test_fifo_wraparound();
        // test_simultaneous_enq_deq();
        
        $display("All FIFO tests completed");
        #10000;
        $finish;
    end

endmodule
