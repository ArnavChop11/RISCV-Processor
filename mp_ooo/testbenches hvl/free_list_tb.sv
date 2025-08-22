module free_list_tb;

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
    id_rat_t id_rat;
    rat_id_t rat_id;
    rob_rat_t rob_rat;
    rat_rob_t rat_rob;
    cdb_t cdb;

    // DUT instantiation
    free_list #(
        .NUM_PHYS_REGS(NUM_PHYS_REGS)
    ) dut (
        .clk(clk),
        .rst(rst),
        .id_rat(id_rat),
        .rat_id(rat_id),
        .rob_rat(rob_rat),
        .rat_rob(rat_rob),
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

    // Task to reset inputs
    task reset_inputs();
        begin
            id_rat = '0;
            rob_rat = '0;
            cdb = '0;
        end
    endtask

    // Task to request a register rename
    task request_rename(
        input logic [4:0] rs1,
        input logic use_rs1,
        input logic [4:0] rs2,
        input logic use_rs2,
        input logic [4:0] rd,
        input logic use_rd,
        input logic valid_inst
    );
        begin
            id_rat.rs1 = rs1;
            id_rat.use_rs1 = use_rs1;
            id_rat.rs2 = rs2;
            id_rat.use_rs2 = use_rs2;
            id_rat.rd = rd;
            id_rat.use_rd = use_rd;
            id_rat.valid_inst = valid_inst;

            #0.5ns
            standard_cycle();
            
            $display("Rename request: rd=%d, use_rd=%b, valid_inst=%b", 
                     rd, use_rd, valid_inst);
            $display("  Result: rd_paddr=%d, all_dispatched=%b", 
                     rat_id.rd_paddr, rat_id.all_dispatched);
        end
    endtask

    // Task to commit a register
    task commit_register(
        input logic [4:0] rd_committed,
        input logic [$clog2(NUM_PHYS_REGS)-1:0] rd_paddr_committed
    );
        begin
            rob_rat.do_commit = 1'b1;
            rob_rat.rd_committed = rd_committed;
            rob_rat.rd_paddr_committed = rd_paddr_committed;
            id_rat.valid_inst = '0;

            standard_cycle();
            
            rob_rat.do_commit = 1'b0;
            
            $display("Committed register: arch_reg=%d, phys_reg=%d", 
                     rd_committed, rd_paddr_committed);
        end
    endtask

    // Task to free a register
    task free_register(
        input logic [4:0] rd_committed,
        input logic [$clog2(NUM_PHYS_REGS)-1:0] first_rd_paddr_committed,
        input logic [$clog2(NUM_PHYS_REGS)-1:0] second_rd_paddr_committed
    );
        begin
            commit_register(rd_committed, first_rd_paddr_committed);
            
            standard_cycle();
            
            commit_register(rd_committed, second_rd_paddr_committed);

            standard_cycle();
            
            $display("Freed register: paddr=%d", first_rd_paddr_committed);
        end
    endtask

    // Task to broadcast completion on CDB
    task broadcast_completion(
        input logic [$clog2(NUM_PHYS_REGS)-1:0] paddr,
        input logic [31:0] data
    );
        begin
            cdb.cdb_paddr = paddr;
            cdb.cdb_data = data;
            cdb.cdb_valid = 1'b1;

            standard_cycle();
            
            cdb.cdb_valid = 1'b0;
            
            $display("Broadcast completion: paddr=%d, data=%h", paddr, data);
        end
    endtask

    //////////////////////////////////////////
    // Test cases
    //////////////////////////////////////////

    // Test basic
    task test_basic();
        begin
            $display("\nStarting basic allocation test...");
            
            request_rename(5'd0, 1'b0, 5'd0, 1'b0, 5'd1, 1'b1, 1'b1); // Rename x1
            request_rename(5'd0, 1'b0, 5'd0, 1'b0, 5'd2, 1'b1, 1'b1); // Rename x2
            request_rename(5'd0, 1'b0, 5'd0, 1'b0, 5'd3, 1'b1, 1'b1); // Rename x3
            
            // Request rename for x0
            request_rename(5'd0, 1'b0, 5'd0, 1'b0, 5'd0, 1'b1, 1'b1);
            
            // Check that we get a physical register address of 0 for x0
            assert(rat_id.rd_paddr == 0) else $error("x0 should always be mapped to physical register 0");
        end
    endtask

    logic   [5:0]   paddr1, paddr2, paddr3;
    // Test freeing registers
    task test_free_registers();
        begin
            $display("\nStarting register freeing test...");
            
            //logic [5:0] paddr1, paddr2, paddr3;
            
            // Request rename for x5
            request_rename(5'd0, 1'b0, 5'd0, 1'b0, 5'd5, 1'b1, 1'b1);
            paddr1 = rat_id.rd_paddr;
            
            // Request rename for x6
            request_rename(5'd0, 1'b0, 5'd0, 1'b0, 5'd5, 1'b1, 1'b1);
            paddr2 = rat_id.rd_paddr;
            
            // Request rename for x7
            paddr3 = rat_id.rd_paddr;
            
            $display("Allocated registers: x5->p%d, x6->p%d, x7->p%d", paddr1, paddr2, paddr3);
            
            free_register(5'd5, paddr1, paddr2);
            
            // Request new registers, should get the freed ones in LIFO order
            request_rename(5'd0, 1'b0, 5'd0, 1'b0, 5'd8, 1'b1, 1'b1);
            $display("New allocation for x8: p%d (should be p%d)", rat_id.rd_paddr, paddr2);
            
            request_rename(5'd0, 1'b0, 5'd0, 1'b0, 5'd9, 1'b1, 1'b1);
            $display("New allocation for x9: p%d (should be p%d)", rat_id.rd_paddr, paddr1);
        end
    endtask

    // Test for full register file
    task test_register_file_full();
        begin
            $display("\nStarting register file full test...");
            
            // Reset
            rst = 1'b1;
            standard_cycle();
            rst = 1'b0;
            reset_inputs();
            
            // Allocate all registers
            for (int i = 1; i < NUM_PHYS_REGS+1; i++) begin
                request_rename(5'd0, 1'b0, 5'd0, 1'b0, 5'(i), 1'b1, 1'b1);
                if (rat_id.all_dispatched) begin
                    $display("Register file full after %d allocations", i);
                    break;
                end
            end
            assert(rat_id.all_dispatched) else $error("Register file should be full");
            
            // Free half the registers
            for (int i = 1; i < NUM_PHYS_REGS/2; i++) begin
                free_register(5'(i), $clog2(NUM_PHYS_REGS)'(i),$clog2(NUM_PHYS_REGS)'(i+NUM_PHYS_REGS/2));
            end
            //request_rename(5'd0, 1'b0, 5'd0, 1'b0, 5'd10, 1'b1, 1'b1);
            
            assert(!rat_id.all_dispatched) else $error("Should be able to allocate after freeing");
        end
    endtask

    // Test restore
    task test_restore();
        begin
            $display("\nStarting restore test...");
            
            // Reset
            rst = 1'b1;
            standard_cycle();
            rst = 1'b0;
            reset_inputs();
            commit_register(5'd1, ($clog2(NUM_PHYS_REGS))'(1));
            commit_register(5'd2, ($clog2(NUM_PHYS_REGS))'(2));
            commit_register(5'd3, ($clog2(NUM_PHYS_REGS))'(3));
            
            // Allocate some registers
            request_rename(5'd0, 1'b0, 5'd0, 1'b0, 5'd5, 1'b1, 1'b1);
            request_rename(5'd0, 1'b0, 5'd0, 1'b0, 5'd6, 1'b1, 1'b1);
            request_rename(5'd0, 1'b0, 5'd0, 1'b0, 5'd7, 1'b1, 1'b1);
            
            // Trigger restore
            rob_rat.restore = 1'b1;
            standard_cycle();
            rob_rat.restore = 1'b0;
            
            $display("Restore done...");
            
            // Check if the free list has been restored
            // Not sure how to verify but ig we can check if registers are available
            request_rename(5'd0, 1'b0, 5'd0, 1'b0, 5'd8, 1'b1, 1'b1);
            assert(!rat_id.all_dispatched) else $error("Should be able to allocate after restore");
        end
    endtask

    //////////////////////////////////////////
    // Main test sequence
    //////////////////////////////////////////

    initial begin
        // Set up waveform dumping
        $fsdbDumpfile("free_list_dump.fsdb");
        $fsdbDumpvars(0, "+all");

        $display("Starting free_list testbench");

        // Input reset
        reset_inputs();

        // Initial reset
        rst = 1'b1;
        repeat (2) @(posedge clk);
        rst = 1'b0;

        // Run tests
        test_basic();
        test_free_registers();
        test_register_file_full();
        test_restore();

        $display("All free_list tests completed");
        #10000;
        $finish;
    end

endmodule