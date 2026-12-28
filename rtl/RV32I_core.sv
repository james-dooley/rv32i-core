// WIP, RTYPE and ITYPE ARITHMETIC

module RV32I_core import core_pkg::*; #( parameter string INSTR_MEM_FILE = "sw/instr_mem_src.hex")
(
    input clk,
    input rst
);

//Declare internal wires

    // Control Unit output wires
    logic reg_write;
    logic [3:0] alu_op;
    logic [2:0] imm_format;
    logic alu_b_src;

    // PC output wires
    logic [31:0] curr_pc;
    // PC input wires
    logic [31:0] next_pc;

    //Instruction Memory output wires
    logic [31:0] instr;

    // Immediate Generator output wires
    logic [31:0] imm;

    //Register File output wires
    logic [31:0] rs1_data;
    logic [31:0] rs2_data;

    // ALU output wires
    logic [31:0] alu_out;
    // ALU input wires
    logic [31:0] alu_b;



//Instantiate modules and connect ports

pc PC(
    .clk(clk),
    .rst(rst),
    .next_pc(next_pc),
    .curr_pc(curr_pc) //output
);

//NextPC +4 adder
assign next_pc = curr_pc + 32'h4;
////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////
instr_mem #(.INSTR_MEM_FILE(INSTR_MEM_FILE)) InstructionMemory(
    .instr_addr(curr_pc),
    .instr(instr) // output
);
////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////
registerfile RegisterFile(
    .clk(clk),
    .write_en(reg_write),

    .rd_addr(instr[11:7]),
    .rs1_addr(instr[19:15]),
    .rs2_addr(instr[24:20]),

    .rd_data(alu_out),
    .rs1_data(rs1_data), // output
    .rs2_data(rs2_data)   // output
);
////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////
alu ALU(
    .a(rs1_data),
    .b(alu_b),
    .alu_op(alu_op),
    .out(alu_out) // output
);
//alu_b Mux
assign alu_b = alu_b_src ? imm : rs2_data;
////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////
imm_gen ImmediateGenerator(
    .instr(instr),
    .format(imm_format),
    .imm(imm)    // output
);
////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////
ctrl_unit ControlUnit(
    .instruction(instr), // input

    .reg_write(reg_write),  
    .alu_op(alu_op),
    .imm_format(imm_format),
    .alu_b_src(alu_b_src)
);

endmodule
