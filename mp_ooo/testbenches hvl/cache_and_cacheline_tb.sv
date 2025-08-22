module cache_and_cacheline_tb;

    timeunit 1ps;
    timeprecision 1ps;

    int clock_half_period_ps = 5000;

    bit clk;
    always #(clock_half_period_ps) clk = ~clk;
    bit rst;

    initial begin
        $fsdbDumpfile("cahce_and_cacheline_dump.fsdb");
        $fsdbDumpvars(0, dut, "+all");

        rst = 1'b1;
        repeat (2) @(posedge clk);
        rst <= 1'b0;
    end

    longint timeout;
    initial begin
        $value$plusargs("TIMEOUT_ECE411=%d", timeout);
    end

    mem_itf_banked mem_itf(.*);
    dram_w_burst_frfcfs_controller mem(.itf(mem_itf));

    drv_mon_itf drv_mon_itf(.*);
    driver_monitor driver_monitor(.itf(drv_mon_itf));
    

    cache_and_cacheline dut(
	    
        .clk            (clk),
        .rst            (rst),

        .bmem_addr  (mem_itf.addr  ),
        .bmem_read  (mem_itf.read  ),
        .bmem_write (mem_itf.write ),
        .bmem_wdata (mem_itf.wdata ),
        .bmem_ready (mem_itf.ready ),
        .bmem_raddr (mem_itf.raddr ),
        .bmem_rdata (mem_itf.rdata ),
        .bmem_rvalid(mem_itf.rvalid),
 
        .icache_addr (drv_mon_itf.ufp_addr),   
        .icache_rmask(drv_mon_itf.ufp_rmask),
        .icache_wmask(drv_mon_itf.ufp_wmask),   
        .icache_rdata(drv_mon_itf.ufp_rdata),
        .icache_wdata(drv_mon_itf.ufp_wdata),   
        .icache_resp (drv_mon_itf.ufp_resp)  
    );

       always @(posedge clk) begin
        if (timeout == 0) begin
            $error("TB Error: Timed out");
            $fatal;
        end
        timeout <= timeout - 1;
    end

endmodule