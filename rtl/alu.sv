module alu(
    input [31:0] a,
    input [31:0] b,
    input [3:0] alu_op,
    output logic [31:0] out
);

// Define the custom type
typedef enum logic [3:0] {
   ALU_ADD,
   ALU_SUB,
   ALU_AND,
   ALU_OR,
   ALU_XOR,
   ALU_SLL,
   ALU_SRL,
   ALU_SRA,
   ALU_SLT,
   ALU_SLTU
} alu_op_t;


always_comb begin
    case (alu_op)

        ALU_ADD:    out =   a + b;
        ALU_SUB:    out =   a - b;
        ALU_AND:    out =   a & b;
        ALU_OR:     out =   a | b;
        ALU_XOR:    out =   a ^ b;
        ALU_SLL:    out = a << b[4:0];
        ALU_SRL:    out = a >> b[4:0];
        ALU_SRA:    out = $signed(a) >>> b[4:0];
        ALU_SLT:    out =  {31'b0, $signed(a) <  $signed(b)};
        ALU_SLTU:   out = {31'b0, a < b};

        default: out = 32'b0;

    endcase

end
endmodule
