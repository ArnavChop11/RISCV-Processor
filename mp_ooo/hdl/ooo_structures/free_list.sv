module free_list 
import rv32i_types::*;
#(
    parameter NUM_PHYS_REGS = 64
)
(
    input   logic       clk,
    input   logic       rst,

    input   id_rat_t    id_rat,
    output  rat_id_t    rat_id,

    input   rob_rat_t   rob_rat,
    output  rat_rob_t   rat_rob,

    input   cdb_t       cdb
);

    // Signals to assign destination registers
    logic           all_dispatched;
    // These are the bitmasks for the free list
    logic   [NUM_PHYS_REGS-1:0] 	free_reg_flags;
    logic   [NUM_PHYS_REGS-1:0]  free_reg_flags_next;
    logic                        update_free_reg_flags;
    logic   [$clog2(NUM_PHYS_REGS)-1:0]   free_reg_addr;
    logic   [$clog2(NUM_PHYS_REGS)-1:0]   free_reg_addr_next;
    // Logic for finding the next free register
    logic   [7:0]   lower_selected_bits;
    logic   [$clog2(NUM_PHYS_REGS)-1:0]   free_rd_paddr;
    logic                               free_rd;

    // Signals for committed free register list
    logic   [NUM_PHYS_REGS-1:0] com_free_reg_flags;
    logic   [NUM_PHYS_REGS-1:0] com_free_reg_flags_next;
    logic                       update_com_free_reg_flags;

    logic   [NUM_PHYS_REGS-1:0] next_addr_restore_flags; 
    logic   [NUM_PHYS_REGS-1:0] next_addr_restore_flags1; 

    // whether or not all the registers are mapped
    assign rat_id.all_dispatched = all_dispatched;

    // Track which physical registers are free
    // 1 is free, 0 is occupied -- note p0 is always occupied
    always_ff @(posedge clk) begin
        if      (rst)                   free_reg_flags <= {{(NUM_PHYS_REGS-2){1'b1}}, 2'b00};
        else if (rob_rat.restore)       free_reg_flags <= com_free_reg_flags_next & next_addr_restore_flags & next_addr_restore_flags1;
        else if (update_free_reg_flags) free_reg_flags <= free_reg_flags_next;
    end

   // Track which physical registers are taken after commits
    // 1 is free, 0 is occupied -- note p0 is always occupied
    always_ff @(posedge clk) begin
        if      (rst)                       com_free_reg_flags <= {{(NUM_PHYS_REGS-1){1'b1}}, 1'b0};
        else if (update_com_free_reg_flags) com_free_reg_flags <= com_free_reg_flags_next;
    end

    // Determine next free register to use
    always_ff @(posedge clk) begin
        if (rst) free_reg_addr <= ($clog2(NUM_PHYS_REGS))'(1);
        else if (((id_rat.valid_inst && !all_dispatched) && (id_rat.rd != '0) && id_rat.use_rd) || rob_rat.restore) begin
            free_reg_addr <= free_reg_addr_next;
        end
    end

    // Rename the register
    assign rat_id.rd_paddr = (id_rat.rd == '0) ? '0 : free_reg_addr;

    // Decode bitmask to find lowest available register
    always_comb begin
        free_reg_addr_next[5:3] = '0;
        lower_selected_bits = '0;
        for(integer i=(NUM_PHYS_REGS/8)-1; i>=0; i--) begin
            if(rob_rat.restore ? (|((com_free_reg_flags[8*i+:8])&next_addr_restore_flags1[8*i+:8])) : (|free_reg_flags[8*i+:8])) begin
                //free_reg_addr_next[5:3] = 3'(i);
                free_reg_addr_next[5:3] = unsigned'(3'(i));
                lower_selected_bits = (rob_rat.restore ? (com_free_reg_flags[8*i+:8]&next_addr_restore_flags1[8*i+:8]) : (free_reg_flags[8*i+:8]));
            end
        end
        unique casez (lower_selected_bits)
            8'b???????1 : free_reg_addr_next[2:0] = 3'b000;
            8'b??????10 : free_reg_addr_next[2:0] = 3'b001;
            8'b?????100 : free_reg_addr_next[2:0] = 3'b010;
            8'b????1000 : free_reg_addr_next[2:0] = 3'b011;
            8'b???10000 : free_reg_addr_next[2:0] = 3'b100;
            8'b??100000 : free_reg_addr_next[2:0] = 3'b101;
            8'b?1000000 : free_reg_addr_next[2:0] = 3'b110;
            8'b10000000 : free_reg_addr_next[2:0] = 3'b111;
            default  : free_reg_addr_next[2:0] = 3'b000;
        endcase
        all_dispatched = (~(|free_reg_flags) && id_rat.use_rd);
    end

    always_comb begin
        free_reg_flags_next = free_reg_flags;
        update_free_reg_flags = 1'b0;
       
        for (integer i=1; i<NUM_PHYS_REGS; i++) begin
            // If ready to free, free the register
            if (free_rd && (free_rd_paddr == unsigned'((($clog2(NUM_PHYS_REGS))'(i))))) begin
                free_reg_flags_next[i] = 1'b1;
	            update_free_reg_flags = 1'b1;
            end 
            // If the free reg was found, mark it as used 
            if ((free_reg_addr_next == unsigned'((($clog2(NUM_PHYS_REGS))'(i)))) && (id_rat.valid_inst && !all_dispatched) && id_rat.use_rd && (id_rat.rd != '0)) begin
                free_reg_flags_next[i] = 1'b0;
	            update_free_reg_flags = 1'b1;
            end
        end
    end // always_comb
   
    always_comb begin
        com_free_reg_flags_next = com_free_reg_flags;
        update_com_free_reg_flags = 1'b0;
       
        for (integer i=1; i<NUM_PHYS_REGS; i++) begin
            // If ready to free, free the register
            if (free_rd && (free_rd_paddr == unsigned'((($clog2(NUM_PHYS_REGS))'(i))))) begin
                com_free_reg_flags_next[i] = 1'b1;
	            update_com_free_reg_flags = 1'b1;
            end 
            // If the free reg was found, mark it as used 
            if (rob_rat.do_commit && ((rob_rat.rd_paddr_committed == unsigned'((($clog2(NUM_PHYS_REGS))'(i)))) && rob_rat.use_rd_committed)) begin
                com_free_reg_flags_next[i] = 1'b0;
	            update_com_free_reg_flags = 1'b1;
            end
        end
    end

    always_comb begin
        next_addr_restore_flags = {NUM_PHYS_REGS{1'b1}};
        for (integer i=1; i<NUM_PHYS_REGS; i++) begin
            // The register being primed for next use at restore, mark it as used 
            if ((free_reg_addr_next == unsigned'((($clog2(NUM_PHYS_REGS))'(i)))) && rob_rat.restore) begin
                next_addr_restore_flags[i] = 1'b0;
            end
         end
    end

    always_comb begin
        next_addr_restore_flags1 = {NUM_PHYS_REGS{1'b1}};
        for (integer i=1; i<NUM_PHYS_REGS; i++) begin
            // If the free reg was found, mark it as used 
            if (rob_rat.do_commit && ((rob_rat.rd_paddr_committed == unsigned'((($clog2(NUM_PHYS_REGS))'(i)))) &&
				      rob_rat.use_rd_committed &&  rob_rat.restore)) begin
                next_addr_restore_flags1[i] = 1'b0;
            end
        end
    end

    // Send signals to the ROB
    assign rat_rob.rd_paddr = rat_id.rd_paddr;
    assign rat_rob.rd_addr  = id_rat.rd;
    assign rat_rob.use_rd   = id_rat.use_rd;
    assign rat_rob.rat_entry_valid = (id_rat.valid_inst && (!all_dispatched));

    // Instantiate the RAT and RRAT
    rats #(NUM_PHYS_REGS) rats_i(
        .clk(clk),
        .rst(rst),
        // From Dispatch/Rename/Dispatch
        .rs1(id_rat.rs1),
        .rs2(id_rat.rs2),
        .rd(id_rat.rd),
        .use_rd(id_rat.use_rd),
        // To Dispatch/Rename/Dispatch
        .rs1_paddr(rat_id.rs1_paddr),
        .rs1_ready(rat_id.rs1_ready),
        .rs2_paddr(rat_id.rs2_paddr),
        .rs2_ready(rat_id.rs2_ready),
        .rd_paddr(rat_id.rd_paddr),
        .all_dispatched(rat_id.all_dispatched),
        .inst_valid(id_rat.valid_inst),
        // From Commit Stage
        .restore(rob_rat.restore),
        .rd_committed(rob_rat.rd_committed),
        .use_rd_committed(rob_rat.use_rd_committed),
        .rd_paddr_committed(rob_rat.rd_paddr_committed),
        .do_commit(rob_rat.do_commit),
        // From CDB
        .cdb_paddr(cdb.cdb_paddr),
        .cdb_valid(cdb.cdb_valid),
        .free_rd_paddr(free_rd_paddr),
        .free_rd(free_rd)
    );

endmodule
