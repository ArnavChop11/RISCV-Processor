module rats 
import rv32i_types::*;
#(
    parameter NUM_PHYS_REGS = 64
)
(
    input   logic 			clk,
    input   logic 			rst,

    // Inputs from decode : architectural regs and wheter they are used by the instruction
    input   logic   [4:0] 	rs1,
    input   logic   [4:0] 	rs2,
    input   logic   [4:0] 	rd,
    input   logic 			use_rd,

    // Outputs to rename (included in decode) : physical addresses provided by the free list and whether the data is ready
    output  logic   [$clog2(NUM_PHYS_REGS)-1:0] rs1_paddr,
    output  logic 			                    rs1_ready,
    output  logic   [$clog2(NUM_PHYS_REGS)-1:0] rs2_paddr,
    output  logic 			                    rs2_ready,

    // Renamed RD from manage_rat module : physical address for architecural register
    input   logic   [$clog2(NUM_PHYS_REGS)-1:0] rd_paddr,
            
    input   logic 			all_dispatched,
    input   logic 			inst_valid,
    input   logic 			restore,

    // Inputs from the ROB                   
    input   logic   [4:0] 	                    rd_committed,
    input   logic                               use_rd_committed,
    input   logic   [$clog2(NUM_PHYS_REGS)-1:0] rd_paddr_committed,
    input   logic 			                    do_commit,

    // Inputs from the CDB
    input   logic   [$clog2(NUM_PHYS_REGS)-1:0] cdb_paddr,
    input   logic 			                    cdb_valid,

    output  logic   [$clog2(NUM_PHYS_REGS)-1:0] free_rd_paddr,
    output  logic                               free_rd
);

    // RAT
    logic   [$clog2(NUM_PHYS_REGS)-1:0] rat_data [32];
    logic 	                            rat_data_valid [NUM_PHYS_REGS];

    // RRAT
    logic   [$clog2(NUM_PHYS_REGS)-1:0] rrat_data [32];
    logic 			                    rrat_data_valid [NUM_PHYS_REGS];

    // Update RAT for new translation or flush
    always_ff @(posedge clk) begin
        if (rst) begin
            for (integer i = 0; i < 32; i++) begin
                rat_data[i] <= '0;
            end
        end else if (restore) begin
            for (integer i = 0; i < 32; i++) begin
                rat_data[i] <= rrat_data[i];
            end
            if (do_commit && use_rd_committed) rat_data[rd_committed] <= rd_paddr_committed;
        end else begin
            if ((inst_valid && !all_dispatched && use_rd)) begin
                rat_data[rd] <= rd_paddr;
            end
        end
    end


    // Update RRAT for committed instructions
    always_ff @(posedge clk) begin
        if (rst) begin
            for (integer i = 0; i < 32; i++) begin
                rrat_data[i] <= '0;
            end
            free_rd <= 1'b0;
        end else begin
            if (do_commit && use_rd_committed) begin
                if(rrat_data[rd_committed] != '0) begin
                    free_rd_paddr <= rrat_data[rd_committed];
                end
                rrat_data[rd_committed] <= rd_paddr_committed;
            end
            if(use_rd_committed) free_rd <= (do_commit && (rrat_data[rd_committed] != 0));
            else free_rd <= '0;
        end
    end

    // Update RAT Valid indicators when allocation/writebacks occur
    always_ff @(posedge clk) begin
        if (rst) begin
            for (integer i=0; i<NUM_PHYS_REGS; i++) begin
                rat_data_valid[i] <= (i == 0) ? 1'b1 : 1'b0;
            end
        end else if (restore) begin
            for (integer i=0; i<NUM_PHYS_REGS; i++) begin
                rat_data_valid[i] <= rrat_data_valid[i];
            end
            if (do_commit && use_rd_committed) begin
	            rat_data_valid[rd_paddr_committed] <= 1'b1;
                if (rrat_data[rd_committed] != 0) begin
                    rat_data_valid[rrat_data[rd_committed]] <= 1'b0;
                end
	        end		   
        end else begin
            if (cdb_valid) rat_data_valid[cdb_paddr] <= 1'b1;	   
            if (do_commit && use_rd_committed && (rrat_data[rd_committed] != 0)) begin
                rat_data_valid[rrat_data[rd_committed]] <= 1'b0;
	        end		   
        end 
    end // always_ff @ (posedge clk)

    // Update RRAT Valid Indicators when allocation/commits occur
    always_ff @(posedge clk) begin
        if (rst) begin
            for (integer i=0; i<NUM_PHYS_REGS; i++) begin
	            rrat_data_valid[i] <= (i == 0) ? 1'b1 : 1'b0;
            end
	    end else begin
	        if (do_commit && use_rd_committed) begin
		        rrat_data_valid[rd_paddr_committed]      <= 1'b1;
		        if (rrat_data[rd_committed] != 0) begin
                    rrat_data_valid[rrat_data[rd_committed]] <= 1'b0;
		        end
		    end
	    end		   
    end // always_ff @ (posedge clk)

    // Can read two address translations
    assign rs1_paddr = rat_data[rs1];
    assign rs2_paddr = rat_data[rs2];

    // Can read two valids, pass through if update taking place
    assign rs1_ready = ((cdb_paddr == rs1_paddr) && cdb_valid) ? 1'b1 : rat_data_valid[rs1_paddr];
    assign rs2_ready = ((cdb_paddr == rs2_paddr) && cdb_valid) ? 1'b1 : rat_data_valid[rs2_paddr];

endmodule
