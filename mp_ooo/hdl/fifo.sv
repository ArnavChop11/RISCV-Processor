module fifo #(
parameter WIDTH = 32,
parameter DEPTH = 16
)(
    input logic rst,
    input logic clk,

    input logic enqueue,
    input logic dequeue,

    input logic [WIDTH-1:0] data_in,
    output logic [WIDTH-1:0] data_out,

    output logic full,
    output logic empty,

    output logic [$clog2(DEPTH):0] count
);
    // Declarations
    logic [WIDTH-1:0] fifo[DEPTH];
    logic [$clog2(DEPTH):0] head;
    logic [$clog2(DEPTH):0] tail;

    // Calculate count
    assign count = tail - head;

    // Main
    always_ff @(posedge clk) begin
        if (rst) begin
            head <= '0;
            tail <= '0;
            //data_out <= '0;
            for (integer i = 0; i < DEPTH; i++) begin
                fifo[i] <= 'x;
            end
        end else begin
            // Dequeue
            if (dequeue && ~empty) begin
                //data_out <= fifo[head[$clog2(DEPTH)-1:0]];
                head <= head + 1'b1;
            end else if (~dequeue) begin
            end else begin // When dequeue = 1 and empty = 1
                //data_out <= 'x;
            end

            // Enqueue (Simultaneous enq/deq when full)
            if (enqueue && (~full || (dequeue && ~empty))) begin
                fifo[tail[$clog2(DEPTH)-1:0]] <= data_in;
                tail <= tail + 1'b1;
            end

        end
    end

    assign data_out = fifo[head[$clog2(DEPTH)-1:0]];

    // Status flags
    assign empty = (head == tail);
    assign full = (head[$clog2(DEPTH)-1:0] == tail[$clog2(DEPTH)-1:0]) && (head[$clog2(DEPTH)] != tail[$clog2(DEPTH)]); 
    
endmodule
