interface drv_mon_itf (
    input bit 	 clk,
    input bit 	 rst
);

   logic [31:0] fifo_data_in;
   logic [31:0] fifo_data_out;
   logic        valid_ifetch;

   logic [4:0]  count;
   logic        empty;
   logic        full;
   
   logic        if_id_advance;
   
   logic [31:0] icache_addr;

   assign fifo_data_in = top_tb.dut.icache_rdata;
   assign fifo_data_out = top_tb.dut.if_id_reg.inst;
   assign valid_ifetch = top_tb.dut.valid_ifetch;

   assign count = top_tb.dut.if_stage_i.num_of_entries;
   assign empty = top_tb.dut.if_stage_i.if_empty;
   assign full = top_tb.dut.if_stage_i.if_full;

   assign icache_addr = top_tb.dut.icache_addr;

endinterface
