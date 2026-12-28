// WIP, RTYPE AND IMMEDIATE ARITHMETIC

module ctrl_unit
import core_pkg::*;
(
    input logic [31:0] instruction,

    output logic reg_write,
    output logic [3:0] alu_op,

    output logic [2:0] imm_format,
    output logic alu_b_src
);

logic [6:0] OpCode;
logic [2:0] funct3;
logic [6:0] funct7;

assign OpCode = instruction[6:0];
assign funct3 = instruction[14:12];
assign funct7 = instruction[31:25];

always_comb begin
    case(OpCode)

        //R-TYPE
        OP_R: begin
            case(funct3)
                3'b000: alu_op = funct7[5] ? ALU_SUB : ALU_ADD;
                3'b001: alu_op = ALU_SLL;
                3'b010: alu_op = ALU_SLT;
                3'b011: alu_op = ALU_SLTU;
                3'b100: alu_op = ALU_XOR;
                3'b101: alu_op = funct7[5] ? ALU_SRA : ALU_SRL;
                3'b110: alu_op = ALU_OR;
                3'b111: alu_op = ALU_AND;
            endcase
            reg_write = 1;
            imm_format = 3'bxxx;
            alu_b_src = RS2;
        end


        //I-TYPE ARITHMETIC
        OP_IMM_ARITH: begin
            case(funct3)
                3'b000: alu_op = ALU_ADD;
                3'b001: alu_op = ALU_SLL;
                3'b010: alu_op = ALU_SLT;
                3'b011: alu_op = ALU_SLTU;
                3'b100: alu_op = ALU_XOR;
                3'b101: alu_op = funct7[5] ? ALU_SRA : ALU_SRL;
                3'b110: alu_op = ALU_OR;
                3'b111: alu_op = ALU_AND;
            endcase
            reg_write = 1;
            imm_format = IMM_I;
            alu_b_src = IMM;
        end

        //DEFAULT
        default: begin
            alu_op = ALU_ADD;
            reg_write = 0;
            imm_format = IMM_I;
            alu_b_src = IMM;

        end

    endcase
end
endmodule
