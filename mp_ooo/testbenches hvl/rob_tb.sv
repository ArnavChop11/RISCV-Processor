module rob_tb;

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
    parameter ROB_DEPTH = 16;

    // DUT interface signals
    import rv32i_types::*;
    cdb_t cdb;
    rat_rob_t rat_rob;
    rob_id_t rob_id;
    rob_cm_t rob_cm;

    // DUT instantiation
    rob #(
        .NUM_PHYS_REGS(NUM_PHYS_REGS),
        .ROB_DEPTH(ROB_DEPTH)
    ) dut (
        .clk(clk),
        .rst(rst),
        .cdb(cdb),
        .rat_rob(rat_rob),
        .rob_id(rob_id),
        .rob_cm(rob_cm)
    );

    //////////////////////////////////////////
    // Helper functions/tasks
    //////////////////////////////////////////
    // cdb_rob_index should be cdb.cdb_rob_idx
    // cdb_paddr should be cdb.cdb_paddr
    // valid should be rob_entry_valid
    // completed should be complete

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
            cdb.cdb_paddr = '0;
            cdb.cdb_data  = '0;
            cdb.cdb_valid = '0;
            cdb.cdb_rob_idx = '0;

            rat_rob.rd_paddr = '0;
            rat_rob.rd_addr = '0;
            rat_rob.use_rd = 1'b0;
            rat_rob.rat_entry_valid = 1'b0;
        end
    endtask

    // Task to add an entry to ROB
    task add_entry(
        input logic [4:0] rd_addr,
        input logic [$clog2(NUM_PHYS_REGS)-1:0] rd_paddr,
        input logic use_rd
    );
        begin
            rat_rob.rd_addr = rd_addr;
            rat_rob.rd_paddr = rd_paddr;
            rat_rob.use_rd = use_rd;
            rat_rob.rat_entry_valid = 1'b1;

            standard_cycle();

            rat_rob.rat_entry_valid = 1'b0;
        end
    endtask

    // Task to complete an entry in ROB
    task complete_entry(
        input logic [$clog2(ROB_DEPTH)-1:0] rob_idx,
        input logic [$clog2(NUM_PHYS_REGS)-1:0] rd_paddr,
        input logic [31:0] rd_data
    );
        begin
            cdb.cdb_rob_idx = rob_idx;
            cdb.cdb_paddr = rd_paddr;
            cdb.cdb_data = rd_data;
            cdb.cdb_valid = 1'b1;

            standard_cycle();

            cdb.cdb_valid = 1'b0;
        end
    endtask

    ////////////////////////////////////////////////
    // Test cases
    ////////////////////////////////////////////////

    // Test basic
    task test_basic();
        begin
            $display("Starting basic test...");

            add_entry(5'd1, 6'd10, 1'b1);
            $display("Added entry 0: rd_addr=%d, rd_paddr=%d, use_rd=%b, rob_idx=%d, rob_full=%b",
                    5'd1, 6'd10, 1'b1, rob_id.rob_idx, rob_id.rob_full);
            assert(dut.rob[0].rd_addr == 5'd1) else $error("Entry 0 rd_addr mismatch: %d != 1", dut.rob[0].rd_addr);
            assert(dut.rob[0].rd_paddr == 6'd10) else $error("Entry 0 rd_paddr mismatch: %d != 10", dut.rob[0].rd_paddr);
            assert(dut.rob[0].use_rd == 1'b1) else $error("Entry 0 use_rd mismatch: %b != 1", dut.rob[0].use_rd);
            assert(dut.rob[0].rob_entry_valid == 1'b1) else $error("Entry 0 should be valid");

            add_entry(5'd2, 6'd20, 1'b1);
            $display("Added entry 1: rd_addr=%d, rd_paddr=%d, use_rd=%b, rob_idx=%d, rob_full=%b",
                    5'd2, 6'd20, 1'b1, rob_id.rob_idx, rob_id.rob_full);
            assert(dut.rob[1].rd_addr == 5'd2) else $error("Entry 1 rd_addr mismatch: %d != 2", dut.rob[1].rd_addr);
            assert(dut.rob[1].rd_paddr == 6'd20) else $error("Entry 1 rd_paddr mismatch: %d != 20", dut.rob[1].rd_paddr);

            add_entry(5'd3, 6'd30, 1'b1);
            $display("Added entry 2: rd_addr=%d, rd_paddr=%d, use_rd=%b, rob_idx=%d, rob_full=%b",
                     5'd3, 6'd30, 1'b1, rob_id.rob_idx, rob_id.rob_full);
            assert(dut.rob[2].rd_addr == 5'd3) else $error("Entry 2 rd_addr mismatch: %d != 3", dut.rob[2].rd_addr);
            assert(dut.rob[2].rd_paddr == 6'd30) else $error("Entry 2 rd_paddr mismatch: %d != 30", dut.rob[2].rd_paddr);

            add_entry(5'd0, 6'd0, 1'b0); // change use_rd bit?
            $display("Added entry 3 (no reg write - x0): rd_addr=%d, rd_paddr=%d, use_rd=%b, rob_idx=%d, rob_full=%b",
                     5'd0, 6'd0, 1'b0, rob_id.rob_idx, rob_id.rob_full);
            assert(dut.rob[3].rd_addr == 5'd0) else $error("Entry 3 rd_addr mismatch: %d != 0", dut.rob[3].rd_addr);
            assert(dut.rob[3].use_rd == 1'b0) else $error("Entry 3 use_rd mismatch: %b != 0", dut.rob[3].use_rd);
        end
    endtask

            logic [4:0] rd_addrs[3] = {5'd5, 5'd6, 5'd7};
            logic [$clog2(NUM_PHYS_REGS)-1:0] rd_paddrs[3] = {6'd15, 6'd16, 6'd17};
            logic [31:0] rd_data[3] = {32'hABCD0001, 32'hABCD0002, 32'hABCD0003};
    // Test completing an entry
    task test_completion_commit();
        begin
            $display("\nStarting completion/commit test...");
            
            add_entry(5'd5, 6'd15, 1'b1);
            add_entry(5'd6, 6'd16, 1'b1);
            add_entry(5'd7, 6'd17, 1'b1);
            
            // Data for test entries
            
            for (int i = 0; i < 3; i++) begin
                // Complete entry
                complete_entry(i, rd_paddrs[i], rd_data[i]);
                $display("Completed entry %0d: rob_idx=%0d, rd_paddr=%d, rd_data=%h", i, i, rd_paddrs[i], rd_data[i]);
                assert(dut.rob[i].complete == 1'b1) else $error("Entry %0d should be marked as complete", i);
                
                // Show commit signals
                standard_cycle();
                $display("Commit signals for entry %0d: do_commit=%b, use_rd_committed=%b, rd_addr_committed=%d, rd_paddr_committed=%d",
                         i, rob_cm.do_commit, rob_cm.use_rd_committed, rob_cm.rd_addr_committed, rob_cm.rd_paddr_committed);
                
                // Check commit signals
                assert(rob_cm.do_commit == 1'b1) else $error("Entry %0d: do_commit should be 1", i);
                assert(rob_cm.use_rd_committed == 1'b1) else $error("Entry %0d: use_rd_committed should be 1", i);
                assert(rob_cm.rd_addr_committed == rd_addrs[i]) else $error("Entry %0d: rd_addr_committed should be %d, got %d", i, rd_addrs[i], rob_cm.rd_addr_committed);
                assert(rob_cm.rd_paddr_committed == rd_paddrs[i]) else $error("Entry %0d: rd_paddr_committed should be %d, got %d", i, rd_paddrs[i], rob_cm.rd_paddr_committed);
            end
            
            standard_cycle();
            $display("Commit signals after all entries committed: do_commit=%b", rob_cm.do_commit);
            assert(rob_cm.do_commit == 1'b0) 
                else $error("do_commit should be 0 after all entries are committed");
        end
    endtask

    // Test for full ROB
    task test_rob_full();
        begin
             $display("\nStarting ROB full test...");
            
            // Fill the ROB
            for (int i = 0; i < ROB_DEPTH; i++) begin
                add_entry(5'd10 + i[4:0], 6'd20 + i[5:0], 1'b1);
                $display("Added entry %0d: rd_addr=%d, rd_paddr=%d, rob_idx=%d, rob_full=%b",
                         i, 5'd10 + i[4:0], 6'd20 + i[5:0], rob_id.rob_idx, rob_id.rob_full);
            end

            // Should be full
            assert(rob_id.rob_full == 1'b1) else $error("ROB should be full after adding %0d entries", ROB_DEPTH);
            assert(dut.count == ROB_DEPTH) else $error("ROB count should be %0d, but is %0d", ROB_DEPTH, dut.count);

            // Add entry when full
            add_entry(5'd31, 6'd63, 1'b1);
            $display("Attempted to add when full: rob_idx=%d, rob_full=%b", rob_id.rob_idx, rob_id.rob_full);
            assert(dut.count == ROB_DEPTH) else $error("ROB count should still be %0d", ROB_DEPTH);

            // Complete some entries
            for (int i = 0; i < 5; i++) begin
                complete_entry(i, 6'd20 + i[5:0], 32'hAAAA0000 + i);
                $display("Completed entry %0d: rob_idx=%d, rd_paddr=%d", i, i, 6'd20 + i[5:0]);
            end
            for (int i = 0; i < 10; i++) begin
                standard_cycle();
                $display("Cycle %0d - Commit: do_commit=%b, rob_full=%b", 
                         i, rob_cm.do_commit, rob_id.rob_full);
            end
        end
    endtask

    // Test for wraparound
    // need to finish
    int expected_tail = 0;
    int idx = 0;
    task test_wraparound();
        begin
            $display("\nStarting wraparound test...");

            // Reset ROB
            rst = 1'b1;
            standard_cycle();
            rst = 1'b0;
            reset_inputs();

            // Fill ROB halfway
            for (int i = 0; i < ROB_DEPTH/2; i++) begin
                add_entry(5'd1 + i[4:0], 6'd10 + i[5:0], 1'b1);
            end

            // Mark all as complete
            for (int i = 0; i < ROB_DEPTH/2; i++) begin
                complete_entry(i, 6'd10 + i[5:0], 32'hABCD0000 + i);
            end

            // Commit cyles
            for (int i = 0; i < ROB_DEPTH/2 + 2; i++) begin
                standard_cycle();
            end
            $display("After commits, rob_idx=%d", rob_id.rob_idx);

            // Add more entries + wrap around
            for (int i = 0; i < ROB_DEPTH/2 + 2; i++) begin
                add_entry(5'd20 + i[4:0], 6'd40 + i[5:0], 1'b1);
                $display("Added entry after commits: rd_addr=%d, rd_paddr=%d, rob_idx=%d", 5'd20 + i[4:0], 6'd40 + i[5:0], rob_id.rob_idx);
                
                // Check for wraparound
                if (i >= ROB_DEPTH/2) begin
                    expected_tail = i + 1 - ROB_DEPTH/2;
                    // assert(dut.tail == expected_tail) else $error("Tail should have wrapped around to %0d, but is %0d", expected_tail, dut.tail);
                    $display("Expected tail: %0d, Actual tail: %0d", expected_tail, dut.tail);
                end
            end

            // Complete entries after wraparound
            for (int i = 0; i < ROB_DEPTH/2 + 2; i++) begin
                idx = (ROB_DEPTH/2 + i) % ROB_DEPTH;
                complete_entry(idx, 6'd40 + i[5:0], 32'hBBBB0000 + i);
                $display("Completed entry after wraparound: rob_idx=%d, rd_paddr=%d", idx, 6'd40 + i[5:0]);
            end

            // Commit cycles with wraparound
            // for (int i = 0; i < ROB_DEPTH/2 + 4; i++) begin
            //     standard_cycle();
            //     $display("Cycle %0d after wraparound - Commit: do_commit=%b, rd_addr_committed=%d", 
            //              i, rob_cm.do_commit, rob_cm.rd_addr_committed);
            // end
        end
    endtask

    ////////////////////////////////////////////////
    // Property assertions
    ////////////////////////////////////////////////
    // tryna learn dis shit (aka a global assertion for this testbench)
    // |=> on next clock cycle vs |-> on same clock cycle
    // $past(singal_name, $ of clock cycles before)

    // Check that rob_full is 1 when count == ROB_DEPTH
    property rob_full_when_count_max;
        @(posedge clk) disable iff (rst)
        (dut.count == ROB_DEPTH) |-> rob_id.rob_full;
    endproperty
    
    // Check that rob_empty is 0 when count == 0
    property rob_empty_when_count_zero;
        @(posedge clk) disable iff (rst)
        (dut.count == 0) |-> dut.rob_empty;
    endproperty
    
    // Check that tail increments or wraps around
    property tail_increments_on_add;
        @(posedge clk) disable iff (rst)
        (rat_rob.rat_entry_valid && !rob_id.rob_full) |-> 
            (dut.tail == ($past(dut.tail) == ROB_DEPTH-1 ? 0 : $past(dut.tail) + 1));
    endproperty
    
    // Check that head increments or wraps around
    property head_increments_on_commit;
        @(posedge clk) disable iff (rst)
        (dut.rob[dut.head].complete) |=> 
            (dut.head == ($past(dut.head) == ROB_DEPTH-1 ? 0 : $past(dut.head) + 1));
    endproperty

    // Check that count increments when adding entries (but not when full)
    property count_increments_on_add;
        @(posedge clk) disable iff (rst)
        (rat_rob.rat_entry_valid && !rob_id.rob_full) |-> 
            (dut.count == $past(dut.count) + 1);
    endproperty

    // Check that count decrements when committing entries (but not when empty)
    property count_decrements_on_commit;
        @(posedge clk) disable iff (rst)
        (dut.rob[dut.head].complete && !dut.rob_empty) |=> 
            (dut.count == $past(dut.count) - 1);
    endproperty
        
    // Assert properties
    assert property (rob_full_when_count_max)
        else $error("Property Violation: rob_full not asserted when count == ROB_DEPTH");
    
    assert property (rob_empty_when_count_zero)
        else $error("Property Violation: rob_empty not asserted when count == 0");
    
    assert property (tail_increments_on_add)
        else $error("Property Violation: tail did not increment/wrap correctly on add");
    
    assert property (head_increments_on_commit)
        else $error("Property Violation: head did not increment/wrap correctly on commit");

    assert property (count_increments_on_add)
        else $error("Property Violation: count did not increment on add");

    assert property (count_decrements_on_commit)
        else $error("Property Violation: count did not decrement on commit");

    ///////////////////////////////////////////
    // Main Test Sequence
    ///////////////////////////////////////////

    initial begin
        // Set up waveform dumping
        $fsdbDumpfile("rob_dump.fsdb");
        $fsdbDumpvars(0, "+all");

        $display("Starting rob testbench");

        // Input reset
        reset_inputs();

        // Initial reset
        rst = 1'b1;
        repeat (2) @(posedge clk);
        rst = 1'b0;

        // Run tests
        // test_basic();
        // test_completion_commit();
        // test_rob_full();
        test_wraparound();

        $display("All ROB tests completed");
        #10000;
        $finish;
    end

endmodule