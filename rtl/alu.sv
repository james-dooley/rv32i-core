module alu(
    input [31:0] a,
    input [31:0] b,
    input [3:0] alu_op,
    output logic [31:0] out
);

// Define the custom type
typedef enum logic [3:0] {
   ALU_ADD = 4'b0000,
   ALU_SUB = 4'b0001,
   ALU_AND = 4'b0010,
   ALU_OR  = 4'b0011,
   ALU_XOR = 4'b0100

} alu_op_t;


always_comb begin
    case (alu_op)

        ALU_ADD:    out =   a + b;
        ALU_SUB:    out =   a - b;
        ALU_AND:    out =   a & b;
        ALU_OR:     out =   a | b;
        ALU_XOR:    out =   a ^ b;

        default: out = 32'b0;

    endcase

end
endmodule
