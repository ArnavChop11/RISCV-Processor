module cacheline_adapter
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

    // memory side signals
    output  logic   [255:0] dfp_rdata,
    output  logic           dfp_resp,

    input   logic   [31:0]  dfp_addr,
    input   logic           dfp_read,
    input   logic           dfp_write,
    input   logic   [255:0] dfp_wdata 
);

    adapter_state_t state, next_state;
    logic   [3:0]   load_rdata;
    logic   [255:0] rdata;

    logic [63:0] rdata_ll;
    logic [63:0] rdata_lh;
    logic [63:0] rdata_hl;
    logic [63:0] rdata_hh;

    assign rdata_ll = rdata[63:0];
    assign rdata_lh = rdata[127:64];
    assign rdata_hl = rdata[191:128];
    assign rdata_hh = rdata[255:192];

    always_ff @(posedge clk) begin
        unique case (load_rdata)
            4'b0001 : rdata <= {rdata[255:64], bmem_rdata};
            4'b0010 : rdata <= {rdata[255:128], bmem_rdata, rdata[63:0]};
            4'b0100 : rdata <= {rdata[255:192], bmem_rdata, rdata[127:0]};
            4'b1000 : rdata <= {bmem_rdata, rdata[191:0]};
            default : rdata <= rdata;
        endcase
    end

    assign dfp_rdata = rdata;

    always_ff @(posedge clk) begin
        if (rst)    state <= s_adapter_idle;
        else        state <= next_state;     
    end

    // choose the next state
    always_comb begin
        unique case (state)
            s_adapter_idle : begin
                if (dfp_write) next_state = s_first_burst;
                else if (dfp_read) next_state = s_adapter_read_addr;
                else next_state = s_adapter_idle;
            end
            s_adapter_read_addr : begin
                if(bmem_ready) next_state = s_first_burst;
                else next_state = s_adapter_read_addr;
            end
            s_first_burst : begin
                if((bmem_ready && dfp_write) || (bmem_rvalid)) next_state = s_sec_burst;
                else next_state = s_first_burst;
            end
            s_sec_burst : begin
                if(bmem_ready && dfp_write || (bmem_rvalid)) next_state = s_third_burst;
                else next_state = s_sec_burst;
            end
            s_third_burst: begin
                if(bmem_ready && dfp_write || (bmem_rvalid)) next_state = s_fourth_burst;
                else next_state = s_third_burst;
            end
            s_fourth_burst : begin
                if(bmem_ready && dfp_write || (bmem_rvalid)) next_state = s_adapter_done;
                else next_state = s_fourth_burst;
            end
            s_adapter_done : next_state = s_adapter_idle;
            default : next_state = s_adapter_idle;
        endcase // unique case (state)
    end // always_comb

    // control what happens at each state
    always_comb begin
        unique case (state)
            s_adapter_idle : begin
                bmem_read = 1'b0;
                bmem_write = 1'b0;
                bmem_addr = 'x;
                bmem_wdata = 'x;
                dfp_resp = 1'b0;
                load_rdata = 4'b0000;
            end
            s_adapter_read_addr : begin
                bmem_read = 1'b1;
                bmem_write = 1'b0;
                bmem_addr = dfp_addr;
                bmem_wdata = 'x;
                dfp_resp = 1'b0;
                load_rdata = 4'b0000;
            end
            s_first_burst : begin
                bmem_read = 1'b0;
                bmem_write = dfp_write;
                bmem_addr = dfp_addr;
                bmem_wdata = dfp_write ? dfp_wdata[63:0] : 'x;
                dfp_resp = 1'b0;
                load_rdata = (bmem_rvalid && bmem_raddr != '0) ? 4'b0001 : 4'b0000;      
            end
            s_sec_burst : begin
                bmem_read = 1'b0;
                bmem_write = dfp_write;
                bmem_addr = dfp_addr;
                bmem_wdata = dfp_write ? dfp_wdata[127:64] : 'x;
                dfp_resp = 1'b0;
                load_rdata = (bmem_rvalid && bmem_raddr != '0) ? 4'b0010 : 4'b0000;      
            end
            s_third_burst : begin
                bmem_read = 1'b0;
                bmem_write = dfp_write;
                bmem_addr = dfp_addr;
                bmem_wdata = dfp_write ? dfp_wdata[191:128] : 'x;
                dfp_resp = 1'b0;
                load_rdata = (bmem_rvalid && bmem_raddr != '0) ? 4'b0100 : 4'b0000;      
            end
            s_fourth_burst : begin
                bmem_read = 1'b0;
                bmem_write = dfp_write;
                bmem_addr = dfp_addr;
                bmem_wdata = dfp_write ? dfp_wdata[255:192] : 'x;
                dfp_resp = 1'b0;
                load_rdata = (bmem_rvalid && bmem_raddr != '0) ? 4'b1000 : 4'b0000;      
            end
            s_adapter_done : begin
                bmem_read = 1'b0;
                bmem_write = 1'b0;
                bmem_addr = 'x;
                bmem_wdata = 'x;
                dfp_resp = 1'b1;
                load_rdata = 4'b0000;      
            end
            default : begin
                bmem_read = 1'b0;
                bmem_write = 1'b0;
                bmem_addr = 'x;
                bmem_wdata = 'x;
                dfp_resp = 1'b0;
                load_rdata = 4'b0000;
            end
        endcase // unique case (state)
    end // always_comb

endmodule : cacheline_adapter
