module prf_tb;

    timeunit 1ps;
    timeprecision 1ps;

    // Clock generation
    int clock_half_period_ps = 5000; // 10ns clock period

    bit clk;
    bit rst;

    // Clock generation
    always #(clock_half_period_ps) clk = ~clk;

    // DUT parameters
    parameter NUM_PHYS_REGS = 64;
    
    // DUT interface signals
    import rv32i_types::*;
    fu_prf_t fu_prf;
    alu_res_prf_t alu_res_prf;
    mul_res_prf_t mul_res_prf;
    div_res_prf_t div_res_prf;
    prf_alu_res_t prf_alu_res;
    prf_mul_res_t prf_mul_res;
    prf_div_res_t prf_div_res;

    // DUT instantiation
    prf #(
        .NUM_PHYS_REGS(NUM_PHYS_REGS)
    ) dut (
        .clk(clk),
        .rst(rst),
        .fu_prf(fu_prf),
        .alu_res_prf(alu_res_prf),
        .mul_res_prf(mul_res_prf),
        .div_res_prf(div_res_prf),
        .prf_alu_res(prf_alu_res),
        .prf_mul_res(prf_mul_res),
        .prf_div_res(prf_div_res)
    );

    //////////////////////////////////////////
    // Helper functions/tasks
    //////////////////////////////////////////

    // Task for standard cycle
    task standard_cycle();
        begin
            @(posedge clk);
            //#1; // Wait to ensure signals are stable
        end
    endtask

    // Task to reset inputs
    task reset_inputs();
        begin
            fu_prf.rd_paddr = 6'd9;
            fu_prf.rd_data  = '0;
            fu_prf.rd_we    = 1'b0;

            alu_res_prf.alu_rs1_paddr = '0;
            alu_res_prf.alu_rs2_paddr = '0;

            mul_res_prf.mul_rs1_paddr = '0;
            mul_res_prf.mul_rs2_paddr = '0;

            div_res_prf.div_rs1_paddr = '0;
            div_res_prf.div_rs2_paddr = '0;
        end
    endtask

    ////////////////////////////////////////////////
    // Test cases
    ////////////////////////////////////////////////
    
    // Test basic write and read
    task test_basic_write_read();
        begin
            $display("Starting test_basic_write_read...");

            // Write to reg 10 for alu
            fu_prf.rd_paddr = 6'd10;
            fu_prf.rd_data  = 32'hDEADBEEF;
            fu_prf.rd_we    = 1'b1;
            standard_cycle();
            // Turn off write enable and test read from reg 10
            fu_prf.rd_we = 1'b0;
            alu_res_prf.alu_rs1_paddr = 6'd10;
            standard_cycle();
            $display("Write to reg 10, read from ALU RS1: reg[10]=%h, alu_rs1_rdata=%h", 
                dut.data[10], prf_alu_res.alu_rs1_rdata);

            // Write to reg 20 for mul
            fu_prf.rd_paddr = 6'd20;
            fu_prf.rd_data  = 32'h12345678;
            fu_prf.rd_we    = 1'b1;
            standard_cycle();
            // Turn off write enable and test read from reg 20
            fu_prf.rd_we = 1'b0;
            mul_res_prf.mul_rs1_paddr = 6'd20;
            standard_cycle();
            $display("Write to reg 10, read from MUL RS1: reg[10]=%h, mul_rs1_rdata=%h", 
                dut.data[20], prf_mul_res.mul_rs1_rdata);

            // Write to reg 30 for div
            fu_prf.rd_paddr = 6'd30;
            fu_prf.rd_data  = 32'hCAFEBABE;
            fu_prf.rd_we    = 1'b1;
            standard_cycle();
            // Turn off write enable and test read from reg 20
            fu_prf.rd_we = 1'b0;
            div_res_prf.div_rs1_paddr = 6'd30;
            standard_cycle();
            $display("Write to reg 10, read from DIV RS1: reg[10]=%h, div_rs1_rdata=%h", 
                dut.data[30], prf_div_res.div_rs1_rdata);
        end
    endtask

    // Try to write to reg 0 (x0)
    task test_read_reg_zero();
        begin
            $display("Starting test_read_reg_zero...");

            // Write to reg 0 (x0)
            fu_prf.rd_paddr = 6'd0;
            fu_prf.rd_data  = 32'hFFFFFFFF;
            fu_prf.rd_we    = 1'b1;
            standard_cycle();

            // Turn off write enable and test read from reg 0 with all fu
            fu_prf.rd_we = 1'b0;
            alu_res_prf.alu_rs1_paddr = 6'd0;
            mul_res_prf.mul_rs1_paddr = 6'd0;
            div_res_prf.div_rs1_paddr = 6'd0;
            standard_cycle();
            $display("After write attempt to reg 0, reading zero register:");
            $display("  reg[0]=%h", dut.data[0]);
            $display("  alu_rs1_rdata=%h", prf_alu_res.alu_rs1_rdata);
            $display("  mul_rs1_rdata=%h", prf_mul_res.mul_rs1_rdata);
            $display("  div_rs1_rdata=%h", prf_div_res.div_rs1_rdata);
        end
    endtask

    // Test multiple reads
    task test_multiple_reads();
        begin
            $display("Starting test_multiple_reads...");

            // Write values to regs
            fu_prf.rd_paddr = 6'd5;
            fu_prf.rd_data  = 32'h11111111;
            fu_prf.rd_we    = 1'b1;
            standard_cycle();

            fu_prf.rd_paddr = 6'd10;
            fu_prf.rd_data  = 32'h22222222;
            fu_prf.rd_we    = 1'b1;
            standard_cycle();

            fu_prf.rd_paddr = 6'd15;
            fu_prf.rd_data  = 32'h33333333;
            fu_prf.rd_we    = 1'b1;
            standard_cycle();

            fu_prf.rd_paddr = 6'd20;
            fu_prf.rd_data  = 32'h44444444;
            fu_prf.rd_we    = 1'b1;
            standard_cycle();

            fu_prf.rd_paddr = 6'd25;
            fu_prf.rd_data  = 32'h55555555;
            fu_prf.rd_we    = 1'b1;
            standard_cycle();
            
            fu_prf.rd_paddr = 6'd30;
            fu_prf.rd_data  = 32'h66666666;
            fu_prf.rd_we    = 1'b1;
            standard_cycle();

            // Read from multiple registers
            fu_prf.rd_we = 1'b0;
            alu_res_prf.alu_rs1_paddr = 6'd5;
            alu_res_prf.alu_rs2_paddr = 6'd10;
            mul_res_prf.mul_rs1_paddr = 6'd15;
            mul_res_prf.mul_rs2_paddr = 6'd20;
            div_res_prf.div_rs1_paddr = 6'd25;
            div_res_prf.div_rs2_paddr = 6'd30;
            standard_cycle();

            $display("Read from multiple registers:");
            $display("alu_rs1_rdata(reg 5)=%h", prf_alu_res.alu_rs1_rdata);
            $display("alu_rs2_rdata(reg 10)=%h", prf_alu_res.alu_rs2_rdata);
            $display("mul_rs1_rdata(reg 15)=%h", prf_mul_res.mul_rs1_rdata);
            $display("mul_rs2_rdata(reg 20)=%h", prf_mul_res.mul_rs2_rdata);
            $display("div_rs1_rdata(reg 25)=%h", prf_div_res.div_rs1_rdata);
            $display("div_rs2_rdata(reg 30)=%h", prf_div_res.div_rs2_rdata);
        end
    endtask

    // Test forwarding
    task test_forwarding();
        begin
            $display("Starting test_forwarding...");

            fu_prf.rd_paddr = 6'd21;
            fu_prf.rd_data  = 32'hC001D00D;
            fu_prf.rd_we    = 1'b1;
            standard_cycle();

            // Read and write in same cycle
            fu_prf.rd_paddr = 6'd21;
            fu_prf.rd_data  = 32'hBEEFCAFE;
            fu_prf.rd_we    = 1'b1;
            alu_res_prf.alu_rs1_paddr = 6'd21;
            alu_res_prf.alu_rs2_paddr = 6'd21;
            mul_res_prf.mul_rs1_paddr = 6'd21;
            standard_cycle();

            $display("Forwarding test:");
            $display("  reg[21]=%h", dut.data[21]); // should be BEEFCAFE
            $display("  alu_rs1_rdata=%h", prf_alu_res.alu_rs1_rdata); // should be BEEFCAFE
            $display("  alu_rs2_rdata=%h", prf_alu_res.alu_rs2_rdata); // should be BEEFCAFE
            $display("  mul_rs1_rdata=%h", prf_mul_res.mul_rs1_rdata); // should be BEEFCAFE

            fu_prf.rd_we = 1'b0;
            standard_cycle();

            $display("After write disable:");
            $display("  reg[21]=%h", dut.data[21]); // should be BEEFCAFE
        end
    endtask

    ///////////////////////////////////////////
    // Main Test Sequence
    ///////////////////////////////////////////
    initial begin
        // Set up waveform dumping
        $fsdbDumpfile("prf_dump.fsdb");
        $fsdbDumpvars(0, "+all");

        $display("Starting prf testbench");

        // Input reset
        reset_inputs();

        // Initial reset
        rst = 1'b1;
        repeat (2) @(posedge clk);
        rst = 1'b0;

        // Run tests
        test_basic_write_read();
        test_read_reg_zero();
        test_multiple_reads();
        test_forwarding();

        $display("All prf tests completed");
        #10000;
        $finish;
    end

endmodule