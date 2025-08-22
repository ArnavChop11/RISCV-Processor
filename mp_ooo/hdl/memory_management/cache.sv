module cache
import rv32i_types::*;
(
    input   logic           clk,
    input   logic           rst,

    // cpu side signals, ufp -> upward facing port
    input   logic   [31:0]  ufp_addr,
    input   logic   [3:0]   ufp_rmask,
    input   logic   [3:0]   ufp_wmask,
    output  logic   [31:0]  ufp_rdata,
    input   logic   [31:0]  ufp_wdata,
    output  logic           ufp_resp,

    // memory side signals, dfp -> downward facing port
    output  logic   [31:0]  dfp_addr,
    output  logic           dfp_read,
    output  logic           dfp_write,
    input   logic   [255:0] dfp_rdata,
    output  logic   [255:0] dfp_wdata,
    input   logic           dfp_resp
);

////// Linebuffer ////////////////////////////////////////////////////////////////////////
    logic   [255:0] linebuffer_data;
    logic   [22:0]  linebuffer_tag;
    logic   [3:0]   linebuffer_set;
    logic           linebuffer_hit;
    logic   [255:0] linebuffer_data_next;
    logic   [22:0]  linebuffer_tag_next;
    logic   [3:0]   linebuffer_set_next;
    logic           read;
    logic [22:0]    imm_tag;

    assign imm_tag = ufp_addr[31:9];  
/////////////////////////////////////////////////////////////////////////////////////////

    // Common Signals into the 16 deep sets
    logic   [3:0]   set_index;
    logic   [3:0]   csb;
    logic           web;
    
    // signals for the data_array
    logic   [31:0]        data_array_wmask;
    logic   [31:0]        data_wmask;
    logic   [255:0]       data_in;
    logic   [3:0] [255:0] data_out;

    // signals for the tag_array
    logic   [22:0]        tag_in;
    logic   [3:0] [22:0]  tag_out;

    // signals for the valid_array
    logic           valid_in;
    logic   [3:0]   valid_out;

    // signals for the dirty_array
    logic                dirty_in;
    logic   [3:0]        dirty_out;

    // signals for the lru_array
    logic   [2:0]           lru_in;
    logic   [2:0]           lru_out;
    logic                   web_lru;
    logic                   csb_lru;

    // Mapping ufp read/write signals to cache and tag arrays
    logic [255:0]    pre_data_out;


 
    // Generate Memory Arrays     
    generate for (genvar i = 0; i < 4; i++) begin : arrays
        mp_cache_data_array data_array (
            .clk0       (clk & ~csb[i]),
            .csb0       (csb[i]),
            .web0       (web),
            .wmask0     (data_wmask),
            .addr0      (set_index),
            .din0       (data_in),
            .dout0      (data_out[i])
        );
        mp_cache_tag_array tag_array (
            .clk0       (clk & ~csb[i]),
            .csb0       (csb[i]),
            .web0       (web),
            .addr0      (set_index),
            .din0       (tag_in),
            .dout0      (tag_out[i])
        );
        sp_ff_array valid_array (
            .clk0       (clk),
            .rst0       (rst),
            .csb0       (csb[i]),
            .web0       (web),
            .addr0      (set_index),
            .din0       (valid_in),
            .dout0      (valid_out[i])
        );
        sp_ff_array dirty_array (
            .clk0       (clk),
            .rst0       (rst),
            .csb0       (csb[i]),
            .web0       (web),
            .addr0      (set_index),
            .din0       (dirty_in),
            .dout0      (dirty_out[i])
        );
    end endgenerate

    sp_ff_array #(
        .WIDTH      (3)
    ) lru_array (
        .clk0       (clk),
        .rst0       (rst),
        .csb0       (csb_lru),
        .web0       (web_lru),
        .addr0      (set_index),
        .din0       (lru_in),
        .dout0      (lru_out)
    );

    // signals for lru decoding
    logic   [1:0]   lru_decode;

    // decode the least-recently used state using plru
    always_comb begin
        unique casez(lru_out)
            3'b00? : lru_decode = 2'd0;
            3'b01? : lru_decode = 2'd1;
            3'b1?0 : lru_decode = 2'd2;
            3'b1?1 : lru_decode = 2'd3;
            default : lru_decode = 2'd0;
        endcase
    end

    // signals for controlling the state machine
    cache_state_t state, next_state;
    logic valid_mem_request;
    logic mem_ready;
    logic [3:0] pre_hit;
    logic       hit;
    logic [3:0] pre_dirty;
    logic       dirty;
    logic       ld_lru_wbs;
    logic       write;

    assign valid_mem_request = ((ufp_rmask != 4'b0) || (ufp_wmask != 4'b0));
    assign mem_ready = dfp_resp;
    assign read = |ufp_rmask;
    assign write = |ufp_wmask;

    logic [31:0] ufp_addr_hld;
    logic [3:0]  ufp_rmask_hld;
    logic [3:0]  ufp_wmask_hld;
    logic [31:0] ufp_wdata_hld;

    // Register a copy of the ufp inputs
    always_ff @(posedge clk) begin
        if (rst) begin
            ufp_addr_hld  <= 32'b0;
            ufp_rmask_hld <= 4'b0;
            ufp_wmask_hld <= 4'b0;
            ufp_wdata_hld <= 32'b0;
        end else if (valid_mem_request) begin
            ufp_addr_hld  <= ufp_addr;
            ufp_rmask_hld <= ufp_rmask;
            ufp_wmask_hld <= ufp_wmask;
            ufp_wdata_hld <= ufp_wdata;
        end
    end // always_ff @ (posedge clk)

///// Linebuffer Check ///////////////////////////////////////////////////////////////////////////////

    // Determine Linebuffer Hit, Data, and Tag
    logic linebuffer_valid, linebuffer_valid_next;
    
    assign linebuffer_hit = ((imm_tag == linebuffer_tag) && (read) && (set_index == linebuffer_set) && linebuffer_valid);
    assign linebuffer_data_next = ((hit) && (state == s_tag_check) && (read)) ? pre_data_out : linebuffer_data;
    assign linebuffer_tag_next = ((hit) && (state == s_tag_check) && (read)) ? tag_in : linebuffer_tag;
    assign linebuffer_set_next = ((hit) && (state == s_tag_check) && (read)) ? set_index :  linebuffer_set;   

    // Update Linebuffer Value
    always_ff @(posedge clk) begin
        if (rst) begin
            linebuffer_data <= '0; 
            linebuffer_tag <= '0;
            linebuffer_set <= '0;
            linebuffer_valid <= '0;
        end else begin // Not sure if we need this
            linebuffer_data <= linebuffer_data_next; 
            linebuffer_tag <= linebuffer_tag_next;
            linebuffer_set <= linebuffer_set_next;
            linebuffer_valid <= linebuffer_valid_next;
        end
    end

///////////////////////////////////////////////////////////////////////////////////////////////////////
   
    // Check for Hits and Dirtys
    always_comb begin
       pre_hit[0] = ((tag_in == tag_out[0]) && valid_out[0] && (state == s_tag_check));
       pre_hit[1] = ((tag_in == tag_out[1]) && valid_out[1] && (state == s_tag_check));
       pre_hit[2] = ((tag_in == tag_out[2]) && valid_out[2] && (state == s_tag_check));
       pre_hit[3] = ((tag_in == tag_out[3]) && valid_out[3] && (state == s_tag_check));
    end

    always_comb begin
       pre_dirty[0] = (dirty_out[0] && (state == s_tag_check));
       pre_dirty[1] = (dirty_out[1] && (state == s_tag_check));
       pre_dirty[2] = (dirty_out[2] && (state == s_tag_check));
       pre_dirty[3] = (dirty_out[3] && (state == s_tag_check));
    end
   
    assign hit       = (|pre_hit);
    assign dirty     = (pre_dirty[lru_decode]);

    // State Machine/LRU Update
    always_ff @(posedge clk) begin
        if (rst)    state <= s_idle;
        else        state <= next_state;
    end

    // control the next state of the state machine
    always_comb begin
        unique case(state)
            s_idle : begin
                if(rst || linebuffer_hit)   next_state = s_idle; // stay in idle if linebuffer hit, don't request from cache (double check this) 
                else if(valid_mem_request)  next_state = s_tag_check;
                else                        next_state = s_idle;
            end
            s_tag_check : begin
                if(rst)                            next_state = s_idle;
                else if(!hit && !dirty)            next_state = s_allocate;
                else if(!hit && dirty)             next_state = s_write_back;
                else                               next_state = s_idle;
            end
            s_allocate : begin
                if(rst)            next_state = s_idle;
                else if(mem_ready) next_state = s_idle;
                else               next_state = s_allocate;
            end
            s_write_back : begin
                if(rst)             next_state = s_idle;
                else if(mem_ready)  next_state = s_allocate;
                else                next_state = s_write_back;
            end
            default : next_state = s_idle;
        endcase // case(state)
    end //always_comb for state control

    // Mapping ufp read/write signals to cache and tag arrays
    assign set_index = ufp_addr[8:5];
    assign tag_in    = ufp_addr_hld[31:9];

    // Get the muxed data from the proper set entry
    always_comb begin
        unique case (pre_hit)
            4'b0001 : pre_data_out = data_out[0];
            4'b0010 : pre_data_out = data_out[1];
            4'b0100 : pre_data_out = data_out[2];
            4'b1000 : pre_data_out = data_out[3];
            default : pre_data_out = data_out[0];
        endcase // unique casez (pre_hit)
    end
      
    // Get final muxed data after shifting
    always_comb begin
	if (linebuffer_hit) begin
		unique case(ufp_addr[4:2])
		    3'b000 : ufp_rdata = linebuffer_data[31:0];
		    3'b001 : ufp_rdata = linebuffer_data[63:32];
		    3'b010 : ufp_rdata = linebuffer_data[95:64];
		    3'b011 : ufp_rdata = linebuffer_data[127:96];
		    3'b100 : ufp_rdata = linebuffer_data[159:128];
		    3'b101 : ufp_rdata = linebuffer_data[191:160];
		    3'b110 : ufp_rdata = linebuffer_data[223:192];
		    3'b111 : ufp_rdata = linebuffer_data[255:224];
            default : ufp_rdata = '0;
		endcase
	end else begin 
		unique case(ufp_addr_hld[4:2])
		    3'b000 : ufp_rdata = pre_data_out[31:0];
		    3'b001 : ufp_rdata = pre_data_out[63:32];
		    3'b010 : ufp_rdata = pre_data_out[95:64];
		    3'b011 : ufp_rdata = pre_data_out[127:96];
		    3'b100 : ufp_rdata = pre_data_out[159:128];
		    3'b101 : ufp_rdata = pre_data_out[191:160];
		    3'b110 : ufp_rdata = pre_data_out[223:192];
		    3'b111 : ufp_rdata = pre_data_out[255:224];
            default : ufp_rdata = '0;
        	endcase // unique case (ufp_addr_hld[4:2])
	    end
    end

    // Get the write data and wmask to place in cache
    assign data_in = ((state == s_allocate) ? dfp_rdata : {8{ufp_wdata_hld}}) ;

    // Get write mask for udp write
    always_comb begin
	    unique case (ufp_addr_hld[4:2])
            3'b000 : data_array_wmask = {{28{1'b0}}, ufp_wmask_hld};
            3'b001 : data_array_wmask = {{24{1'b0}}, ufp_wmask_hld, {4{1'b0}}};
            3'b010 : data_array_wmask = {{20{1'b0}}, ufp_wmask_hld, {8{1'b0}}};
            3'b011 : data_array_wmask = {{16{1'b0}}, ufp_wmask_hld, {12{1'b0}}};
            3'b100 : data_array_wmask = {{12{1'b0}}, ufp_wmask_hld, {16{1'b0}}};
            3'b101 : data_array_wmask = {{8{1'b0}}, ufp_wmask_hld, {20{1'b0}}};
            3'b110 : data_array_wmask = {{4{1'b0}}, ufp_wmask_hld, {24{1'b0}}};
            3'b111 : data_array_wmask = {ufp_wmask_hld, {28{1'b0}}};
            default : data_array_wmask = '0;
	    endcase // unique case (ufp_addr_hld[4:2])
    end // always_comb

    assign data_wmask = (state == s_allocate) ? {{32{1'b1}}} : data_array_wmask;

    logic [255:0] pre_data_out_lru;
    logic [255:0] data_out_lru;
    logic [22:0]  pre_addr_tag_out_lru;
    logic [31:0]  addr_out_lru;

    // Choose which data to write back
    always_comb begin
        unique case (lru_decode)
            2'b00 : begin
                pre_data_out_lru     = data_out[0];
                pre_addr_tag_out_lru = tag_out[0];
	        end
            2'b01 : begin
                pre_data_out_lru     = data_out[1];
                pre_addr_tag_out_lru = tag_out[1];
	        end
            2'b10 : begin
                pre_data_out_lru     = data_out[2];
                pre_addr_tag_out_lru = tag_out[2];
	        end
            2'b11 : begin
                pre_data_out_lru     = data_out[3];
                pre_addr_tag_out_lru = tag_out[3];
	        end
            default : begin
                pre_data_out_lru = '0;
                pre_addr_tag_out_lru = '0;
            end
        endcase
    end // always_comb

    // Hold the writeback info if needed
    always_ff @(posedge clk) begin
        if (ld_lru_wbs) begin
            data_out_lru <= pre_data_out_lru;
            addr_out_lru <= {pre_addr_tag_out_lru, ufp_addr_hld[8:5], 5'b00000};
       end
    end
   
    // control what happens at each state
    always_comb begin
        unique case (state)
            s_idle : begin
                ufp_resp = linebuffer_hit;
                dfp_addr = '0;
                dfp_write = 1'b0;
                dfp_wdata = '0;
                dfp_read = 1'b0;

                web = 1'b1;
                csb = {4{~valid_mem_request}};
                dirty_in = 1'b0;
                valid_in = 1'b0;

                lru_in = lru_out;
                web_lru = 1'b1;
                csb_lru = ~valid_mem_request;
                ld_lru_wbs = 1'b0;

                linebuffer_valid_next = (linebuffer_hit && write) ? 1'b0 : linebuffer_valid; 
            end
            s_tag_check : begin
                ufp_resp = hit;
                dfp_addr = '0;
                dfp_write = 1'b0;
                dfp_wdata = '0;
                dfp_read = 1'b0;

                web = ~(|ufp_wmask_hld);
                csb = (pre_hit[0] ? 4'b1110 : (pre_hit[1] ? 4'b1101 : (pre_hit[2] ? 4'b1011 : (pre_hit[3] ? 4'b0111 : 4'b1111))));
                dirty_in = |ufp_wmask_hld;
                valid_in = 1'b1;
                
                unique case (pre_hit)
                    4'b0001 : lru_in = {2'b11, lru_out[0]};
                    4'b0010 : lru_in = {2'b10, lru_out[0]};
                    4'b0100 : lru_in = {1'b0, lru_out[1], 1'b1};
                    4'b1000 : lru_in = {1'b0, lru_out[1], 1'b0};
                    default : lru_in = lru_out;
                endcase
                web_lru = ~hit;
                csb_lru = ~hit;
	            ld_lru_wbs = ~hit;

                linebuffer_valid_next = hit & read;
            end
            s_allocate : begin
                ufp_resp = 1'b0;
                dfp_addr = {ufp_addr_hld[31:5], 5'b0};
                dfp_write = 1'b0;
                dfp_wdata = '0;
                dfp_read = 1'b1;

                web = 1'b0;
                unique case (lru_decode)
                    2'b00 : csb = {3'b111, ~mem_ready};
                    2'b01 : csb = {2'b11, ~mem_ready, 1'b1};
                    2'b10 : csb = {1'b1, ~mem_ready, 2'b11};
                    2'b11 : csb = {~mem_ready, 3'b111};
                endcase
                dirty_in = 1'b0;
                valid_in = 1'b1;

	            lru_in = lru_out;
                web_lru = 1'b1;
                csb_lru = 1'b1;
	            ld_lru_wbs = 1'b0;

                linebuffer_valid_next = 1'b0;
            end
            s_write_back : begin
                ufp_resp = 1'b0;
                dfp_addr = addr_out_lru;
                dfp_write = 1'b1;
                dfp_wdata = data_out_lru;
                dfp_read = 1'b0;

                web = 1'b1;
                csb = 4'b1111;
                dirty_in = 1'b0;
                valid_in = 1'b0;

                lru_in = lru_out;
                web_lru = 1'b1;
                csb_lru = 1'b1;
	            ld_lru_wbs = 1'b0;

                linebuffer_valid_next = 1'b0;
            end
            default : begin
                ufp_resp = 1'b0;
                dfp_addr = '0;
                dfp_write = 1'b0;
                dfp_wdata = '0;
                dfp_read = 1'b0;

                web = 1'b1;
                csb = 4'b1111;
                dirty_in = 1'b0;
                valid_in = 1'b0;

                lru_in = lru_out;
                web_lru = 1'b1;
                csb_lru = 1'b1;
	            ld_lru_wbs = 1'b0;

                linebuffer_valid_next = 1'b0;
            end
        endcase //state
    end //always_comb for state signals

endmodule // cache
