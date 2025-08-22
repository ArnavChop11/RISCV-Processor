module cache_and_cacheline
(
    input logic 	clk,
    input logic 	rst,

    output logic [31:0] bmem_addr,
    output logic 	bmem_read,
    output logic 	bmem_write,
    output logic [63:0] bmem_wdata,
    input logic 	bmem_ready,

    input logic [31:0] 	bmem_raddr,
    input logic [63:0] 	bmem_rdata,
    input logic 	bmem_rvalid,

    input logic [31:0] 	icache_addr,
    input logic [3:0] 	icache_rmask,
    input logic [3:0]   icache_wmask,
    input logic [31:0]  icache_wdata,
    output logic [31:0] icache_rdata,
    output logic 	icache_resp
);

// Memory interface signals
logic   [255:0] dfp_rdata;
logic           dfp_resp;
logic   [31:0]  dfp_addr;
logic           dfp_read;
logic           dfp_write;
logic  [255:0]  dfp_wdata;

//logic   [31:0]  icache_addr;
//logic   [3:0]   icache_rmask;
//logic   [31:0]  icache_rdata;
//logic           icache_resp;

// Attach memory interface modules
cacheline_adapter adapter(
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

cache icache(
    .clk(clk),
    .rst(rst),
    .ufp_addr(icache_addr),
    .ufp_rmask(icache_rmask),
    .ufp_wmask(icache_wmask),
    .ufp_rdata(icache_rdata),
    .ufp_wdata(icache_wdata),
    .ufp_resp(icache_resp),
    .dfp_addr(dfp_addr),
    .dfp_read(dfp_read),
    .dfp_write(dfp_write),
    .dfp_rdata(dfp_rdata),
    .dfp_wdata(dfp_wdata),
    .dfp_resp(dfp_resp)
);

endmodule : cache_and_cacheline
