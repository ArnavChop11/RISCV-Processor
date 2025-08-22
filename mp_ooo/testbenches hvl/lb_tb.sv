module lb_tb;

    timeunit 1ns; 
    timeprecision 1ps; 

    // Clock generation
    bit clk;
    bit rst; 
    int clock_half_period_ns = 5;
    always #(clock_half_period_ns) clk = ~clk;

    // Cache interface signals
    logic [31:0]  ufp_addr;
    logic [3:0]   ufp_rmask; 
    logic [3:0]   ufp_wmask;
    logic [31:0]  ufp_rdata;
    logic [31:0]  ufp_wdata;
    logic         ufp_resp; 

    logic [31:0]  dfp_addr;
    logic         dfp_read;
    logic         dfp_write;
    logic [255:0] dfp_rdata;
    logic [255:0] dfp_wdata; 
    logic         dfp_resp;   
   
    // DUT instantiation
    cache dut (
        .clk(clk),
        .rst(rst),

        // CPU side signals
        .ufp_addr(ufp_addr),
        .ufp_rmask(ufp_rmask),
        .ufp_wmask(ufp_wmask),
        .ufp_rdata(ufp_rdata),
        .ufp_wdata(ufp_wdata),
        .ufp_resp(ufp_resp),

        // Memory side signals
        .dfp_addr(dfp_addr),
        .dfp_read(dfp_read),
        .dfp_write(dfp_write),
        .dfp_rdata(dfp_rdata),
        .dfp_wdata(dfp_wdata),
        .dfp_resp(dfp_resp)
    ); 

    // Sample data for memory responses
    logic [255:0] sample_data [4];
    initial begin
        sample_data[0] = 256'h61969944e5065319fd0532b3504aa3a76d18e3c24d6e604772d41d11f33281ca;
        sample_data[1] = 256'h961b09873aea6f272e193adcc87de98e3f70699917094ceccc17d29aac686b69;
        sample_data[2] = 256'h4beed1f8cd6311869ed11cc84b7bea3b78415d62ad2ab5de38c499dd177b8ea6;
        sample_data[3] = 256'hdf2750fbbc0aadd404d02073faa9e2532d4bc59a50bbaa73d284735bb01038e7;
    end

    logic [31:0] expected_data;
    logic expected_linebuffer_hit;
    logic [255:0] current_line;
    logic [22:0] current_tag;
    logic [3:0] current_set;
    
    // Monitor for dfp read signals
    always @(posedge clk) begin
        if (dfp_read && !dfp_resp) begin
            // Simulate memory response
            @(posedge clk);
            dfp_resp <= 1'b1;
            // Choose data based on address
            dfp_rdata <= sample_data[dfp_addr[9:8]];
            current_line <= sample_data[dfp_addr[9:8]];
            @(posedge clk);
            dfp_resp <= 1'b0;
        end
    end
    
    // Main test tasks
    task reset();
        $display("Resetting the design...");
        rst = 1'b1;
        ufp_addr = '0;
        ufp_rmask = '0;
        ufp_wmask = '0;
        ufp_wdata = '0;
        dfp_resp = '0;
        repeat(5) @(posedge clk);
        rst = 1'b0;
        repeat(2) @(posedge clk);
        $display("Reset complete");
    endtask
    
    // Read from cache with address
    task read_cache(input logic [31:0] addr);
        int word_offset;
        $display("Read request: Address: 0x%h", addr);
        ufp_addr = addr;
        ufp_rmask = 4'b1111; // Read all bytes
        ufp_wmask = 4'b0000; // No write
        
        // Calculate expected data based on which word we're accessing
        if (expected_linebuffer_hit) begin
            #0.05ns;
            word_offset = {29'b0, addr[4:2]};
            expected_data = current_line[word_offset*32 +: 32];
            $display("EXPECTING LINE BUFFER HIT for addr 0x%h, expected data: 0x%h", addr, expected_data);
        end
        
        @(posedge clk);
        //#0.05ns
        // Wait for response
        wait(ufp_resp);
        
        $display("Response received for addr 0x%h - Data: 0x%h", addr, ufp_rdata);
        
        // For line buffer hit, the response should be immediate (within same cycle)
        $display("Response received - checking if it was a line buffer hit");
            
        // Verify data if we expected a hit
        if (expected_linebuffer_hit) begin
            if (ufp_rdata == expected_data)
                $display("Data matches expected value: 0x%h", expected_data);
            else
                $display("Data mismatch: got 0x%h, expected 0x%h", ufp_rdata, expected_data);
        end
        
        // Remember this line for future hits
        current_tag = addr[31:9];
        current_set = addr[8:5];
        if(!expected_linebuffer_hit) begin
            @(posedge clk);
            #0.05ns;
        end
        
        // For the next read, if same tag and set, expect hit
        expected_linebuffer_hit = '1;
        ufp_rmask = 4'b0000; // Clear read mask
    endtask
    
    // Test 1
    task test_basic_linebuffer_hit();
        expected_linebuffer_hit = '0;
        
        $display("\nStarting basic test...");
        
        // Read from address A - this should miss in the cache and line buffer
        read_cache(32'h10000020);
        
        // Read from same address again - should hit in line buffer
        read_cache(32'h10000020);
        
        // Read from different address in same cache line - should still hit in line buffer
        read_cache(32'h10000024);
        
        // Read from different set - should miss in line buffer
        expected_linebuffer_hit = '0;
        read_cache(32'h10000120);
        
        // Read from original set again - should miss in line buffer
        expected_linebuffer_hit = '0;
        read_cache(32'h10000020);
        
        $display("Completed...\n");
    endtask
    
    // Test 2
    task test_multiple_accesses_same_line();
        expected_linebuffer_hit = '0;
        
        $display("\nMultiple access test...");
        
        // Read from address A - should miss
        read_cache(32'h50000000);
        
        // Read all words in the same cache line - all should hit in line buffer
        for (int i = 1; i < 8; i++) begin
            read_cache(32'h50000000 + (i*4));
        end
        
        $display("Completed....\n");
    endtask
    
    // Run all tests
    initial begin
        // Set up waveform dumping
        $fsdbDumpfile("lb_dump.fsdb");
        $fsdbDumpvars(0, "+all");
        
        $display("Starting Line Buffer Testbench");
        
        // Initial reset
        reset();
        
        // Run tests
        // test_basic_linebuffer_hit();
        test_multiple_accesses_same_line();
        
        #10;
        $display("All tests completed!");
        $finish;
    end

endmodule