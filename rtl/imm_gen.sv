module imm_gen(
    input [31:0] instr,
    input [2:0]format,
    output logic [31:0] imm

);

// Define the custom type
typedef enum logic [2:0] {
   imm_I,   //immediate
   imm_S,   //store 
   imm_B,   //branch
   imm_U,   //upper imm
   imm_J    //jump
} format_t;

always_comb begin
    case (format)
        
        imm_I:      imm = {{20{instr[31]}}, instr[31:20]};
        imm_S:      imm = {{20{instr[31]}}, instr[31:25], instr[11:7]}; 
        imm_B:      imm = {{19{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0}; 
        imm_U:      imm = {instr[31:12], {12{1'b0}}};
        imm_J:      imm = {{11{instr[31]}}, instr[31], instr[19:12], instr[20], instr[30:21], 1'b0};
        default:    imm = 32'b0;
    endcase
end
endmodule
