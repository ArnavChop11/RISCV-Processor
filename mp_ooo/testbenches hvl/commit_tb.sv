module commit_tb;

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
    parameter ROB_SIZE = 16;

    // DUT interface signals
    import rv32i_types::*;
    rob_cm_t rob_cm;
    rob_rat_t rob_rat; //wrong name?

    // DUT instantiation
    commit #(
        .PHYS_REG_COUNT(PHYS_REG_COUNT),
        .ROB_SIZE(ROB_SIZE)
    ) dut (
        .clk(clk),
        .rst(rst),
        .rob_cm(rob_cm),
        .rob_rat(rob_rat)
    );

    //////////////////////////////////////////
    // Helper functions/tasks
    //////////////////////////////////////////

    // Task to provide a standard cycle
    task standard_cycle(
        input logic do_commit,
        input logic use_rd_committed,
        input logic [4:0] rd_addr_committed,
        input logic [$clog2(PHYS_REG_COUNT)-1:0] rd_paddr_committed
    );
        begin
            rob_cm.do_commit = do_commit;
            rob_cm.use_rd_committed = use_rd_committed;
            rob_cm.rd_addr_committed = rd_addr_committed;
            rob_cm.rd_paddr_committed = rd_paddr_committed;

            @(posedge clk);
            //#1; // Wait to ensure signals are stable
        end
    endtask

    //////////////////////////////////////////
    // Test cases
    //////////////////////////////////////////

    // Basic commit test
    task test_basic_commit();
        begin
            $display("Starting basic commit test...");

            // Instruction that writes to rd
            // do_commit, use_rd_commited, rd_addr_commited, rd_paddr_commited
            standard_cycle(1'b1, 1'b1, 5'd5, 6'd20);
            // Verify outputs
            $display("Commit w/ reg write: do_commit=%b, rd_commited=%d, rd_paddr_committed=%d, free_rd_valid=%b, free_rd_paddr=%d",
                rob_rat.do_commit, rob_rat.rd_committed, rob_rat.rd_paddr_committed,
                rob_rat.free_rd_valid, rob_rat.free_rd_paddr);

            // Instruction that does not write to rd
            standard_cycle(1'b1, 1'b0, 5'd0, 6'd0);
            // Verify outputs
            $display("Commit w/o reg write: do_commit=%b, rd_commited(don't care)=%d, rd_paddr_committed(don't care)=%d, free_rd_valid=%b, free_rd_paddr(don't care)=%d",
                rob_rat.do_commit, rob_rat.rd_committed, rob_rat.rd_paddr_committed,
                rob_rat.free_rd_valid, rob_rat.free_rd_paddr);

            // No commit
            standard_cycle(1'b0, 1'b0, 5'd0, 6'd0);
            // Verify outputs
            $display("No commit: do_commit=%b, rd_commited(don't care)=%d, rd_paddr_committed(don't care)=%d, free_rd_valid=%b, free_rd_paddr(don't care)=%d",
                rob_rat.do_commit, rob_rat.rd_committed, rob_rat.rd_paddr_committed,
                rob_rat.free_rd_valid, rob_rat.free_rd_paddr);
        end
    endtask

    // Multiple commits test
    task test_multiple_commits();
        begin
            $display("Starting multiple commits test...");

            // Commit multiple instructions
            for (int i = 0; i < 5; i++) begin
                standard_cycle(1'b1, 1'b1, 5'd10 + i, 6'd15 + i);
                $display("Commit w/ reg write: do_commit=%b, rd_commited=%d, rd_paddr_committed=%d, free_rd_valid=%b, free_rd_paddr=%d",
                rob_rat.do_commit, rob_rat.rd_committed, rob_rat.rd_paddr_committed,
                rob_rat.free_rd_valid, rob_rat.free_rd_paddr);
            end
        end
    endtask

    //////////////////////////////////////////
    // Main Test Sequence
    //////////////////////////////////////////

    initial begin
        // Set up waveform dumping
        $fsdbDumpfile("commit_dump.fsdb");
        $fsdbDumpvars(0, "+all");

        $display("Starting commit testbench");

        // Initial reset
        rst = 1'b1;
        repeat (2) @(posedge clk);
        rst = 1'b0;

        // Run tests
        test_basic_commit();
        test_multiple_commits();

        $display("All commit tests completed");
        #10000;
        $finish;
    end

endmodule