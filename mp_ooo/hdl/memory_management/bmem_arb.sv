module bmem_arb
import rv32i_types::*;
(
    input   logic           clk,
    input   logic           rst,
    
    // bmem signals
    input   logic   [31:0]  bmem_raddr,
    input   logic   [63:0]  bmem_rdata,
    input   logic           bmem_ready,
    input   logic           bmem_rvalid,

    output  logic   [31:0]  bmem_addr,
    output  logic           bmem_read,
    output  logic           bmem_write,
    output  logic   [63:0]  bmem_wdata,

    // from instruction cache adapter bmem signals
    input   logic   [31:0]  ibmem_addr,
    input   logic           ibmem_read,

    output  logic   [31:0]  ibmem_raddr,
    output  logic   [63:0]  ibmem_rdata,
    output  logic           ibmem_ready,
    output  logic           ibmem_rvalid,

    // data load/store cache adapter bmem signals
    input   logic   [31:0]  dbmem_addr,
    input   logic           dbmem_read,
    input   logic           dbmem_write,
    input   logic   [63:0]  dbmem_wdata,

    output  logic   [31:0]  dbmem_raddr,
    output  logic   [63:0]  dbmem_rdata,
    output  logic           dbmem_ready,
    output  logic           dbmem_rvalid
);

    // Grab a copy of the address from each port for readback compare
    logic [31:0] ibmem_addr_hld, dbmem_addr_hld;

    always_ff @(posedge clk) begin
        if      (rst)        ibmem_addr_hld <= '0;
        else if (ibmem_read) ibmem_addr_hld <= ibmem_addr;

        if      (rst)                       dbmem_addr_hld <= '0;
        else if (dbmem_read || dbmem_write) dbmem_addr_hld <= dbmem_addr;
    end
   
    // State of the arbiter and history of last serviced
    bmem_arb_state_t    state, next_state;
    logic 	            dmem_last_serviced, next_dmem_last_serviced;
    logic 	            update_serviced;
   

    always_ff @(posedge clk) begin
        if (rst) state <= s_bmem_arb_free;
        else     state <= next_state;
       
        if (rst)                  dmem_last_serviced <= 1'b0;
        else if (update_serviced) dmem_last_serviced <= next_dmem_last_serviced;
    end


    // Get arbiters next state
    always_comb begin
        unique case (state)
            s_bmem_arb_free : begin
                if      ((!bmem_ready && ibmem_read) && (dmem_last_serviced || !(dbmem_read || dbmem_write)))  next_state = s_bmem_arb_imem_rd;
                else if (!bmem_ready  && dbmem_read)                                                           next_state = s_bmem_arb_dmem_rd;
                else if (bmem_ready   && dbmem_write)                                                          next_state = s_bmem_arb_dmem_wr;
                else                                                                                           next_state = s_bmem_arb_free;
            end
	  
            s_bmem_arb_imem_rd : begin
                if      (!bmem_ready)               next_state = s_bmem_arb_imem_rd;
                else if (bmem_ready && dbmem_write) next_state = s_bmem_arb_dmem_wr;
                else if (bmem_ready && dbmem_read)  next_state = s_bmem_arb_dmem_rd;
                else                                next_state = s_bmem_arb_free;
            end
	  
            s_bmem_arb_dmem_rd : begin
                if      (!bmem_ready)               next_state = s_bmem_arb_dmem_rd;
                else if (bmem_ready && ibmem_read)  next_state = s_bmem_arb_imem_rd;
                else                                next_state = s_bmem_arb_free;
            end
	  
            s_bmem_arb_dmem_wr : begin
                if      (dbmem_write)               next_state = s_bmem_arb_dmem_wr;
                else if (bmem_ready && ibmem_read)  next_state = s_bmem_arb_imem_rd;
                else                                next_state = s_bmem_arb_free;
            end

            default : next_state = s_bmem_arb_free;
        endcase // unique case (state)
    end // always_comb

    // Signals for selecting data or instruction path to memory
    logic sel_inst_to_bmem, sel_data_to_bmem;
   
    // control what happens at each state
    always_comb begin
        unique case (state)
            s_bmem_arb_free : begin
                sel_inst_to_bmem        = bmem_ready & ibmem_read & (dmem_last_serviced | ~(dbmem_read | dbmem_write));
                sel_data_to_bmem        = bmem_ready & (dbmem_read | dbmem_write) & (~dmem_last_serviced | ~ibmem_read);
                update_serviced         = bmem_ready & (ibmem_read | dbmem_read | dbmem_write);
                next_dmem_last_serviced = ~sel_inst_to_bmem;
            end
            s_bmem_arb_imem_rd : begin
                sel_inst_to_bmem        = 1'b1;
                sel_data_to_bmem        = 1'b0;
                update_serviced         = 1'b1;
                next_dmem_last_serviced = 1'b0;
            end
            s_bmem_arb_dmem_rd : begin
                sel_inst_to_bmem        = 1'b0;
                sel_data_to_bmem        = 1'b1;
                update_serviced         = 1'b1;
                next_dmem_last_serviced = 1'b1;
            end
            s_bmem_arb_dmem_wr : begin
                sel_inst_to_bmem        = 1'b0;
                sel_data_to_bmem        = 1'b1;
                update_serviced         = 1'b1;
                next_dmem_last_serviced = 1'b1;
            end
	        default : begin
                sel_inst_to_bmem        = 1'b0;
                sel_data_to_bmem        = 1'b0;
                update_serviced         = 1'b1;
                next_dmem_last_serviced = 1'b1;
	        end
	    endcase // unique case (state)
    end // always_comb


    // Signal routing for requesting bmem read or write from each cache
    assign bmem_addr   = sel_inst_to_bmem ? ibmem_addr  : dbmem_addr;
    assign bmem_read   = sel_inst_to_bmem ? ibmem_read  : dbmem_read;
    assign bmem_write  = sel_inst_to_bmem ? 1'b0        : dbmem_write;
    assign bmem_wdata  = dbmem_wdata;
    assign ibmem_ready = sel_inst_to_bmem ? bmem_ready  : 1'b0;
    assign dbmem_ready = sel_data_to_bmem ? bmem_ready  : 1'b0; 

    logic data_read, inst_read;
   
    // Signal routing for returning read to each cache
    assign data_read = (dbmem_addr_hld == bmem_raddr) && bmem_rvalid;
    assign inst_read = (ibmem_addr_hld == bmem_raddr) && bmem_rvalid;

    always_comb begin
        unique case ({data_read, inst_read})
            2'b10 : begin
                dbmem_raddr  = bmem_raddr;
                dbmem_rdata  = bmem_rdata;
                dbmem_rvalid = bmem_rvalid;
                ibmem_raddr  = 'x;
                ibmem_rdata  = 'x;
                ibmem_rvalid = 1'b0;
	        end
	        2'b01 : begin
                ibmem_raddr  = bmem_raddr;
                ibmem_rdata  = bmem_rdata;
                ibmem_rvalid = bmem_rvalid;
                dbmem_raddr  = 'x;
                dbmem_rdata  = 'x;
                dbmem_rvalid = 1'b0;
	        end
	        default : begin
                ibmem_raddr  = bmem_raddr;
                ibmem_rdata  = bmem_rdata;
                ibmem_rvalid = bmem_rvalid;
                dbmem_raddr  = bmem_raddr;
                dbmem_rdata  = bmem_rdata;
                dbmem_rvalid = bmem_rvalid;
	        end
        endcase // unique case ({data_read, inst_read})
    end // always_comb
   
endmodule : bmem_arb
