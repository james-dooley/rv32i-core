// WIP, RTYPE UNTESTED

module ctrl_unit
import core_pkg::*;
(
    input logic [31:0] instruction,

    output logic reg_write,
    output logic [3:0] alu_op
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
        7'd51: begin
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
        end

        //DEFAULT
        default: begin
            alu_op = 4'b0000;
            reg_write = 0;
        end

    endcase
end
endmodule
