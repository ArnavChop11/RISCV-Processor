module fifo_tb;

    timeunit 1ps;
    timeprecision 1ps;

    // Clock generation
    int clock_half_period_ps = 5000; // 10ns clock period

    bit clk;
    bit rst;

    // Clock generation
    always #(clock_half_period_ps) clk = ~clk;

    // FIFO parameters
    parameter WIDTH = 32;
    parameter DEPTH = 16;

    // DUT interface signals
    logic enqueue;
    logic dequeue;
    logic [WIDTH-1:0] data_in;
    logic [WIDTH-1:0] data_out;
    logic full;
    logic empty;
    logic [$clog2(DEPTH):0] count;

    // DUT instantiation
    fifo #(
        .WIDTH(WIDTH),
        .DEPTH(DEPTH)
    ) dut (
        .rst(rst),
        .clk(clk),
        .enqueue(enqueue),
        .dequeue(dequeue),
        .data_in(data_in),
        .data_out(data_out),
        .full(full),
        .empty(empty),
        .count(count)
    );

    task standard_operation(input logic [WIDTH-1:0] write_data, input logic enq, input logic deq);
        begin
            data_in = write_data;
            enqueue = enq;
            dequeue = deq;
            @(posedge clk);
            data_in = 'x;
            enqueue = 1'b0;
            dequeue = 1'b0;
        end
    endtask   

    // Test tasks
    task test_basic_fifo();
        begin
            $display("Starting basic FIFO test");
            // Enqueue a few values
            standard_operation(32'hdecafbad, 1'b1, 1'b0);
            standard_operation(32'hdeadbeef, 1'b1, 1'b0);
            standard_operation(32'h12345678, 1'b1, 1'b0);
            
            // Dequeue them
            standard_operation('x, 1'b0, 1'b1);
            standard_operation('x, 1'b0, 1'b1);
            standard_operation('x, 1'b0, 1'b1);
        end
    endtask

    task test_fifo_full();
        begin
            $display("Starting FIFO full test");
            // Fill the FIFO
            for (int i = 0; i < DEPTH; i++) begin
                standard_operation(32'hA0000000 + i, 1'b1, 1'b0);
                $display("Enqueued %h, count = %d, full = %b, empty = %b", 
                          32'hA0000000 + i, count, full, empty);
            end
            
            // Try to enqueue one more (should be ignored due to full condition)
            standard_operation(32'hFFFFFFF1, 1'b1, 1'b0);
            $display("Attempted enqueue when full, count = %d, full = %b", count, full);
            standard_operation(32'hFFFFFFF2, 1'b1, 1'b0);
            $display("Attempted enqueue when full, count = %d, full = %b", count, full);
            standard_operation(32'hFFFFFFF3, 1'b1, 1'b0);
            $display("Attempted enqueue when full, count = %d, full = %b", count, full);
            
            // Dequeue all values
            for (int i = 0; i < DEPTH; i++) begin
                standard_operation('x, 1'b0, 1'b1);
                $display("Dequeued %h, count = %d", data_out, count);
            end
        end
    endtask

    task test_fifo_empty();
        begin
            $display("Starting FIFO empty test");
            // Try to dequeue when empty
            standard_operation('x, 1'b0, 1'b1);
            $display("Attempted dequeue when empty, count = %d, empty = %b", count, empty);
            
            // Enqueue one value then dequeue it
            standard_operation(32'h87654321, 1'b1, 1'b0);
            standard_operation('x, 1'b0, 1'b1);
            
            // Try to dequeue when empty
            standard_operation('x, 1'b0, 1'b1);
            $display("Attempted dequeue when empty, count = %d, empty = %b", count, empty);
            standard_operation('x, 1'b0, 1'b1);
            $display("Attempted dequeue when empty, count = %d, empty = %b", count, empty);
            standard_operation('x, 1'b0, 1'b1);
            $display("Attempted dequeue when empty, count = %d, empty = %b", count, empty);
        end
    endtask

    task test_fifo_wraparound();
        begin
            $display("Starting wraparound test");
            // Fill the FIFO
            for (int i = 0; i < DEPTH; i++) begin
                standard_operation(32'hF0000000 + i, 1'b1, 1'b0);
            end
            
            // Dequeue half
            for (int i = 0; i < DEPTH/2; i++) begin
                standard_operation('x, 1'b0, 1'b1);
            end
            
            // Enqueue more to force wraparound
            for (int i = 0; i < DEPTH/2 + 2; i++) begin
                standard_operation(32'hF1000000 + i, 1'b1, 1'b0);
            end
            
            // Dequeue all
            for (int i = 0; i < DEPTH; i++) begin
                standard_operation('x, 1'b0, 1'b1);
                $display("Dequeued %h, count = %d", data_out, count);
            end
        end
    endtask

    task test_simultaneous_enq_deq();
        begin
            $display("Simultaneous enqueue/dequeue test");

            // Add a few items
            standard_operation(32'h11111111, 1'b1, 1'b0);
            standard_operation(32'h22222222, 1'b1, 1'b0); 
            standard_operation(32'h33333333, 1'b1, 1'b0); 

            // Simultaneous enqueue and dequeue when FIFO has items
            standard_operation(32'h44444444, 1'b1, 1'b1);
            $display("Simultaneous enq/deq, dequeued %h, count %d", data_out, count);
            standard_operation(32'h55555555, 1'b1, 1'b1);
            $display("Simultaneous enq/deq, dequeued %h, count %d", data_out, count);
            standard_operation(32'h66666666, 1'b1, 1'b1);
            $display("Simultaneous enq/deq, dequeued %h, count %d", data_out, count);
            standard_operation(32'h77777777, 1'b1, 1'b1);
            $display("Simultaneous enq/deq, dequeued %h, count %d", data_out, count);

            // Clear FIFO
            for(int i = 0; i < 6; i++) begin
                standard_operation('x, 1'b0, 1'b1);
            end
            $display("FIFO emptied, count = %d, empty = %b", count, empty);

            // Enq/deq when empty
            standard_operation(32'hdeadbeef, 1'b1, 1'b1);
            $display("Enq/deq when empty, dequeued %h, count = %d, empty = %b", data_out, count, empty);
            standard_operation('x, 1'b0, 1'b1);
            $display("Deq one item, dequeued %h, count = %d, empty = %b", data_out, count, empty);

            // Enq/deq when full
            for(int i = 0; i < DEPTH; i++) begin
                standard_operation(32'hA0000000 + i, 1'b1, 1'b0);
            end
            $display("FIFO full, count = %d, full = %b", count, full);
            standard_operation(32'hFAFAFAFA, 1'b1, 1'b1);
            $display("Enq/deq when full, dequeued %h, count = %d, full = %b", data_out, count, full);
            standard_operation(32'hFBFBFBFB, 1'b1, 1'b1);
            $display("Enq/deq when full, dequeued %h, count = %d, full = %b", data_out, count, full);
            standard_operation(32'hFCFCFCFC, 1'b1, 1'b1);
            $display("Enq/deq when full, dequeued %h, count = %d, full = %b", data_out, count, full);
        end
    endtask

    // Main test sequence
    initial begin
        // Set up waveform dumping
        $fsdbDumpfile("fifo_dump.fsdb");
        $fsdbDumpvars(0, "+all");
        
        $display("Starting FIFO testbench");
        
        // Initialize signals
        enqueue = '0;
        dequeue = '0;
        data_in = 'x;
        
        // Initial reset
        rst = 1'b1;
        repeat (2) @(posedge clk);
        rst = 1'b0;
        
        // Run tests
        // test_basic_fifo();
        // test_fifo_empty();
        // test_fifo_full();
        // test_fifo_wraparound();
        test_simultaneous_enq_deq();
        
        $display("All FIFO tests completed");
        #10000;
        $finish;
    end

endmodule