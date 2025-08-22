module fifo_anydepth #(
parameter WIDTH = 32,
parameter DEPTH = 5,
localparam INDEX_WIDTH = (DEPTH > 1 ? $clog2(DEPTH)-1 : 0)
)(
    input logic rst,
    input logic clk,

    input logic enqueue,
    input logic dequeue,

    input logic [WIDTH-1:0] data_in,
    output logic [WIDTH-1:0] data_out,

    output logic full,
    output logic almost_full,
    output logic empty,

    output logic [INDEX_WIDTH+1:0] count
);
    // Special Case to Get DEPTH of 1 to work

    // Declarations
    logic [WIDTH-1:0] fifo[DEPTH];
    logic [INDEX_WIDTH+1:0] head;
    logic [INDEX_WIDTH+1:0] tail;

    // Calculate count
    always_ff @(posedge clk) begin
        if (rst)                                                                  count <= '0;
        else if ((enqueue && full) || (dequeue && empty) || (enqueue && dequeue)) count <= count;
        else if (!full && enqueue)                                                count <= count + 1'b1;
        else if (!empty && dequeue)                                               count <= count - 1'b1;
        else                                                                      count <= count;
    end

    assign almost_full = (count == unsigned'((INDEX_WIDTH+2)'(DEPTH-1)));

    // Main
    always_ff @(posedge clk) begin
        if (rst) begin
            head <= '0;
            tail <= '0;
            for (integer i = 0; i < DEPTH; i++) begin
                fifo[i] <= '0;
            end
        end else begin
            // Dequeue
            if (dequeue && ~empty) begin
                head <= (head[INDEX_WIDTH:0] == unsigned'((INDEX_WIDTH+1)'(DEPTH-1))) ? {~head[INDEX_WIDTH+1], {(INDEX_WIDTH+1){1'b0}}} : head + 1'b1;
            end
            // Enqueue (Simultaneous enq/deq when full)
            if (enqueue && (~full || (dequeue && ~empty))) begin
                fifo[tail[INDEX_WIDTH:0]] <= data_in;
                tail <= (tail[INDEX_WIDTH:0] == unsigned'((INDEX_WIDTH+1)'(DEPTH-1))) ? {~tail[INDEX_WIDTH+1], {(INDEX_WIDTH+1){1'b0}}} : tail + 1'b1;
            end	   
	    end
	end

    assign data_out = fifo[head[INDEX_WIDTH:0]];

    // Status flags
    assign empty = (head == tail);
    assign full = (head[INDEX_WIDTH:0] == tail[INDEX_WIDTH:0]) && (head[INDEX_WIDTH+1] != tail[INDEX_WIDTH+1]); 
    
endmodule 
