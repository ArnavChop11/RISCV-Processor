// READY FOR TESTING!!!
// reg data to data
module prf 
import rv32i_types::*;
#(
    parameter NUM_PHYS_REGS = 64
)
(
    input   logic 	        clk,
    input   logic 	        rst,
    
    input   fu_prf_t        fu_prf,

    input 	alu_res_prf_t   alu_res_prf,
    input 	mul_res_prf_t   mul_res_prf,
    input 	div_res_prf_t   div_res_prf,
    input   mem_res_prf_t   mem_res_prf, 
    input   br_res_prf_t    br_res_prf,

    output 	prf_alu_fu_t    prf_alu_fu,
    output 	prf_mul_fu_t    prf_mul_fu,
    output 	prf_div_fu_t    prf_div_fu,
    output  prf_mem_fu_t    prf_mem_fu,
    output  prf_br_fu_t     prf_br_fu,
 
    // Purely for monitor - should optimize out
    input logic [$clog2(NUM_PHYS_REGS)-1:0] mon_rs1_paddr,
    input logic [$clog2(NUM_PHYS_REGS)-1:0] mon_rs2_paddr,
    input logic [$clog2(NUM_PHYS_REGS)-1:0] mon_rd_paddr,

    output logic [31:0] mon_rs1_data,
    output logic [31:0] mon_rs2_data,
    output logic [31:0] mon_rd_data

);

    logic   [31:0] data [NUM_PHYS_REGS];

    always_ff @(posedge clk) begin
        if (rst) begin
            // clear all registers if reset is activated
            for(integer i=0; i<NUM_PHYS_REGS; i++) begin
                data[i] <= '0;
            end
        end else if (fu_prf.rd_we && (fu_prf.rd_paddr != '0)) begin
            // if write enable is set and the address isn't 0, update the register
            data[fu_prf.rd_paddr] <= fu_prf.rd_data;
        end
    end

    // can simultaneously read ten registers (two for each FU)
    assign prf_alu_fu.rs1_data = ((alu_res_prf.alu_rs1_paddr == '0) ? 32'b0 : data[alu_res_prf.alu_rs1_paddr]);
    assign prf_alu_fu.rs2_data = ((alu_res_prf.alu_rs2_paddr == '0) ? 32'b0 : data[alu_res_prf.alu_rs2_paddr]);
    assign prf_mul_fu.rs1_data = ((mul_res_prf.mul_rs1_paddr == '0) ? 32'b0 : data[mul_res_prf.mul_rs1_paddr]);
    assign prf_mul_fu.rs2_data = ((mul_res_prf.mul_rs2_paddr == '0) ? 32'b0 : data[mul_res_prf.mul_rs2_paddr]);
    assign prf_div_fu.rs1_data = ((div_res_prf.div_rs1_paddr == '0) ? 32'b0 : data[div_res_prf.div_rs1_paddr]);
    assign prf_div_fu.rs2_data = ((div_res_prf.div_rs2_paddr == '0) ? 32'b0 : data[div_res_prf.div_rs2_paddr]);
    assign prf_mem_fu.rs1_data = ((mem_res_prf.mem_rs1_paddr == '0) ? 32'b0 : data[mem_res_prf.mem_rs1_paddr]);
    assign prf_mem_fu.rs2_data = ((mem_res_prf.mem_rs2_paddr == '0) ? 32'b0 : data[mem_res_prf.mem_rs2_paddr]);
    assign prf_br_fu.rs1_data = ((br_res_prf.br_rs1_paddr == '0) ? 32'b0 : data[br_res_prf.br_rs1_paddr]);
    assign prf_br_fu.rs2_data = ((br_res_prf.br_rs2_paddr == '0) ? 32'b0 : data[br_res_prf.br_rs2_paddr]);

    // Monitor only
    assign mon_rs1_data = ((mon_rs1_paddr == '0) ? 32'b0 : ((mon_rs1_paddr == fu_prf.rd_paddr) && fu_prf.rd_we) ?  fu_prf.rd_data : data[mon_rs1_paddr]);
    assign mon_rs2_data = ((mon_rs2_paddr == '0) ? 32'b0 : ((mon_rs2_paddr == fu_prf.rd_paddr) && fu_prf.rd_we) ?  fu_prf.rd_data : data[mon_rs2_paddr]);
    assign mon_rd_data  = ((mon_rd_paddr  == '0) ? 32'b0 : ((mon_rd_paddr  == fu_prf.rd_paddr) && fu_prf.rd_we) ?  fu_prf.rd_data : data[mon_rd_paddr]);

endmodule
