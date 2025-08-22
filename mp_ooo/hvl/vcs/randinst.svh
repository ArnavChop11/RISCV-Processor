// // This class generates random valid RISC-V instructions to test your
// // RISC-V cores.

// class RandInst;
//     // You will increment this number as you generate more random instruction
//     // types. Once finished, NUM_TYPES should be 9, for each opcode type in
//     // rv32i_opcode.
//     localparam NUM_TYPES = 4;

//     // Note that the 'instr_t' type is from ../pkg/types.sv, there are TODOs
//     // you must complete there to fully define 'instr_t'.
//     rand instr_t instr;
//     rand bit [NUM_TYPES-1:0] instr_type;
//     rand logic [2:0] my_funct3;
//     rand logic [3:0] my_arith_f3;
//     rand bit is_m_extension;

//     // Make sure we have an even distribution of instruction types.
//     constraint solve_order_c { solve instr_type before instr; }

//     // Hint/TODO: you will need another solve_order constraint for funct3
//     // to get 100% coverage with 500 calls to .randomize().
//     constraint connect_funct3_c { instr.i_type.funct3 == my_funct3; }
//     constraint solve_order_funct3_c { 
//         solve my_arith_f3 before my_funct3;
//         solve my_funct3 before instr;
//     }

//     constraint m_extension_funct3_c {
//         if (is_m_extension) {
//             my_arith_f3[3] == 1'b1;  // M-extension has the high bit set
//             my_funct3 == my_arith_f3[2:0];  // Lower 3 bits go to funct3
//         } else {
//             my_arith_f3[3] == 1'b0;  // Regular ALU operations
//             my_funct3 == my_arith_f3[2:0];  // Same 3 bits
//         }
//     }

//     // Pick one of the instruction types.
//     constraint instr_type_c {
//         $countones(instr_type) == 1; // Ensures one-hot.
//     }

//     // Constraints for actually generating instructions, given the type.
//     // Again, see the instruction set listings to see the valid set of
//     // instructions, and constrain to meet it. Refer to ../pkg/types.sv
//     // to see the typedef enums.

//     constraint instr_c {
//         // Reg-imm instructions
//         instr_type[0] -> {
//             instr.i_type.opcode == op_b_imm;
//             is_m_extension == 1'b0;

//             // Implies syntax: if funct3 is arith_f3_sr, then funct7 must be
//             // one of two possibilities.
//             instr.i_type.funct3 == 3'b101 -> {
//                 // Use r_type here to be able to constrain funct7.
//                 instr.r_type.funct7 inside {base, variant};
//             }

//             // This if syntax is equivalent to the implies syntax above
//             // but also supports an else { ... } clause.
//             if (instr.i_type.funct3 == 3'b001) {
//                 instr.r_type.funct7 == base;
//             }
//         }

//         // Reg-reg instructions
//         // instr_type[1] -> {
//         //         // TODO: Fill this out!
//         // }
//         instr_type[1] -> {
//             instr.r_type.opcode == op_b_reg;

//             // Regular ALU instructions
//             if (!is_m_extension) {
//                 my_arith_f3 inside {4'b0000, 4'b0001, 4'b0010, 4'b0011, 4'b0100, 4'b0101, 4'b0110, 4'b0111};
                
//                 if (my_arith_f3 == 4'b0000) {  // arith_f3_add
//                     instr.r_type.funct7 inside {7'b0000000, 7'b0100000};  // base, variant
//                 }
//                 else if (my_arith_f3 == 4'b0101) {  // arith_f3_sr
//                     instr.r_type.funct7 inside {7'b0000000, 7'b0100000};  // base, variant
//                 }
//                 else {
//                     instr.r_type.funct7 == 7'b0000000;  // base
//                 }
//             }
            
//             // M-extension instructions (multiply and divide)
//             if (is_m_extension) {
//                 my_arith_f3 inside {4'b1000, 4'b1001, 4'b1010, 4'b1011, 4'b1100, 4'b1101, 4'b1110, 4'b1111};
//                 instr.r_type.funct7 == 7'b0000001;
//             }
//         }

//         // Store instructions -- these are easy to constrain!
//         // instr_type[2] -> {
//         //     instr.s_type.opcode == op_b_store;
//         //     instr.s_type.funct3 inside {store_f3_sb, store_f3_sh, store_f3_sw};
//         // }

//         // // Load instructions
//         // instr_type[3] -> {
//         //     instr.i_type.opcode == op_b_load;
//         // TODO: Constrain funct3 as well.
//         // }
//         // instr_type[3] -> {
//         //     instr.i_type.opcode == op_b_load;
//         //     instr.i_type.funct3 inside {load_f3_lb, load_f3_lh, load_f3_lw, 
//         //                                 load_f3_lbu, load_f3_lhu};
//         // }

//         // Branch instructions
//         // instr_type[4] -> {
//         //     instr.b_type.opcode == op_b_br;
//         //     instr.b_type.funct3 inside {branch_f3_beq, branch_f3_bge, branch_f3_bgeu, 
//         //                                 branch_f3_blt, branch_f3_bltu, branch_f3_bne};
//         // }

//         // JALR instructions
//         // instr_type[5] -> {
//         //     instr.i_type.opcode == op_b_jalr;
//         //     instr.i_type.funct3 == 3'b000;
//         // }

//         // JAL instructions
//         // instr_type[6] -> {
//         //     instr.j_type.opcode == op_b_jal;
//         // }


//         // AUIPC instructions
//         instr_type[2] -> {
//             instr.u_type.opcode == op_b_auipc;
//             is_m_extension == 1'b0;
//         }


//         // LUI instructions
//         instr_type[3] -> {
//             instr.u_type.opcode == op_b_lui;
//             is_m_extension == 1'b0;
//         }


//         // TODO: Do all 9 types!
//     }

//     `include "instr_cg.svh"

//     // Constructor, make sure we construct the covergroup.
//     function new();
//         instr_cg = new();
//     endfunction : new

//     // Whenever randomize() is called, sample the covergroup. This assumes
//     // that every generated random instruction are send it into the CPU.
//     function void post_randomize();
//         instr_cg.sample(this.instr);
//     endfunction : post_randomize

//     // A nice part of writing constraints is that we get constraint checking
//     // for free -- this function will check if a bitvector is a valid RISC-V
//     // instruction (assuming you have written all the relevant constraints).
//     function bit verify_valid_instr(instr_t inp);
//         bit valid = 1'b0;
//         this.instr = inp;
//         for (int i = 0; i < NUM_TYPES; ++i) begin
//             this.instr_type = NUM_TYPES'(1 << i);
//             if (this.randomize(null)) begin
//                 valid = 1'b1;
//                 break;
//             end
//         end
//         return valid;
//     endfunction : verify_valid_instr

// endclass : RandInst
