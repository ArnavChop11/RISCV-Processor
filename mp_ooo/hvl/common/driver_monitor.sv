module driver_monitor 
import rv32i_types::*;
(
   drv_mon_itf itf
);

   // Main Memory Copy
   logic [255:0] internal_memory_array [ logic[26:0] ];
   logic [31:0]  queue[$];
   logic [31:0]  queue_data;
   string memfile;

   // Initialize the memory array
   function void init_arrays();

      string 	 memfile;

      $value$plusargs("MEMLST_ECE411=%s", memfile);
      internal_memory_array.delete();
      $readmemh(memfile, internal_memory_array);
      $display("using memory file %s for driver/monitor", memfile);
      

   endfunction // init_arrays

   always_ff @(negedge itf.clk) begin
      if (itf.rst) begin
         internal_memory_array.delete();
         $readmemh(memfile, internal_memory_array);
         $display("using memory file %s", memfile);

         //for (int i = 0; i < 6; i++) begin
         //   $display("Memory: %h", internal_memory_array[27'(i)+'h5555500][255:0]);
         //end
      end
   end

   always @(posedge itf.clk) begin
         if(itf.valid_ifetch && !itf.rst) queue.push_front(internal_memory_array[itf.icache_addr[31:5]][int'(itf.icache_addr[4:2])*32+:32]);
   end

   logic if_id_advance_next;
   assign itf.if_id_advance = (if_id_advance_next && !itf.empty);
   always @(posedge itf.clk) begin
      if_id_advance_next <= itf.full;
   end

   always @(negedge itf.clk) begin
      if(itf.if_id_advance && (itf.count !== '0) && !itf.rst) queue_data = queue.pop_back();
   end

   always @(posedge itf.clk) begin
      if(itf.if_id_advance) begin
         if(queue_data !== itf.fifo_data_out) begin
            $error("Error: FIFO data out should be %h but is %h", queue_data, itf.fifo_data_out);
         end
      end
      if(itf.valid_ifetch) begin
         if(internal_memory_array[itf.icache_addr[31:5]][int'(itf.icache_addr[4:2])*32+:32] !== itf.fifo_data_in) begin
            $error("Error: FIFO data in should be %h but is %h", internal_memory_array[itf.icache_addr[31:5]][int'(itf.icache_addr[4:2])*32+:32], itf.fifo_data_in);
         end
      end
   end

   // Main loop for testing the DUT
   initial begin

      // Init the cache arrays
      $value$plusargs("MEMLST_ECE411=%s", memfile);

      repeat(1000) @(posedge itf.clk);
      $display("Frontend test complete with no errors");

      // End Simulation
      $finish;
      
   end // initial begin
  
endmodule // driver_monitor
