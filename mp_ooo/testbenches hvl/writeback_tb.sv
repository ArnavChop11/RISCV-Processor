module writeback_tb;

    timeunit 1ps;
    timeprecision 1ps;

    // Clock generation
    int clock_half_period_ps = 5000; // 10ns clock period

    bit clk;
    bit rst;

    // Clock generation
    always #(clock_half_period_ps) clk = ~clk;

    // DUT parameters
    parameter PHYS_REG_COUNT = 64;
    parameter ROB_DEPTH = 16;
    parameter NUM_FU = 3;

    // DUT interface signals
    import rv32i_types::*;
    fu_cdb_t alu_fu_cdb;
    fu_cdb_t mul_fu_cdb;
    fu_cdb_t div_fu_cdb;
    fu_prf_t fu_prf;
    cdb_t cdb;

    // DUT instantiation
    writeback #(
        .PHYS_REG_COUNT(PHYS_REG_COUNT),
        .ROB_DEPTH(ROB_DEPTH),
        .NUM_FU(NUM_FU)
    ) dut (
        .clk(clk),
        .rst(rst),
        .alu_fu_cdb(alu_fu_cdb),
        .mul_fu_cdb(mul_fu_cdb),
        .div_fu_cdb(div_fu_cdb),
        .fu_prf(fu_prf),
        .cdb(cdb)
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

    // typedef struct packed {
    //     logic   [31:0]                      pc;
    //     logic   [31:0]                      inst;
    //     logic   [31:0]                      rd_data;
    //     logic   [$clog2(NUM_PHYS_REGS)-1:0] rd_paddr;
    //     logic   [$clog2(NUM_PHYS_REGS)-1:0] rob_idx;
    //     logic                               valid;
    // } fu_cdb_t;

    // Task to set a functional unit's CDB values
    task set_fu_cdb(
        ref fu_cdb_t fu_cdb,
        input logic [31:0] pc,
        input logic [31:0] inst,
        input logic [31:0] rd_data,
        input logic [$clog2(NUM_PHYS_REGS)-1:0] rd_paddr,
        input logic [$clog2(ROB_DEPTH)-1:0] rob_idx,
        input logic valid
    );
        begin
            fu_cdb.pc = pc;
            fu_cdb.inst = inst;
            fu_cdb.rd_data = rd_data;
            fu_cdb.rd_paddr = rd_paddr;
            fu_cdb.rob_idx = rob_idx;
            fu_cdb.valid = valid;
        end
    endtask

    // Task to reset all functional unit CDB inputs
    task reset_all_fu_cdb();
        begin
            set_fu_cdb(alu_fu_cdb, 32'h0, 32'h0, 32'h0, 6'h0, 6'h0, 1'b0);
            set_fu_cdb(mul_fu_cdb, 32'h0, 32'h0, 32'h0, 6'h0, 6'h0, 1'b0);
            set_fu_cdb(div_fu_cdb, 32'h0, 32'h0, 32'h0, 6'h0, 6'h0, 1'b0);
        end
    endtask

    ////////////////////////////////////////////////
    // Test cases
    ////////////////////////////////////////////////

    // Test single fu at a time
    task test_single_fu();
        begin
            $display("Starting single functional unit test...");

            // Test ALU functional unit
            reset_all_fu_cdb();
            set_fu_cdb(alu_fu_cdb, 32'h1000, 32'h12345678, 32'hdeadbeef, 6'd10, 4'd1, 1'b1);
            standard_cycle();
            standard_cycle();
            $display("ALU only: CDB valid=%b, CDB paddr=%0d, CDB data=%h, CDB rob_idx=%0d", 
                     cdb.cdb_valid, cdb.cdb_paddr, cdb.cdb_data, cdb.cdb_rob_idx);
            $display("PRF write enable=%b, PRF paddr=%0d, PRF data=%h", 
                     fu_prf.rd_we, fu_prf.rd_paddr, fu_prf.rd_data);

            // Test MUL functional unit
            reset_all_fu_cdb();
            set_fu_cdb(mul_fu_cdb, 32'h2000, 32'h87654321, 32'hcafebabe, 6'd20, 4'd2, 1'b1);
            standard_cycle();
            $display("MUL only: CDB valid=%b, CDB paddr=%0d, CDB data=%h, CDB rob_idx=%0d", 
                     cdb.cdb_valid, cdb.cdb_paddr, cdb.cdb_data, cdb.cdb_rob_idx);
            $display("PRF write enable=%b, PRF paddr=%0d, PRF data=%h",
                     fu_prf.rd_we, fu_prf.rd_paddr, fu_prf.rd_data);

            // Test DIV functional unit
            reset_all_fu_cdb();
            set_fu_cdb(div_fu_cdb, 32'h3000, 32'hdeadbeef, 32'hcafebabe, 6'd30, 4'd3, 1'b1);
            standard_cycle();
            $display("DIV only: CDB valid=%b, CDB paddr=%0d, CDB data=%h, CDB rob_idx=%0d", 
                     cdb.cdb_valid, cdb.cdb_paddr, cdb.cdb_data, cdb.cdb_rob_idx);
            $display("PRF write enable=%b, PRF paddr=%0d, PRF data=%h",
                     fu_prf.rd_we, fu_prf.rd_paddr, fu_prf.rd_data);

            // Test no valid input
            reset_all_fu_cdb();
            standard_cycle();
            $display("No valid input: CDB valid=%b", cdb.cdb_valid);
        end
    endtask

    // Test arbitration
    task test_arbitration();
        begin
            $display("Starting arbitration test...");

            reset_all_fu_cdb();
            // Comment out for different priorities
            set_fu_cdb(alu_fu_cdb, 32'h1000, 32'h12345678, 32'hdeadbeee, 6'd11, 4'd1, 1'b1);
            set_fu_cdb(mul_fu_cdb, 32'h2000, 32'h87654321, 32'hcafebabd, 6'd22, 4'd2, 1'b1);
            set_fu_cdb(div_fu_cdb, 32'h3000, 32'hdeadbeef, 32'hcafebabc, 6'd33, 4'd3, 1'b1);
            standard_cycle();
            $display("All FU: CDB valid=%b, CDB paddr=%0d, CDB data=%h, CDB rob_idx=%0d", 
                     cdb.cdb_valid, cdb.cdb_paddr, cdb.cdb_data, cdb.cdb_rob_idx);
            $display("PRF write enable=%b, PRF paddr=%0d, PRF data=%h",
                     fu_prf.rd_we, fu_prf.rd_paddr, fu_prf.rd_data);

            reset_all_fu_cdb();
            // Comment out for different priorities
            //set_fu_cdb(alu_fu_cdb, 32'h1000, 32'h12345678, 32'hdeadbeef, 6'd11, 4'd1, 1'b1);
            //set_fu_cdb(mul_fu_cdb, 32'h2000, 32'h87654321, 32'hcafebabe, 6'd22, 4'd2, 1'b1);
            //set_fu_cdb(div_fu_cdb, 32'h3000, 32'hdeadbeef, 32'hcafebabe, 6'd33, 4'd3, 1'b1);
            standard_cycle();
            $display("All FU: CDB valid=%b, CDB paddr=%0d, CDB data=%h, CDB rob_idx=%0d", 
                     cdb.cdb_valid, cdb.cdb_paddr, cdb.cdb_data, cdb.cdb_rob_idx);
            $display("PRF write enable=%b, PRF paddr=%0d, PRF data=%h",
                     fu_prf.rd_we, fu_prf.rd_paddr, fu_prf.rd_data);
        end
    endtask

    ///////////////////////////////////////////
    // Main Test Sequence
    ///////////////////////////////////////////
    initial begin
        // Set up waveform dumping
        $fsdbDumpfile("writeback_dump.fsdb");
        $fsdbDumpvars(0, "+all");

        $display("Starting writeback testbench");

        // Initial reset
        rst = 1'b1;
        repeat (2) @(posedge clk);
        rst = 1'b0;

        // Run tests
        test_single_fu();
        test_arbitration();

        $display("All writeback tests completed");
        #10000;
        $finish;
    end

endmodule
