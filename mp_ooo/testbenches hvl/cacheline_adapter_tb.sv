module cacheline_adapter_tb;

    timeunit 1ps;
    timeprecision 1ps;

    int clock_half_period_ps = 5000;

    bit clk;
    bit rst;

    always #(clock_half_period_ps) clk = ~clk;

    // DUT interface signals
    // bmem signals
    logic   [31:0]  bmem_raddr;
    logic   [63:0]  bmem_rdata;
    logic           bmem_ready;
    logic           bmem_rvalid;
    logic   [31:0]  bmem_addr;
    logic           bmem_read;
    logic           bmem_write;
    logic   [63:0]  bmem_wdata;

    // memory side signals
    logic   [255:0] dfp_rdata;
    logic           dfp_resp;
    logic   [31:0]  dfp_addr;
    logic           dfp_read;
    logic           dfp_write;
    logic   [255:0] dfp_wdata;

    // DUT instantiation
    cacheline_adapter dut (
        .clk(clk),
        .rst(rst),
        .bmem_raddr(bmem_raddr),
        .bmem_rdata(bmem_rdata),
        .bmem_ready(bmem_ready),
        .bmem_rvalid(bmem_rvalid),
        .bmem_addr(bmem_addr),
        .bmem_read(bmem_read),
        .bmem_write(bmem_write),
        .bmem_wdata(bmem_wdata),
        .dfp_rdata(dfp_rdata),
        .dfp_resp(dfp_resp),
        .dfp_addr(dfp_addr),
        .dfp_read(dfp_read),
        .dfp_write(dfp_write),
        .dfp_wdata(dfp_wdata)
    );

    // Sample data for testing
    logic [255:0] sample_data [4];
    initial begin
        sample_data[0] = 256'h61969944e5065319fd0532b3504aa3a76d18e3c24d6e604772d41d11f33281ca;
        sample_data[1] = 256'h961b09873aea6f272e193adcc87de98e3f70699917094ceccc17d29aac686b69;
        sample_data[2] = 256'h4beed1f8cd6311869ed11cc84b7bea3b78415d62ad2ab5de38c499dd177b8ea6;
        sample_data[3] = 256'hdf2750fbbc0aadd404d02073faa9e2532d4bc59a50bbaa73d284735bb01038e7;
    end

    // Reset task
    task reset();
        begin
            rst = 1'b1;
            // Initialize all inputs to default values
            bmem_raddr = '0;
            bmem_rdata = '0;
            bmem_ready = 1'b0;
            bmem_rvalid = 1'b0;
            dfp_addr = '0;
            dfp_read = 1'b0;
            dfp_write = 1'b0;
            dfp_wdata = '0;
            
            repeat (2) @(posedge clk);
            rst = 1'b0;
            repeat (2) @(posedge clk);
        end
    endtask

    // Task to test reading a cacheline
    task test_read_cacheline(input int data_idx, input logic [31:0] address);
        begin
            $display ("Testing read cacheline - Address: 0x%h, Data Index: %1d", address, data_idx);

            // Start read request from cache
            bmem_ready = 1'b0;
            dfp_addr = address;
            dfp_read = 1'b1;
            dfp_write = 1'b0;
            repeat($urandom_range(0,4)) @(posedge clk);
            bmem_ready = 1'b1;
            @(posedge clk);
            #0.05ns;
            dfp_read = 1'b1;

            // Wait for first burst request
            wait(bmem_read);
            repeat ($urandom_range(1,4)) @(posedge clk);
            #0.05ns;

            // First burst
            bmem_rvalid = 1'b1;
            bmem_raddr = address;
            bmem_rdata = sample_data[data_idx][63:0];

            // Second burst
            @(posedge clk);
            #0.05ns;
            bmem_raddr = address;
            bmem_rdata = sample_data[data_idx][127:64];

            // Third burst
            @(posedge clk);
            #0.05ns;
            bmem_raddr = address;
            bmem_rdata = sample_data[data_idx][191:128];

            // Fourth burst
            @(posedge clk);
            #0.05ns;
            bmem_raddr = address;
            bmem_rdata = sample_data[data_idx][255:192];

            // Wait for response
            @(posedge clk);
            #0.05ns;
            wait(dfp_resp);
            $display("Read complete");

            // Verify
            if (dfp_rdata !== sample_data[data_idx]) begin
                $display("Data mismatch");
                $display("Expected data: 0x%h", sample_data[data_idx]);
                $display("Received: 0x%h", dfp_rdata);

                // Bursts breakdown
                $display("Expected bursts:");
                $display("Burst 1 [63:0]: 0x%h", sample_data[data_idx][63:0]);
                $display("Burst 2 [127:64]: 0x%h", sample_data[data_idx][127:64]);
                $display("Burst 3 [191:128]: 0x%h", sample_data[data_idx][191:128]);
                $display("Burst 4 [255:192]: 0x%h", sample_data[data_idx][255:192]);

                $display("Received bursts:");
                $display("Burst 1 [63:0]: 0x%h", dfp_rdata[63:0]);
                $display("Burst 2 [127:64]: 0x%h", dfp_rdata[127:64]);
                $display("Burst 3 [191:128]: 0x%h", dfp_rdata[191:128]);
                $display("Burst 4 [255:192]: 0x%h", dfp_rdata[255:192]);
            end

            // Clear signals
            bmem_raddr = '0;
            bmem_rdata = '0;
            bmem_rvalid = 1'b0;
            dfp_read = 1'b0;

            repeat (2) @(posedge clk);
        end
    endtask

    // Task to test reading a cacheline
    task test_write_cacheline(input int data_idx, input logic [31:0] address, input logic [255:0] data);
        begin
            $display ("Testing write cacheline - Address: 0x%h, Data Index: %1d", address, data_idx);

            // Start read request from cache
            bmem_ready = 1'b0;
            dfp_addr = address;
            dfp_read = 1'b0;
            dfp_write = 1'b1;
            dfp_wdata = data;
            repeat($urandom_range(0,4)) @(posedge clk);
            bmem_ready = 1'b1;
            @(posedge clk);
            #0.05ns;

            // Wait for first burst request
            wait(bmem_write);
            $display("First burst detected");

            // First burst
            bmem_rvalid = 1'b0;
            bmem_raddr = 'x;
            bmem_rdata = 'x;
            if(dfp_wdata[63:0] !== bmem_wdata) begin
                $display("Write data mismatch");
                $display("Expected first burst: %h", dfp_wdata[63:0]);
                $display("Received first burst: %h", bmem_wdata);
            end 
            
            // Second burst
            @(posedge clk);
            #0.05ns;
            bmem_rvalid = 1'b0;
            bmem_raddr = 'x;
            bmem_rdata = 'x;
            if(dfp_wdata[127:64] !== bmem_wdata) begin
                $display("Write data mismatch");
                $display("Expected second burst: %h", dfp_wdata[127:64]);
                $display("Received second burst: %h", bmem_wdata);
            end 

            // Third burst
            @(posedge clk);
            #0.05ns;
            bmem_rvalid = 1'b0;
            bmem_raddr = 'x;
            bmem_rdata = 'x;
            if(dfp_wdata[191:128] !== bmem_wdata) begin
                $display("Write data mismatch");
                $display("Expected third burst: %h", dfp_wdata[191:128]);
                $display("Received third burst: %h", bmem_wdata);
            end 

            // Fourth burst
            @(posedge clk);
            #0.05ns;
            bmem_rvalid = 1'b0;
            bmem_raddr = 'x;
            bmem_rdata = 'x;
            if(dfp_wdata[255:192] !== bmem_wdata) begin
                $display("Write data mismatch");
                $display("Expected fourth burst: %h", dfp_wdata[255:192]);
                $display("Received fourth burst: %h", bmem_wdata);
            end 

            // Wait for response
            @(posedge clk);
            #0.05ns;
            wait(dfp_resp);
            $display("Write complete");

            // Clear signals
            bmem_raddr = '0;
            bmem_rdata = '0;
            bmem_rvalid = 1'b0;
            dfp_write = 1'b0;
            dfp_addr = '0;

            repeat (2) @(posedge clk);
        end
    endtask

    initial begin
        $fsdbDumpfile("cacheline_adapter_dump.fsdb");
        $fsdbDumpvars(0, "+all");

        $display("Starting Cacheline Adapter Test");

        reset();

        test_read_cacheline(0, 32'h10000000);
        test_read_cacheline(1, 32'h20000000);
        test_read_cacheline(2, 32'h30000000);
        test_read_cacheline(3, 32'h40000000);

        test_write_cacheline(0, 32'h10000000, 256'had03e8a9682485d4a5390afd7562283c8b8e9c243e8e1dfca0ac5ef00b7501fe);
        test_write_cacheline(1, 32'h20000000, 256'h5586ecaec636102f5c8ddfb7ace12ea23697a3e8a9a7a061e413b000830d7f6e);
        test_write_cacheline(2, 32'h30000000, 256'hc1c222845bbec8f2844335d7f2652f3e1adc16e709bd372056951dafd160c01c);
        test_write_cacheline(3, 32'h40000000, 256'h313727a3293ae7b9a07728e5a9aebaf2ca31cea66e10134ce294c30dd9ec38d4);

        $display("Test Completed");
        #10000;
        $finish;
    end

endmodule