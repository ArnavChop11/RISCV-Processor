module cpu
import rv32i_types::*;
(
    input   logic 	        clk,
    input   logic 	        rst,

    output  logic   [31:0]  bmem_addr,
    output  logic 	        bmem_read,
    output  logic 	        bmem_write,
    output  logic   [63:0]  bmem_wdata,
    input   logic 	        bmem_ready,

    input   logic   [31:0] 	bmem_raddr,
    input   logic   [63:0] 	bmem_rdata,
    input   logic 	        bmem_rvalid
);
    
    ///////////////////////////
    // Memory interface signals
    ///////////////////////////

    logic   [255:0] idfp_rdata;
    logic           idfp_resp;
    logic   [31:0]  idfp_addr;
    logic           idfp_read;
    logic           idfp_write;
    logic   [255:0] idfp_wdata;

    logic   [31:0]  icache_addr;
    logic   [3:0]   icache_rmask;
    logic   [31:0]  icache_rdata;
    logic           icache_resp;

    logic   [31:0]  ibmem_addr;
    logic 	        ibmem_read;
		    
    logic 	        ibmem_ready;
    logic   [31:0]  ibmem_raddr;
    logic   [63:0]  ibmem_rdata;
    logic 	        ibmem_rvalid;

    logic   [255:0] ddfp_rdata;
    logic           ddfp_resp;
    logic   [31:0]  ddfp_addr;
    logic           ddfp_read;
    logic           ddfp_write;
    logic   [255:0] ddfp_wdata;

    logic   [31:0]  dcache_addr;
    logic   [3:0]   dcache_rmask;
    logic   [3:0]  dcache_wmask;
    logic   [31:0]  dcache_rdata;
    logic   [31:0]  dcache_wdata;
    logic           dcache_resp;

    logic   [31:0]  dbmem_addr;
    logic 	        dbmem_read;
    logic 	        dbmem_write;
    logic   [63:0]  dbmem_wdata;
		    
    logic 	        dbmem_ready;
    logic   [31:0]  dbmem_raddr;
    logic   [63:0]  dbmem_rdata;
    logic 	        dbmem_rvalid;
   


    //////////////////////////////////
    // Attach memory interface modules
    //////////////////////////////////

    cacheline_adapter iadapter(
        .clk(clk),
        .rst(rst),
        .bmem_raddr(ibmem_raddr),
        .bmem_rdata(ibmem_rdata),
        .bmem_ready(ibmem_ready),
        .bmem_rvalid(ibmem_rvalid),
        .bmem_addr(ibmem_addr),
        .bmem_read(ibmem_read),
        .bmem_write(),
        .bmem_wdata(),
        .dfp_rdata(idfp_rdata),
        .dfp_resp(idfp_resp),
        .dfp_addr(idfp_addr),
        .dfp_read(idfp_read),
        .dfp_write(idfp_write),
        .dfp_wdata(idfp_wdata) 
    );

    cache icache(
        .clk(clk),
        .rst(rst),
        .ufp_addr(icache_addr),
        .ufp_rmask(icache_rmask),
        .ufp_wmask(4'b0),
        .ufp_rdata(icache_rdata),
        .ufp_wdata(32'b0),
        .ufp_resp(icache_resp),
        .dfp_addr(idfp_addr),
        .dfp_read(idfp_read),
        .dfp_write(idfp_write),
        .dfp_rdata(idfp_rdata),
        .dfp_wdata(idfp_wdata),
        .dfp_resp(idfp_resp)
    );

    cacheline_adapter dadapter(
        .clk(clk),
        .rst(rst),
        .bmem_raddr(dbmem_raddr),
        .bmem_rdata(dbmem_rdata),
        .bmem_ready(dbmem_ready),
        .bmem_rvalid(dbmem_rvalid),
        .bmem_addr(dbmem_addr),
        .bmem_read(dbmem_read),
        .bmem_write(dbmem_write),
        .bmem_wdata(dbmem_wdata),
        .dfp_rdata(ddfp_rdata),
        .dfp_resp(ddfp_resp),
        .dfp_addr(ddfp_addr),
        .dfp_read(ddfp_read),
        .dfp_write(ddfp_write),
        .dfp_wdata(ddfp_wdata) 
    );

    cache dcache(
        .clk(clk),
        .rst(rst),
        .ufp_addr(dcache_addr),
        .ufp_rmask(dcache_rmask),
        .ufp_wmask(dcache_wmask),
        .ufp_rdata(dcache_rdata),
        .ufp_wdata(dcache_wdata),
        .ufp_resp(dcache_resp),
        .dfp_addr(ddfp_addr),
        .dfp_read(ddfp_read),
        .dfp_write(ddfp_write),
        .dfp_rdata(ddfp_rdata),
        .dfp_wdata(ddfp_wdata),
        .dfp_resp(ddfp_resp)
    );

    bmem_arb bmem_arb_i (
        .clk(clk),
        .rst(rst),

        .ibmem_raddr(ibmem_raddr),
        .ibmem_rdata(ibmem_rdata),
        .ibmem_ready(ibmem_ready),
        .ibmem_rvalid(ibmem_rvalid),
        .ibmem_addr(ibmem_addr),
        .ibmem_read(ibmem_read),
 
        .dbmem_raddr(dbmem_raddr),
        .dbmem_rdata(dbmem_rdata),
        .dbmem_ready(dbmem_ready),
        .dbmem_rvalid(dbmem_rvalid),
        .dbmem_addr(dbmem_addr),
        .dbmem_read(dbmem_read),
        .dbmem_write(dbmem_write),
        .dbmem_wdata(dbmem_wdata),
 
        .bmem_raddr(bmem_raddr),
        .bmem_rdata(bmem_rdata),
        .bmem_ready(bmem_ready),
        .bmem_rvalid(bmem_rvalid),
        .bmem_addr(bmem_addr),
        .bmem_read(bmem_read),
        .bmem_write(bmem_write),
        .bmem_wdata(bmem_wdata)
    );

    /////////////////////////////
    // Pipeline interface signals
    /////////////////////////////

    logic           cm_branch_mispredict;
    logic   [31:0]  cm_branch_pc;
    
    if_id_t         if_id;
    id_if_t         id_if;

    id_res_t        id_res;
    id_alu_res_t    id_alu_res;
    id_mul_res_t    id_mul_res;
    id_div_res_t    id_div_res;
    id_mem_res_t    id_mem_res;
    id_br_res_t     id_br_res;
    alu_res_id_t    alu_res_id;
    mul_res_id_t    mul_res_id;
    div_res_id_t    div_res_id;
    mem_res_id_t    mem_res_id;
    br_res_id_t     br_res_id;

    id_rat_t        id_rat;
    rat_id_t        rat_id;

    rob_id_t        rob_id;
    id_rob_t        id_rob;

    alu_res_fu_t    alu_res_fu;
    mul_res_fu_t    mul_res_fu;
    div_res_fu_t    div_res_fu;
    mem_res_fu_t    mem_res_fu;
    br_res_fu_t     br_res_fu;
    fu_res_t        alu_fu_res;
    fu_res_t        mul_fu_res;
    fu_res_t        div_fu_res;
    fu_res_t        mem_fu_res;
    fu_res_t        br_fu_res;

    fu_cdb_t        alu_fu_cdb;
    fu_cdb_t        mul_fu_cdb;
    fu_cdb_t        div_fu_cdb;
    fu_cdb_t        mem_fu_cdb;
    fu_cdb_t        br_fu_cdb;
    cdb_fu_t        cdb_alu_fu;
    cdb_fu_t        cdb_mul_fu;
    cdb_fu_t        cdb_div_fu;
    cdb_fu_t        cdb_mem_fu;
    cdb_fu_t        cdb_br_fu;

    mem_rob_t       mem_rob;

    rob_rat_t       rob_rat;
    rat_rob_t       rat_rob;

    rob_mem_res_t   rob_mem_res;

    rob_cm_t        rob_cm;

    cm_monitor_t    cm_monitor;

    prf_alu_fu_t    prf_alu_fu;
    prf_mul_fu_t    prf_mul_fu;
    prf_div_fu_t    prf_div_fu;
    prf_mem_fu_t    prf_mem_fu;
    prf_br_fu_t     prf_br_fu;
    alu_res_prf_t   alu_res_prf;
    mul_res_prf_t   mul_res_prf;
    div_res_prf_t   div_res_prf;
    mem_res_prf_t   mem_res_prf;
    br_res_prf_t    br_res_prf;

    fu_prf_t        fu_prf;

    cdb_t           cdb;
   
    logic [31:0]     mon_rs1_data;
    logic [31:0]     mon_rs2_data;
    logic [31:0]     mon_rd_data;

    ////////////////////////////////////
    // Attach Pipeline interface signals
    ////////////////////////////////////

    // Fetch
    if_stage #(INST_FIFO_DEPTH) if_stage_i(
        .clk(clk),
        .rst(rst),
        .icache_resp(icache_resp),
        .icache_rdata(icache_rdata),
        .icache_addr(icache_addr),
        .icache_rmask(icache_rmask),
        .id_if(id_if),
        .if_id(if_id),
        .cm_branch_mispredict(cm_branch_mispredict),
        .cm_branch_pc(cm_branch_pc)
    );

    // Decode/Rename/Dispatch
    id_stage id_stage_i (
        .clk(clk),
        .rst(rst),
        .rat_id(rat_id),
        .id_rat(id_rat),
        .rob_id(rob_id),
        .id_rob(id_rob),
        .alu_res_id(alu_res_id),
        .mul_res_id(mul_res_id),
        .div_res_id(div_res_id),
        .mem_res_id(mem_res_id),
        .br_res_id(br_res_id),
        .id_alu_res(id_alu_res),
        .id_mul_res(id_mul_res),
        .id_div_res(id_div_res),
        .id_mem_res(id_mem_res),
        .id_br_res(id_br_res),
        .id_res(id_res),
        .if_id(if_id),
        .id_if(id_if),
        .cm_branch_mispredict(cm_branch_mispredict)
    );

    // Free List
    free_list #(NUM_PHYS_REGS) free_list_i (
        .clk(clk),
        .rst(rst),
        .id_rat(id_rat),
        .rat_id(rat_id),
        .rob_rat(rob_rat),
        .rat_rob(rat_rob),
        .cdb(cdb)
    );

    // Issue
    alu_res_station #(ALU_RS_DEPTH) alu_res (
        .clk(clk),
        .rst(rst),
        .id_res(id_res),
        .id_alu_res(id_alu_res),
        .alu_res_id(alu_res_id),
        .cdb(cdb),
        .alu_res_prf(alu_res_prf),
        .alu_fu_res(alu_fu_res),
        .alu_res_fu(alu_res_fu),
        .cm_branch_mispredict(cm_branch_mispredict)
    );
    mul_res_station #(MUL_RS_DEPTH) mul_res (
        .clk(clk),
        .rst(rst),
        .id_res(id_res),
        .id_mul_res(id_mul_res),
        .mul_res_id(mul_res_id),
        .cdb(cdb),
        .mul_res_prf(mul_res_prf),
        .mul_fu_res(mul_fu_res),
        .mul_res_fu(mul_res_fu),
        .cm_branch_mispredict(cm_branch_mispredict)
    );
    div_res_station #(DIV_RS_DEPTH) div_res (
        .clk(clk),
        .rst(rst),
        .id_res(id_res),
        .id_div_res(id_div_res),
        .div_res_id(div_res_id),
        .cdb(cdb),
        .div_res_prf(div_res_prf),
        .div_fu_res(div_fu_res),
        .div_res_fu(div_res_fu),
        .cm_branch_mispredict(cm_branch_mispredict)
    );
    mem_res_station #(MEM_RS_DEPTH) mem_res (
        .clk(clk),
        .rst(rst),
        .id_res(id_res),
        .id_mem_res(id_mem_res),
        .mem_res_id(mem_res_id),
        .rob_mem_res(rob_mem_res),
        .mem_res_prf(mem_res_prf),
        .mem_fu_res(mem_fu_res),
        .mem_res_fu(mem_res_fu),
        .cm_branch_mispredict(cm_branch_mispredict)
    );

    br_res_station #(BR_RS_DEPTH) br_res (
        .clk(clk),
        .rst(rst),
        .id_res(id_res),
        .id_br_res(id_br_res),
        .br_res_id(br_res_id),
        .br_res_prf(br_res_prf),
        .br_fu_res(br_fu_res),
        .br_res_fu(br_res_fu),
        .cdb(cdb),
        .cm_branch_mispredict(cm_branch_mispredict)
    );

    // Physical Register File
    prf #(NUM_PHYS_REGS) prf_i (
        .clk(clk),
        .rst(rst),
        .fu_prf(fu_prf),
        .alu_res_prf(alu_res_prf),
        .mul_res_prf(mul_res_prf),
        .div_res_prf(div_res_prf),
        .mem_res_prf(mem_res_prf),
        .br_res_prf(br_res_prf),
        .prf_alu_fu(prf_alu_fu),
        .prf_mul_fu(prf_mul_fu),
        .prf_div_fu(prf_div_fu),
        .prf_mem_fu(prf_mem_fu),
        .prf_br_fu(prf_br_fu),		
        // Purely Monitor ports - will optimize away
        .mon_rs1_paddr(cm_monitor.rs1_paddr),	      
        .mon_rs2_paddr(cm_monitor.rs2_paddr),	      
        .mon_rd_paddr(cm_monitor.rd_paddr),
        .mon_rs1_data(mon_rs1_data),	      
        .mon_rs2_data(mon_rs2_data),	      
        .mon_rd_data(mon_rd_data)
    );

    // Execute
    alu_fu alu (
        .alu_res_fu(alu_res_fu),
        .alu_fu_res(alu_fu_res),
        .cdb_alu_fu(cdb_alu_fu),
        .prf_alu_fu(prf_alu_fu),
        .alu_fu_cdb(alu_fu_cdb)
    );
    mul_fu #(MUL_STAGES) mul (
        .clk(clk),
        .rst(rst),
        .mul_res_fu(mul_res_fu),
        .mul_fu_res(mul_fu_res),
        .cdb_mul_fu(cdb_mul_fu),
        .prf_mul_fu(prf_mul_fu),
        .mul_fu_cdb(mul_fu_cdb),
        .cm_branch_mispredict(cm_branch_mispredict)
    );
    div_fu #(DIV_STAGES) div (
        .clk(clk),
        .rst(rst),
        .div_res_fu(div_res_fu),
        .div_fu_res(div_fu_res),
        .cdb_div_fu(cdb_div_fu),
        .prf_div_fu(prf_div_fu),
        .div_fu_cdb(div_fu_cdb),
        .cm_branch_mispredict(cm_branch_mispredict)
    );
    mem_fu mem (
        .clk(clk),
        .rst(rst),
        .dcache_rdata(dcache_rdata),
        .dcache_resp(dcache_resp),
        .dcache_addr(dcache_addr),
        .dcache_rmask(dcache_rmask),
        .dcache_wmask(dcache_wmask),
        .dcache_wdata(dcache_wdata),
        .mem_res_fu(mem_res_fu),
        .mem_fu_res(mem_fu_res),
        .prf_mem_fu(prf_mem_fu),
        .mem_rob(mem_rob),
        .cdb_mem_fu(cdb_mem_fu),
        .mem_fu_cdb(mem_fu_cdb),
        .cm_branch_mispredict(cm_branch_mispredict)
    );
    br_fu br (
        .br_res_fu(br_res_fu),
        .br_fu_res(br_fu_res),
        .prf_br_fu(prf_br_fu),
        .cdb_br_fu(cdb_br_fu),
        .br_fu_cdb(br_fu_cdb)
    );

    // Writeback
    writeback #(NUM_PHYS_REGS, ROB_DEPTH, NUM_FU) wb_stage_i (
        .clk(clk),
        .rst(rst),
        .alu_fu_cdb(alu_fu_cdb),
        .mul_fu_cdb(mul_fu_cdb),
        .div_fu_cdb(div_fu_cdb),
        .mem_fu_cdb(mem_fu_cdb),
        .br_fu_cdb(br_fu_cdb),
        .cdb_alu_fu(cdb_alu_fu),
        .cdb_mul_fu(cdb_mul_fu),
        .cdb_div_fu(cdb_div_fu),
        .cdb_mem_fu(cdb_mem_fu),
        .cdb_br_fu(cdb_br_fu),
        .fu_prf(fu_prf),
        .cdb(cdb),
        .cm_branch_mispredict(cm_branch_mispredict)
    );

    // Re-order Buffer
    rob #(NUM_PHYS_REGS, ROB_DEPTH) rob_i (
        .clk(clk),
        .rst(rst),
        .cdb(cdb),
        .rat_rob(rat_rob),
        .id_rob(id_rob),
        .rob_id(rob_id),
        .rob_mem_res(rob_mem_res),
        .mem_rob(mem_rob),
        .rob_cm(rob_cm),
        .cm_branch_mispredict(cm_branch_mispredict)
    );

    // Commit
    commit #(NUM_PHYS_REGS, ROB_DEPTH) cm_stage_i (
        .rst(rst),
        .rob_cm(rob_cm),
        .rob_rat(rob_rat),
        .cm_monitor(cm_monitor),
        .cm_branch_mispredict(cm_branch_mispredict),
        .cm_branch_pc(cm_branch_pc)
    );

    ////////////////////////
    // Spike Monitor Signals
    ////////////////////////

    logic           monitor_valid;
    logic   [63:0]  monitor_order;
    logic   [31:0]  monitor_inst;
    logic   [4:0]   monitor_rs1_addr;
    logic   [4:0]   monitor_rs2_addr;
    logic   [31:0]  monitor_rs1_rdata;
    logic   [31:0]  monitor_rs2_rdata;
    logic           monitor_regf_we;
    logic   [4:0]   monitor_rd_addr;
    logic   [31:0]  monitor_rd_wdata;
    logic   [31:0]  monitor_pc_rdata;
    logic   [31:0]  monitor_pc_wdata;
    logic   [31:0]  monitor_mem_addr;
    logic   [3:0]   monitor_mem_rmask;
    logic   [3:0]   monitor_mem_wmask;
    logic   [31:0]  monitor_mem_rdata;
    logic   [31:0]  monitor_mem_wdata;

    ///////////////////////////////
    // Assign Spike Monitor Signals
    ///////////////////////////////

    assign monitor_valid     = cm_monitor.valid;
    assign monitor_order     = cm_monitor.order;
    assign monitor_inst      = cm_monitor.inst;
    assign monitor_rs1_addr  = cm_monitor.rs1_addr;
    assign monitor_rs2_addr  = cm_monitor.rs2_addr;
    assign monitor_rs1_rdata = mon_rs1_data;
    assign monitor_rs2_rdata = mon_rs2_data;
    assign monitor_rd_addr   = cm_monitor.rd_addr;
    assign monitor_rd_wdata  = mon_rd_data;
    assign monitor_pc_rdata  = cm_monitor.pc;
    assign monitor_pc_wdata  = cm_monitor.next_pc;
    assign monitor_mem_addr  = cm_monitor.mem_addr;
    assign monitor_mem_rmask = cm_monitor.mem_rmask;
    assign monitor_mem_wmask = cm_monitor.mem_wmask;
    assign monitor_mem_rdata = cm_monitor.mem_rdata;
    assign monitor_mem_wdata = cm_monitor.mem_wdata;

endmodule : cpu
